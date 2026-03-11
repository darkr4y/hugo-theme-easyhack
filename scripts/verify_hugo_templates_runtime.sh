#!/usr/bin/env bash
set -euo pipefail

PORT="${1:-1315}"

pick_free_port() {
  local start_port="$1"
  local p
  for p in $(seq "$start_port" $((start_port + 20))); do
    if ! lsof -nP -iTCP:"$p" -sTCP:LISTEN >/dev/null 2>&1; then
      echo "$p"
      return 0
    fi
  done
  return 1
}

if ! PORT="$(pick_free_port "$PORT")"; then
  echo "FAIL: no free port found in range ${1:-1315}..$(( ${1:-1315} + 20 ))"
  exit 1
fi

BASE_URL="http://127.0.0.1:${PORT}"
LOG_FILE="$(mktemp)"

cleanup() {
  if [ -n "${SERVER_PID:-}" ] && kill -0 "$SERVER_PID" 2>/dev/null; then
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
  rm -f "$LOG_FILE"
}
trap cleanup EXIT

hugo server --source exampleSite --themesDir ../.. --disableFastRender --bind 127.0.0.1 --port "$PORT" >"$LOG_FILE" 2>&1 &
SERVER_PID=$!

ready=0
for _ in $(seq 1 30); do
  if rg -q "Web Server is available|Press Ctrl\\+C to stop|Built in" "$LOG_FILE"; then
    ready=1
    break
  fi

  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "FAIL: hugo server exited unexpectedly"
    cat "$LOG_FILE"
    exit 1
  fi

  sleep 1
done

if [ "$ready" -ne 1 ]; then
  echo "FAIL: hugo server did not become ready within timeout"
  cat "$LOG_FILE"
  exit 1
fi

if rg -n "error calling|can't evaluate field|template: .* failed|execute of template failed|panic:" "$LOG_FILE"; then
  echo "FAIL: runtime template errors detected"
  cat "$LOG_FILE"
  exit 1
fi

check_page() {
  local path="$1"
  local code
  code="$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}${path}")"
  if [ "$code" != "200" ]; then
    echo "FAIL: ${path} returned HTTP ${code}"
    return 1
  fi
}

check_page "/"
check_page "/recent/"
check_page "/search/"
check_page "/en/"
check_page "/en/recent/"
check_page "/en/search/"

echo "OK: runtime template verification passed on port ${PORT}"