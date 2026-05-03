#!/usr/bin/env bash

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export PATH="/opt/homebrew/bin:$JAVA_HOME/bin:$PATH"

export CATALINA_HOME="/opt/homebrew/opt/tomcat@10/libexec"
export CATALINA_BASE="$ROOT/tomcat-base"

export OPENGROK_VERSION="1.14.11"
export OPENGROK_HOME="$ROOT/dist/opengrok-$OPENGROK_VERSION"
export OPENGROK_JAR="$OPENGROK_HOME/lib/opengrok.jar"
export OPENGROK_WAR="$OPENGROK_HOME/lib/source.war"
export OPENGROK_TOOLS="$ROOT/dist/opengrok_tools-$OPENGROK_VERSION/src/main/python"

export SOURCE_ROOT="/Users/zoengpaang/OrbStack/ubuntu/home/zoengpaang/Work/AOSP/android"
export DATA_ROOT="$ROOT/data"
export CONFIG_FILE="$ROOT/etc/configuration.xml"
export CTAGS="/opt/homebrew/bin/ctags"
export OPENGROK_URL="http://localhost:8080/source"

export INDEXER_THREADS="${INDEXER_THREADS:-8}"
export INDEXER_MEMORY_MB="${INDEXER_MEMORY_MB:-256}"
export INDEXER_JAVA_OPTS="${INDEXER_JAVA_OPTS:--Xms2g -Xmx8g}"

INDEXER_IGNORE_ARGS=(
  -i d:.repo
  -i d:.git
  -i d:out
  -i d:dist
  -i d:.gradle
  -i d:bazel-out
  -i d:node_modules
  -i f:*.apk
  -i f:*.apex
  -i f:*.dex
  -i f:*.class
  -i f:*.o
  -i f:*.a
  -i f:*.so
  -i f:*.jar
  -i f:*.zip
  -i f:*.tar
  -i f:*.gz
  -i f:*.xz
  -i f:*.lz4
  -i f:*.zst
  -i f:*.img
)

INDEXER_ARGS=(
  -T "$INDEXER_THREADS"
  -m "$INDEXER_MEMORY_MB"
  -e
  --depth 0
  --disableRepository git
  --leadingWildCards on
  "${INDEXER_IGNORE_ARGS[@]}"
)
