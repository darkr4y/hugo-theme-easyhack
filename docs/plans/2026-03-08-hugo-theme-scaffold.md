# Hugo Theme Scaffold Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a standard publishable Hugo theme scaffold around existing EasyHack templates, keeping current behavior and adding runnable example site and docs.

**Architecture:** Preserve existing `layouts/static/archetypes` behavior, add canonical scaffold directories (`assets`, `i18n`, `data`, `config/_default`, `exampleSite`), and introduce safe template defaults. Keep runtime compatibility with current folder name while normalizing public naming to `hugo-theme-easyhack`.

**Tech Stack:** Hugo templates (Go template), TOML config, Markdown docs, CSS/JS static assets.

---

### Task 1: Add Scaffold Verification Script (RED)

**Files:**
- Create: `scripts/verify_scaffold.sh`

**Step 1: Write the failing test/check script**

```bash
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
)
for p in "${required[@]}"; do
  [ -e "$p" ] || { echo "MISSING: $p"; exit 1; }
done
hugo --source exampleSite --themesDir ../.. --destination /tmp/easyhack-theme-build-test >/dev/null
```

**Step 2: Run check to verify it fails (before scaffolding exists)**

Run: `bash scripts/verify_scaffold.sh`
Expected: FAIL with `MISSING:` entries.

**Step 3: Make script executable**

Run: `chmod +x scripts/verify_scaffold.sh`

**Step 4: Re-run check after implementation tasks**

Run: `bash scripts/verify_scaffold.sh`
Expected: PASS.

**Step 5: Commit**

```bash
git add scripts/verify_scaffold.sh
git commit -m "test: add scaffold verification script"
```

### Task 2: Create Standard Theme Directories and Seed Files (GREEN)

**Files:**
- Create: `assets/js/main.js`
- Create: `assets/css/main.css`
- Create: `i18n/en.toml`
- Create: `i18n/zh.toml`
- Create: `data/social.toml`
- Create: `config/_default/hugo.toml`

**Step 1: Create minimal assets files**

```js
// assets/js/main.js
console.log("easyhack theme assets loaded");
```

```css
/* assets/css/main.css */
:root { --easyhack-accent: #0ea5e9; }
```

**Step 2: Create minimal i18n keys**

```toml
# i18n/en.toml
[search]
other = "Search"
```

```toml
# i18n/zh.toml
[search]
other = "搜索"
```

**Step 3: Create sample data and default config template**

```toml
# data/social.toml
[[links]]
name = "GitHub"
url = "https://github.com/"
```

```toml
# config/_default/hugo.toml
paginate = 20
[params]
  description = "EasyHack theme"
  keyword = "security,blog"
```

**Step 4: Run scaffold check**

Run: `bash scripts/verify_scaffold.sh`
Expected: still may fail until `exampleSite` is added.

**Step 5: Commit**

```bash
git add assets i18n data config
git commit -m "feat: add standard scaffold directories"
```

### Task 3: Add Runnable `exampleSite`

**Files:**
- Create: `exampleSite/hugo.toml`
- Create: `exampleSite/content/_index.md`
- Create: `exampleSite/content/post/hello-easyhack.md`
- Create: `exampleSite/content/notes/welcome.md`

**Step 1: Write exampleSite config**

```toml
baseURL = "https://example.org/"
languageCode = "zh-cn"
title = "EasyHack Demo"
theme = "easyhack-theme"

[params]
  author = "EasyHack"
  description = "A demo site for EasyHack Hugo theme"
  keyword = "easyhack,hugo,theme"

[menu]
  [[menu.main]]
    name = "Home"
    url = "/"
    weight = 1
  [[menu.main]]
    name = "Posts"
    url = "/post/"
    weight = 2
```

**Step 2: Add sample content pages**

```markdown
---
title: "Hello EasyHack"
date: 2026-03-08T00:00:00Z
type: "post"
---
This is a demo post.
```

**Step 3: Verify build works**

Run: `hugo --source exampleSite --themesDir ../.. --destination /tmp/easyhack-theme-build-test`
Expected: build completes with no template errors.

**Step 4: Run scaffold check**

Run: `bash scripts/verify_scaffold.sh`
Expected: PASS.

**Step 5: Commit**

```bash
git add exampleSite
git commit -m "feat: add runnable exampleSite for theme"
```

### Task 4: Harden Template Defaults and Naming Metadata

**Files:**
- Modify: `theme.toml`
- Modify: `layouts/partials/head.html`
- Modify: `layouts/partials/sidebar.html`

**Step 1: Add failing check idea**
- Scenario: missing params in site config should not break template rendering.

**Step 2: Update theme metadata**
- Use `name = "EasyHack"`, add description, tags, homepage placeholder aligned with `hugo-theme-easyhack` naming guidance.

**Step 3: Add template fallbacks**
- In `head.html`, wrap params with `default` values.
- In `sidebar.html`, fallback to site title/author and optional profile image.

**Step 4: Verify demo build**

Run: `hugo --source exampleSite --themesDir ../.. --destination /tmp/easyhack-theme-build-test`
Expected: PASS.

**Step 5: Commit**

```bash
git add theme.toml layouts/partials/head.html layouts/partials/sidebar.html
git commit -m "refactor: harden params defaults and normalize theme metadata"
```

### Task 5: Add README and Initialize Git Repository

**Files:**
- Create: `README.md`

**Step 1: Write README**
- Include installation, directory structure, exampleSite run commands, naming convention note.

**Step 2: Verify end-to-end**

Run: `bash scripts/verify_scaffold.sh`
Expected: PASS.

Run: `hugo --source exampleSite --themesDir ../.. --destination /tmp/easyhack-theme-build-test`
Expected: PASS.

**Step 3: Initialize git repository**

Run: `git init`
Expected: `.git/` created.

**Step 4: First project commit**

```bash
git add .
git commit -m "feat: scaffold standard publishable Hugo theme structure"
```

**Step 5: Confirm status**

Run: `git status --short`
Expected: clean working tree.
