#!/usr/bin/env bash
# Thin forwarder to harness/run.sh.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAUNCHER="${SCRIPT_DIR}/../harness/run.sh"
if [[ ! -f "$LAUNCHER" ]]; then
  echo "Workflow launcher not found: $LAUNCHER" >&2
  exit 1
fi
exec "$LAUNCHER" "$@"
