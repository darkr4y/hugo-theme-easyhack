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
EN_HOME_HTML="$TMP_DIR/en/index.html"
CURRENT_YEAR="$(date -u +%Y)"

if [ ! -f "$HOME_HTML" ]; then
  echo "FAIL: missing generated home page"
  exit 1
fi

if [ ! -f "$RECENT_HTML" ]; then
  echo "FAIL: missing generated recent page"
  exit 1
fi

if [ ! -f "$EN_HOME_HTML" ]; then
  echo "FAIL: missing generated english home page"
  exit 1
fi

assert_contains "$HOME_HTML" "social-links-icons" "sidebar social links should use icon-style layout"
assert_not_contains "$HOME_HTML" "<h3>Recent Posts</h3>" "Recent Posts block should not be rendered in sidebar"
assert_contains "$HOME_HTML" "header-controls" "header should render controls block"
assert_contains "$HOME_HTML" "language-switch" "header should render language switcher"
assert_contains "$HOME_HTML" ">ZH<" "language switcher should contain ZH option"
assert_contains "$HOME_HTML" ">EN<" "language switcher should contain EN option"
assert_contains "$HOME_HTML" "data-theme-toggle" "header should render theme toggle button"
assert_contains "$HOME_HTML" ">About<" "sidebar navigation should include About"
assert_contains "$HOME_HTML" ">Friend Links<" "sidebar navigation should include Friend Links"
assert_contains "$HOME_HTML" ">Recent Posts<" "sidebar navigation should include Recent Posts entry"
assert_contains "$HOME_HTML" "<h2 class=\"section-title section-title-with-icon\">" "home page section title should include icon style"
assert_contains "$HOME_HTML" "content-intro" "home page should keep intro block"
assert_contains "$HOME_HTML" "<div class=\"post-summary\">" "home page content block should use post summary layout"
assert_contains "$RECENT_HTML" "<h2 class=\"section-title\">" "recent page should have section title"
assert_not_contains "$RECENT_HTML" "content-intro" "recent page should not include content intro"
assert_contains "$HOME_HTML" "© Copyright 2022 - $CURRENT_YEAR" "copyright should include current year"
assert_contains "$HOME_HTML" "fa-brands fa-github" "social links should use font-awesome icon classes"
assert_contains "$HOME_HTML" "fontawesome-free" "head should load Font Awesome stylesheet"

assert_contains "layouts/home.html" ".Paginate" "home template should support pagination"
assert_contains "layouts/recent/list.html" ".Paginate" "recent template should support pagination"

if [ "$fail" -ne 0 ]; then
  exit 1
fi

echo "OK: sidebar/home/recent checks passed"
