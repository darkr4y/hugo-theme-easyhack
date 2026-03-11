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
  if ! rg -q --fixed-strings -- "$pattern" "$file"; then
    echo "FAIL: $message"
    fail=1
  fi
}

assert_not_contains() {
  local file="$1"
  local pattern="$2"
  local message="$3"
  if rg -q --fixed-strings -- "$pattern" "$file"; then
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

assert_contains "$HOME_HTML" "social-control-btn" "sidebar should render compact social control buttons"
assert_contains "$HOME_HTML" "social-controls" "desktop sidebar should keep separate social controls row"
assert_contains "$HOME_HTML" "mobile-social-control" "sidebar should render mobile-only social controls"
assert_not_contains "$HOME_HTML" "<h3>Recent Posts</h3>" "Recent Posts block should not be rendered in sidebar"
assert_contains "$HOME_HTML" "sidebar-controls" "sidebar should render controls block"
assert_not_contains "$HOME_HTML" "header-controls" "header controls should be removed"
assert_contains "$HOME_HTML" "language-toggle" "sidebar should render language toggle button"
assert_contains "$HOME_HTML" "data-lang-current=\"zh\"" "zh page should expose current language state"
assert_contains "$HOME_HTML" "data-lang-target=\"en\"" "zh page should expose target language state"
assert_contains "$EN_HOME_HTML" "data-lang-current=\"en\"" "en page should expose current language state"
assert_contains "$EN_HOME_HTML" "data-lang-target=\"zh\"" "en page should expose target language state"
assert_contains "$HOME_HTML" "fa-solid fa-language" "language toggle should include language icon"
assert_not_contains "$HOME_HTML" "language-switch" "sidebar should not render old multi-language switch list"
assert_contains "$HOME_HTML" ">EN<" "zh page should show EN toggle entry"
assert_contains "$EN_HOME_HTML" ">中文<" "en page should show 中文 toggle entry"
assert_contains "$HOME_HTML" "data-theme-toggle" "sidebar should render theme toggle button"
assert_contains "$HOME_HTML" "data-theme-auto-label=\"跟随系统\"" "zh page should expose auto theme label"
assert_contains "$EN_HOME_HTML" "data-theme-auto-label=\"Auto\"" "en page should expose auto theme label"
assert_contains "$HOME_HTML" "title=\"点击切换 自动/深色/浅色\"" "zh page should expose theme cycle hint"
assert_contains "$EN_HOME_HTML" "title=\"Click to cycle Auto/Dark/Light\"" "en page should expose theme cycle hint"
assert_contains "$HOME_HTML" ">关于<" "zh sidebar navigation should include localized About"
assert_contains "$HOME_HTML" ">友情链接<" "zh sidebar navigation should include localized Friend Links"
assert_contains "$HOME_HTML" ">最新文章<" "zh sidebar navigation should include localized Recent Posts"
assert_contains "$EN_HOME_HTML" ">About<" "en sidebar navigation should include About"
assert_contains "$EN_HOME_HTML" ">Links<" "en sidebar navigation should include localized Friend Links"
assert_contains "$EN_HOME_HTML" ">Recent<" "en sidebar navigation should include localized Recent Posts"
assert_contains "$HOME_HTML" "<h2 class=\"section-title\">" "home page section title should not include icon style"
assert_contains "$HOME_HTML" "首页" "home page section title should render localized content text"
assert_not_contains "$HOME_HTML" "section-title-with-icon" "home page section title icon style should be removed"
assert_contains "$HOME_HTML" "content-intro" "home page should keep intro block"
assert_contains "$HOME_HTML" "data-daily-quote" "home page intro should support auto quote loading"
assert_contains "$HOME_HTML" "<div class=\"post-summary\">" "home page content block should use post summary layout"
assert_contains "$RECENT_HTML" "<h2 class=\"section-title\">" "recent page should have section title"
assert_not_contains "$RECENT_HTML" "content-intro" "recent page should not include content intro"
assert_contains "$HOME_HTML" "© Copyright 2022~$CURRENT_YEAR" "copyright should include current year range"
assert_contains "$HOME_HTML" "fa-brands fa-github" "social links should use font-awesome icon classes"
assert_contains "$HOME_HTML" "vendor/fontawesome/css/all.min.css" "head should load Font Awesome stylesheet"
assert_not_contains "$HOME_HTML" "social-link-name" "social controls should hide verbose social labels"

assert_contains "layouts/home.html" ".Paginate" "home template should support pagination"
assert_contains "layouts/recent/list.html" ".Paginate" "recent template should support pagination"
assert_contains "assets/css/base.css" "display: inline-flex;" "social links should keep compact button layout"
assert_contains "assets/css/mobile.css" ".profile {" "mobile styles should define profile behavior"
assert_contains "assets/css/mobile.css" "display: none;" "mobile profile should be hidden for simplified sidebar"
assert_contains "assets/css/mobile.css" "flex-wrap: nowrap;" "mobile controls should stay in one line"
assert_contains "assets/css/mobile.css" "overflow-x: auto;" "mobile controls should allow horizontal scrolling on small screens"
assert_contains "assets/css/mobile.css" "justify-content: center;" "mobile nav and controls should be horizontally centered"
assert_contains "assets/css/mobile.css" "align-items: center;" "mobile nav and controls should be vertically centered"
assert_contains "assets/css/mobile.css" "padding: var(--sidebar-mobile-vpad) var(--sidebar-mobile-hpad);" "mobile nav and controls should use consistent vertical whitespace"
assert_contains "assets/css/mobile.css" "--sidebar-mobile-vpad" "mobile sidebar should define a shared vertical spacing token"
assert_contains "assets/css/mobile.css" "padding-top: 0;" "mobile nav should not add extra top padding"
assert_contains "assets/css/base.css" ".social-links-icons {" "desktop social row should keep icon list container"
assert_contains "assets/css/base.css" "display: flex;" "desktop social row should keep horizontal icon layout"
assert_contains "assets/css/base.css" ".social-controls .social-control-btn {" "desktop social controls should have dedicated style scope"
assert_contains "assets/css/base.css" "border-radius: 999px;" "desktop social controls should keep circular style"
assert_contains "assets/css/theme.css" ":root[data-theme=\"dark\"] {" "dark theme should provide variable overrides"
assert_contains "assets/css/theme.css" "--search-em-highlight: #FFFFFF;" "dark theme should define search highlight variable"
assert_contains "assets/css/theme.css" ":root[data-theme=\"dark\"] .sidebar-control-btn" "dark theme should style sidebar controls"
assert_contains "assets/css/theme.css" "/* 自动模式 - 根据系统偏好自动切换 */" "theme css should support auto mode"
assert_contains "assets/css/base.css" ".mobile-social-control {" "desktop should hide mobile-only social controls"
assert_contains "assets/css/mobile.css" ".social-controls {" "mobile styles should hide desktop social row"
assert_contains "assets/css/mobile.css" ".mobile-social-control {" "mobile styles should show mobile social controls"
assert_contains "assets/css/mobile.css" ".sidebar-controls .sidebar-control-btn {" "mobile unified controls should normalize button sizing"
assert_contains "assets/css/mobile.css" "--sidebar-mobile-row-height: 30px;" "mobile unified controls should define shared row height"
assert_contains "assets/css/mobile.css" "min-height: var(--sidebar-mobile-row-height);" "mobile unified controls should keep equal button heights"
assert_contains "assets/js/main.js" "data-theme-auto-label" "theme state logic should support explicit auto label"
assert_contains "assets/js/main.js" "getNextThemeMode" "theme switch should use explicit mode transitions"
assert_not_contains "assets/js/main.js" "addEventListener(\"dblclick\"" "theme switch should not depend on double-click reset"
assert_contains "assets/js/main.js" "easyhack-daily-quote::" "daily quote should persist with per-day cache key"
assert_contains "assets/js/main.js" "readCachedQuote" "daily quote should read cache before network request"
assert_contains "assets/js/main.js" "writeCachedQuote" "daily quote should write cache after network request"

if [ "$fail" -ne 0 ]; then
  exit 1
fi

echo "OK: sidebar/home/recent checks passed"
