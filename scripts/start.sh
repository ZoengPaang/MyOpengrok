#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

"$SCRIPT_DIR/deploy.sh"

LABEL="com.opengrok.aosp"
DOMAIN="gui/$(id -u)"
PLIST="$ROOT/launchd/$LABEL.plist"

if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
  launchctl bootout "$DOMAIN" "$PLIST" >/dev/null 2>&1 || true
fi

launchctl bootstrap "$DOMAIN" "$PLIST"
"$SCRIPT_DIR/wait-for-web.sh"
echo "OpenGrok web is available at $OPENGROK_URL/"
