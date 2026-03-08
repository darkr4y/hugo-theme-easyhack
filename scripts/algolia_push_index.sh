#!/usr/bin/env bash
set -euo pipefail

INDEX_FILE="${1:-}"
SETTINGS_FILE="${ALGOLIA_SETTINGS_FILE:-config/algolia/settings.json}"
DRY_RUN="${DRY_RUN:-0}"

require_env() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    echo "ERROR: missing required environment variable: $name" >&2
    exit 1
  fi
}

if [[ -z "$INDEX_FILE" ]]; then
  echo "Usage: ALGOLIA_APP_ID=... ALGOLIA_ADMIN_API_KEY=... ALGOLIA_INDEX_NAME=... $0 <path-to-index.json>" >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "ERROR: jq is required." >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "ERROR: curl is required." >&2
  exit 1
fi

if [[ ! -f "$INDEX_FILE" ]]; then
  echo "ERROR: index file not found: $INDEX_FILE" >&2
  exit 1
fi

if [[ ! -f "$SETTINGS_FILE" ]]; then
  echo "ERROR: settings file not found: $SETTINGS_FILE" >&2
  exit 1
fi

require_env ALGOLIA_APP_ID
require_env ALGOLIA_ADMIN_API_KEY
require_env ALGOLIA_INDEX_NAME

jq empty "$INDEX_FILE" >/dev/null
jq empty "$SETTINGS_FILE" >/dev/null

DOC_COUNT=$(jq 'length' "$INDEX_FILE")
ALGOLIA_HOST="https://${ALGOLIA_APP_ID}-dsn.algolia.net"
INDEX_PATH="/1/indexes/${ALGOLIA_INDEX_NAME}"

BATCH_FILE=$(mktemp)
trap 'rm -f "$BATCH_FILE"' EXIT
jq -c '{requests: [.[] | {action: "addObject", body: .}]}' "$INDEX_FILE" > "$BATCH_FILE"

if [[ "$DRY_RUN" == "1" ]]; then
  echo "[DRY RUN] Algolia host: $ALGOLIA_HOST"
  echo "[DRY RUN] Index: $ALGOLIA_INDEX_NAME"
  echo "[DRY RUN] Documents: $DOC_COUNT"
  echo "[DRY RUN] Settings file: $SETTINGS_FILE"
  exit 0
fi

AUTH_HEADERS=(
  -H "x-algolia-application-id: ${ALGOLIA_APP_ID}"
  -H "x-algolia-api-key: ${ALGOLIA_ADMIN_API_KEY}"
  -H "content-type: application/json"
)

# Keep index behavior consistent with field contract.
curl -fsS -X PUT "${ALGOLIA_HOST}${INDEX_PATH}/settings" "${AUTH_HEADERS[@]}" --data-binary "@${SETTINGS_FILE}" >/dev/null

# Replace all objects to avoid stale records.
curl -fsS -X POST "${ALGOLIA_HOST}${INDEX_PATH}/clear" "${AUTH_HEADERS[@]}" --data '{}' >/dev/null
curl -fsS -X POST "${ALGOLIA_HOST}${INDEX_PATH}/batch" "${AUTH_HEADERS[@]}" --data-binary "@${BATCH_FILE}" >/dev/null

echo "Algolia sync complete."
echo "Index: $ALGOLIA_INDEX_NAME"
echo "Documents uploaded: $DOC_COUNT"
