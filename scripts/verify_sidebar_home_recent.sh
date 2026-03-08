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
assert_contains "$HOME_HTML" "sidebar-controls" "sidebar should render controls block"
assert_not_contains "$HOME_HTML" "header-controls" "header controls should be removed"
assert_contains "$HOME_HTML" "language-toggle" "sidebar should render language toggle button"
assert_not_contains "$HOME_HTML" "language-switch" "sidebar should not render old multi-language switch list"
assert_contains "$HOME_HTML" ">EN<" "zh page should show EN toggle entry"
assert_contains "$EN_HOME_HTML" ">中文<" "en page should show 中文 toggle entry"
assert_contains "$HOME_HTML" "data-theme-toggle" "sidebar should render theme toggle button"
assert_contains "$HOME_HTML" ">关于<" "zh sidebar navigation should include localized About"
assert_contains "$HOME_HTML" ">友情链接<" "zh sidebar navigation should include localized Friend Links"
assert_contains "$HOME_HTML" ">最新文章<" "zh sidebar navigation should include localized Recent Posts"
assert_contains "$EN_HOME_HTML" ">About<" "en sidebar navigation should include About"
assert_contains "$EN_HOME_HTML" ">Friend Links<" "en sidebar navigation should include Friend Links"
assert_contains "$EN_HOME_HTML" ">Recent Posts<" "en sidebar navigation should include Recent Posts"
assert_contains "$HOME_HTML" "<h2 class=\"section-title\">" "home page section title should not include icon style"
assert_contains "$HOME_HTML" "内容" "home page section title should render localized content text"
assert_not_contains "$HOME_HTML" "section-title-with-icon" "home page section title icon style should be removed"
assert_contains "$HOME_HTML" "content-intro" "home page should keep intro block"
assert_contains "$HOME_HTML" "data-daily-quote" "home page intro should support auto quote loading"
assert_contains "$HOME_HTML" "<div class=\"post-summary\">" "home page content block should use post summary layout"
assert_contains "$RECENT_HTML" "<h2 class=\"section-title\">" "recent page should have section title"
assert_not_contains "$RECENT_HTML" "content-intro" "recent page should not include content intro"
assert_contains "$HOME_HTML" "© Copyright 2022 - $CURRENT_YEAR" "copyright should include current year"
assert_contains "$HOME_HTML" "fa-brands fa-github" "social links should use font-awesome icon classes"
assert_contains "$HOME_HTML" "fontawesome-free" "head should load Font Awesome stylesheet"

assert_contains "layouts/home.html" ".Paginate" "home template should support pagination"
assert_contains "layouts/recent/list.html" ".Paginate" "recent template should support pagination"
assert_contains "assets/css/main.css" "font-size: 16px;" "social icons should be larger but within circles"
assert_contains "assets/css/main.css" "margin: 12px auto;" "profile image should be centered horizontally"

if [ "$fail" -ne 0 ]; then
  exit 1
fi

echo "OK: sidebar/home/recent checks passed"
