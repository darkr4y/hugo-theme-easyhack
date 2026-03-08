#!/usr/bin/env bash
set -euo pipefail

required=(
  assets/js
  assets/css
  i18n
  data
  config/_default
  exampleSite
  README.md
  hugo.toml
)

for p in "${required[@]}"; do
  if [ ! -e "$p" ]; then
    echo "MISSING: $p"
    exit 1
  fi
done

hugo --source exampleSite --themesDir ../.. --destination /tmp/easyhack-theme-build-test >/dev/null

echo "OK: scaffold verified"
