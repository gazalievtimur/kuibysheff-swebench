#!/usr/bin/env bash
# Opt-in SWE-bench Verified capability regression (one fixed instance).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

# shellcheck source=import-dotenv.sh
source "$SCRIPT_DIR/import-dotenv.sh"
import_dotenv "$REPO_ROOT/.env"

CONFIG=""
INSTANCE_ID="sympy__sympy-20590"
AGENT_BIN=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --config) CONFIG="${2:-}"; shift 2 ;;
    --instance-id) INSTANCE_ID="${2:-}"; shift 2 ;;
    --agent-bin) AGENT_BIN="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

WORKFLOW_DIR="$REPO_ROOT/harness"
REQUIREMENTS="$WORKFLOW_DIR/requirements.txt"
ASSERT_SCRIPT="$WORKFLOW_DIR/assert_regression.py"

if [[ ! -d "$WORKFLOW_DIR" ]]; then
  echo "harness/ not found under $REPO_ROOT" >&2
  exit 1
fi

if [[ -z "$CONFIG" ]]; then
  if [[ -f "$REPO_ROOT/agent-config.local.yaml" ]]; then
    CONFIG="$REPO_ROOT/agent-config.local.yaml"
  else
    CONFIG="$REPO_ROOT/profiles/swebench-solver/agent-config.example.yaml"
  fi
fi

if [[ ! -f "$CONFIG" ]]; then
  echo "SWE-bench regression config not found: $CONFIG" >&2
  exit 1
fi

CONFIG_TEXT="$(cat "$CONFIG")"
API_KEY_ENV="$(yaml_scalar "api_key_env" "OPENAI_API_KEY" <<<"$CONFIG_TEXT")"
if [[ -z "${!API_KEY_ENV:-}" ]]; then
  echo "SWE-bench regression requires $API_KEY_ENV in the environment or .env" >&2
  exit 1
fi

PYTHON_BIN="$(command -v python3 || command -v python || true)"
if [[ -z "$PYTHON_BIN" ]]; then
  echo "python3/python not found on PATH" >&2
  exit 1
fi

echo "Checking Python deps (pip install -r harness/requirements.txt)..."
"$PYTHON_BIN" -c "import importlib.metadata, docker, mcp; print('swebench', importlib.metadata.version('swebench'))"

echo "Checking Docker Linux engine..."
PYTHONPATH="$WORKFLOW_DIR${PYTHONPATH:+:$PYTHONPATH}" "$PYTHON_BIN" -c "from runtime import check_docker_linux; check_docker_linux(); print('Docker Linux OK')"

RESOLVE_ARGS=()
[[ -n "$AGENT_BIN" ]] && RESOLVE_ARGS+=(--agent-bin "$AGENT_BIN")
RESOLVED_BIN="$("$SCRIPT_DIR/resolve-kbshff.sh" "${RESOLVE_ARGS[@]+"${RESOLVE_ARGS[@]}"}")"

RUN_ID="regression-$(date +%Y%m%d-%H%M%S)"
REPORT_PATH="$WORKFLOW_DIR/runs/$RUN_ID/report.json"
SETTINGS_DIR="$REPO_ROOT/profiles/swebench-solver"

echo "SWE-bench regression: instance=$INSTANCE_ID run_id=$RUN_ID"
echo "Using kbshff: $RESOLVED_BIN"

set +e
"$SCRIPT_DIR/swebench-verified-run.sh" run \
  --instance-id "$INSTANCE_ID" \
  --run-id "$RUN_ID" \
  --workers 1 \
  --config "$(cd "$(dirname "$CONFIG")" && pwd)/$(basename "$CONFIG")" \
  --settings-dir "$SETTINGS_DIR" \
  --agent-bin "$RESOLVED_BIN" \
  --repo-root "$REPO_ROOT"
RUN_EXIT=$?
set -e

"$PYTHON_BIN" "$ASSERT_SCRIPT" "$REPORT_PATH" --instance-id "$INSTANCE_ID"
ASSERT_EXIT=$?
if [[ "$ASSERT_EXIT" -ne 0 ]]; then exit "$ASSERT_EXIT"; fi
if [[ "$RUN_EXIT" -ne 0 ]]; then exit "$RUN_EXIT"; fi
echo "SWE-bench regression passed."
