#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./checks.sh                 # run default checks
#   ./checks.sh "pytest -q"     # run an explicit command

if [ "$#" -gt 0 ]; then
  bash -lc "$*"
  exit $?
fi

ran_any=0

if [ -f "pyproject.toml" ] && command -v pytest >/dev/null 2>&1; then
  echo "[checks] Running pytest -q"
  pytest -q
  ran_any=1
fi

if [ -f "package.json" ] && command -v npm >/dev/null 2>&1; then
  if npm run -s test >/dev/null 2>&1; then
    echo "[checks] Running npm test --silent"
    npm test --silent
    ran_any=1
  fi
fi

if [ -f "go.mod" ] && command -v go >/dev/null 2>&1; then
  echo "[checks] Running go test ./..."
  go test ./...
  ran_any=1
fi

if [ "$ran_any" -eq 0 ]; then
  echo "[checks] No default checks detected."
  echo "[checks] Edit checks.sh for your project or pass a command."
  exit 1
fi
