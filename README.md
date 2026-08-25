# kuibysheff-swebench

SWE-bench Verified example orchestrator for [Agent Kuibysheff](https://github.com/gazalievtimur/Agent-Kuibysheff) (`kbshff`).

Runs a coding agent against official SWE-bench Verified instances inside Docker workspaces, grades with the upstream harness, and exposes an opt-in regression gate on `sympy__sympy-20590`.

## Requirements

- `kbshff` on `PATH`, or `KBSHFF_BIN`, or `KUIBYSHEFF_SRC` / sibling Agent-Kuibysheff checkout
- Docker **Linux** engine + `docker` CLI
- Python 3.10+ and `pip install -r harness/requirements.txt`
- Provider API key (`OPENAI_API_KEY` by default)

## Quick start

```powershell
Copy-Item .\.env.example .\.env   # set OPENAI_API_KEY
pip install -r .\harness\requirements.txt
.\scripts\swebench-regression.ps1
```

```bash
cp .env.example .env
pip install -r harness/requirements.txt
./scripts/swebench-regression.sh
```

Resolve kbshff (binary preferred; source optional):

```powershell
.\scripts\resolve-kbshff.ps1
$env:KUIBYSHEFF_SRC = "C:\Git\Agent-Kuibysheff"
.\scripts\resolve-kbshff.ps1 -Build
```

## Layout

```text
profiles/swebench-solver/   agent template (import source)
harness/                    orchestrator, Docker MCP, grading
scripts/                    regression + resolve-kbshff
docs/RUNBOOK.md             known pitfalls
```

Offline smoke:

```bash
python harness/test_smoke_offline.py
```

## Agent contract

Uses CLI `init` / `config import` / `run` and grades patches — see [CONTRACT.md](https://github.com/gazalievtimur/Agent-Kuibysheff/blob/main/CONTRACT.md).

## Related

- [kuibysheff-aoc](https://github.com/gazalievtimur/kuibysheff-aoc)
- [kuibysheff-1c-live](https://github.com/gazalievtimur/kuibysheff-1c-live)
