#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

LABEL="com.opengrok.aosp"
INDEX_LABEL="com.opengrok.aosp.indexer"
DOMAIN="gui/$(id -u)"

if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
  echo "Tomcat: loaded in launchd as $LABEL"
else
  echo "Tomcat: not loaded in launchd"
fi

if curl -fsS --max-time 2 "$OPENGROK_URL/" >/dev/null 2>&1; then
  echo "Web:    reachable at $OPENGROK_URL/"
else
  echo "Web:    not reachable"
fi

if launchctl print "$DOMAIN/$INDEX_LABEL" 2>/dev/null | grep -q "state = running"; then
  echo "Indexer: running under launchd label $INDEX_LABEL"
elif launchctl print "$DOMAIN/$INDEX_LABEL" >/dev/null 2>&1; then
  echo "Indexer: loaded but not running"
else
  echo "Indexer: stopped"
fi

echo
echo "Search tips:"
echo "  Source text: use Full Search, e.g. $OPENGROK_URL/search?full=ActivityManager"
echo "  Definition:  use Definition,  e.g. $OPENGROK_URL/search?defs=ActivityManagerService"
echo "  File path:   use File Path,   e.g. $OPENGROK_URL/search?path=activitymanagerservice"
echo "  History search is not available because Git history indexing is disabled."
echo
echo "Latest indexer log:"
tail -n 40 "$ROOT/logs/indexer.log" 2>/dev/null || true
