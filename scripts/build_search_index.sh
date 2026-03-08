#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="exampleSite"
THEMES_DIR="../.."
DEST_DIR="./public-search"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source)
      SOURCE_DIR="$2"
      shift 2
      ;;
    --themes-dir)
      THEMES_DIR="$2"
      shift 2
      ;;
    --destination)
      DEST_DIR="$2"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if ! command -v hugo >/dev/null 2>&1; then
  echo "ERROR: hugo is required." >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "ERROR: jq is required." >&2
  exit 1
fi

hugo --source "$SOURCE_DIR" --themesDir "$THEMES_DIR" --destination "$DEST_DIR" >/dev/null

INDEX_FILE="$DEST_DIR/index.json"
if [[ ! -f "$INDEX_FILE" ]]; then
  echo "ERROR: index file not found at $INDEX_FILE" >&2
  exit 1
fi

jq empty "$INDEX_FILE" >/dev/null
COUNT=$(jq 'length' "$INDEX_FILE")

echo "Built search index: $INDEX_FILE"
echo "Documents: $COUNT"
