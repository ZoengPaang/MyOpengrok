#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

for _ in {1..60}; do
  if curl -fsS --max-time 2 "$OPENGROK_URL/" >/dev/null 2>&1; then
    exit 0
  fi
  sleep 1
done

echo "Timed out waiting for $OPENGROK_URL/" >&2
exit 1
