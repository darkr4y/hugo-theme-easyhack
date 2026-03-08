#!/usr/bin/env bash
set -euo pipefail

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

hugo --source exampleSite --themesDir ../.. --destination "$TMP_DIR" >/dev/null

fail=0

assert_contains() {
  local file="$1"
  local pattern="$2"
  local message="$3"
  if ! rg -q --fixed-strings "$pattern" "$file"; then
    echo "FAIL: $message"
    fail=1
  fi
}

assert_not_contains() {
  local file="$1"
  local pattern="$2"
  local message="$3"
  if rg -q --fixed-strings "$pattern" "$file"; then
    echo "FAIL: $message"
    fail=1
  fi
}

HOME_HTML="$TMP_DIR/index.html"
RECENT_HTML="$TMP_DIR/recent/index.html"
CURRENT_YEAR="$(date -u +%Y)"

if [ ! -f "$HOME_HTML" ]; then
  echo "FAIL: missing generated home page"
  exit 1
fi

if [ ! -f "$RECENT_HTML" ]; then
  echo "FAIL: missing generated recent page"
  exit 1
fi

assert_contains "$HOME_HTML" "social-links-icons" "sidebar social links should use icon-style layout"
assert_not_contains "$HOME_HTML" "<h3>Recent Posts</h3>" "Recent Posts block should not be rendered in sidebar"
assert_contains "$HOME_HTML" ">About<" "sidebar navigation should include About"
assert_contains "$HOME_HTML" ">Friend Links<" "sidebar navigation should include Friend Links"
assert_contains "$HOME_HTML" ">Recent Posts<" "sidebar navigation should include Recent Posts entry"
assert_contains "$HOME_HTML" "<h2 class=\"section-title\">Content</h2>" "home page section title should be Content"
assert_contains "$HOME_HTML" "content-intro" "home page should keep intro block"
assert_contains "$RECENT_HTML" "<h2 class=\"section-title\">Recent Posts</h2>" "recent page should have section title"
assert_not_contains "$RECENT_HTML" "content-intro" "recent page should not include content intro"
assert_contains "$HOME_HTML" "© Copyright 2022 - $CURRENT_YEAR" "copyright should include current year"

if [ "$fail" -ne 0 ]; then
  exit 1
fi

echo "OK: sidebar/home/recent checks passed"
