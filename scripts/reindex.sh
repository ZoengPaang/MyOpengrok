#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

"$SCRIPT_DIR/wait-for-web.sh"

JAVA_OPTS=($INDEXER_JAVA_OPTS)

"$JAVA_HOME/bin/java" "${JAVA_OPTS[@]}" -jar "$OPENGROK_JAR" \
  -s "$SOURCE_ROOT" \
  -d "$DATA_ROOT" \
  -c "$CTAGS" \
  -W "$CONFIG_FILE" \
  -U "$OPENGROK_URL" \
  --progress \
  "${INDEXER_ARGS[@]}"
