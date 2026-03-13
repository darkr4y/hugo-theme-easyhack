# Security & Theme Audit

Last reviewed: 2026-03-13

## 1. Hardcoded Credential Audit

### Scope

- Current tracked files in the repository
- Reachable git history (`git rev-list --all`) after fetching full history

### How to Re-run

```bash
git fetch --unshallow origin 2>/dev/null || true
bash scripts/audit_secrets.sh
```

### Result

No hardcoded credential-like values were found in the current tree or reachable git history during this audit.

### Notes

- Placeholder examples such as `YOUR_SEARCH_ONLY_API_KEY` and empty strings are intentionally ignored.
- Environment-variable driven usage is present and is the preferred pattern here, for example:
  - `scripts/algolia_push_index.sh`
  - `docs/ALGOLIA.md`
- The frontend Algolia configuration documents a **search-only** key, while the admin key stays in CI/backend environment variables. That separation is correct for this theme.

## 2. Hugo Theme Conformance Review

The theme is largely aligned with the documented Hugo v0.146.0+ conventions already captured in `AGENTS.md`.

### What is already good

- Uses the new root-level template system (`layouts/home.html`, `layouts/page.html`, `layouts/post/page.html`)
- Uses `_partials/` for reusable partials
- Uses `.RelPermalink` for internal content links and `.Permalink` only where absolute URLs are appropriate
- Keeps user-facing strings internationalized through `i18n/`
- Uses Hugo Pipes for CSS concatenation/minification/fingerprinting
- Loads `github-markdown.css` conditionally instead of site-wide
- Includes integrity hashes for generated assets in `layouts/_partials/head.html`

## 3. Recommended Improvements

These are improvements worth considering, but they are not blocking issues based on the current audit:

1. **Run secret auditing in CI**
   - Add `bash scripts/audit_secrets.sh` to PR/release validation so regressions are caught before merge.
2. **Add explicit dependency preflight checks to verification scripts**
   - The existing verification scripts depend on tools such as `hugo`, `rg`, `curl`, and `jq`; checking for them up front would produce clearer failures in fresh environments.
3. **Document deployment-side security headers**
   - Because this is a Hugo theme, CSP, `Referrer-Policy`, and similar headers usually belong in the hosting layer; documenting a recommended baseline would help downstream users.
4. **Keep secrets out of example configs**
   - Continue using empty strings, placeholders, or environment variables only in `exampleSite/`, `hugo.toml.example`, and docs.

## 4. Validation Commands

For future reviews, use this sequence:

```bash
bash scripts/audit_secrets.sh
bash scripts/verify_scaffold.sh
bash scripts/verify_hugo_templates_runtime.sh
bash scripts/verify_sidebar_home_recent.sh
```
