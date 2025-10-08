#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/daily-word-puzzle-173376-173387/backend"
cd "$WORKSPACE"
if [ ! -f package.json ]; then echo "package.json missing" >&2; exit 4; fi
if [ -f package-lock.json ]; then
  npm ci --no-audit --no-fund --quiet
else
  npm i --no-audit --no-fund --quiet
  # generate package-lock.json for determinism
  if [ ! -f package-lock.json ]; then npm i --package-lock-only --no-audit --no-fund --quiet; fi
fi
if [ ! -d node_modules ]; then echo "ERROR: npm install failed to produce node_modules" >&2; exit 5; fi
# quick evidence: print node, npm and express version
node -v && npm -v && node -e "console.log(require('express/package.json').version)" || true
