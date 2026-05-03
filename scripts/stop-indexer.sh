#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

LABEL="com.opengrok.aosp.indexer"
DOMAIN="gui/$(id -u)"
PLIST="$ROOT/launchd/$LABEL.plist"

if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
  launchctl bootout "$DOMAIN" "$PLIST"
else
  echo "Indexer is not loaded in launchd"
fi
