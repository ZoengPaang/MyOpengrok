#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

touch "$ROOT/logs/indexer.log"

if [[ -f "$CATALINA_BASE/logs/catalina.out" ]]; then
  tail -n 120 -f "$CATALINA_BASE/logs/catalina.out" "$ROOT/logs/indexer.log"
else
  tail -n 120 -f "$ROOT/logs/indexer.log"
fi
