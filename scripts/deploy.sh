#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

mkdir -p "$DATA_ROOT" "$ROOT/etc" "$CATALINA_BASE/conf" "$CATALINA_BASE/webapps" \
  "$CATALINA_BASE/work" "$CATALINA_BASE/temp" "$CATALINA_BASE/logs" "$ROOT/logs"

if [[ ! -s "$CONFIG_FILE" ]]; then
  JAVA_OPTS=($INDEXER_JAVA_OPTS)
  "$JAVA_HOME/bin/java" "${JAVA_OPTS[@]}" -jar "$OPENGROK_JAR" \
    -s "$SOURCE_ROOT" \
    -d "$DATA_ROOT" \
    -c "$CTAGS" \
    -W "$CONFIG_FILE" \
    --noIndex \
    "${INDEXER_ARGS[@]}"
fi

rm -rf "$CATALINA_BASE/webapps/source"
python3 "$SCRIPT_DIR/repack-war.py" \
  --config "$CONFIG_FILE" \
  "$OPENGROK_WAR" \
  "$CATALINA_BASE/webapps/source.war"
