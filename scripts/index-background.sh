#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

mkdir -p "$ROOT/logs"

LABEL="com.opengrok.aosp.indexer"
DOMAIN="gui/$(id -u)"
PLIST="$ROOT/launchd/$LABEL.plist"

if launchctl print "$DOMAIN/$LABEL" 2>/dev/null | grep -q "state = running"; then
  echo "Indexer already running under launchd label $LABEL"
  exit 0
fi

if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
  launchctl bootout "$DOMAIN" "$PLIST" >/dev/null 2>&1 || true
fi

: > "$ROOT/logs/indexer.log"
launchctl bootstrap "$DOMAIN" "$PLIST"
echo "Started OpenGrok indexer under launchd label $LABEL"
echo "Log: $ROOT/logs/indexer.log"
