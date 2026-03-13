# EasyHack Hugo Theme - Agent Guidelines

**Last Updated**: 2026-03-09  
**Hugo Version**: v0.157.0+ (Using v0.146.0+ new template system)  
**Theme**: Hugo Theme

## Project Overview

EasyHack is a modern Hugo theme built on the v0.146.0+ template system with support for:
- Multilingual content (中文/English)
- Responsive design with dark mode
- Search functionality (local/Algolia)
- Social media integration
- Theme customization

## Project Structure

```
easyhack-theme/
├── layouts/              # Hugo templates (v0.146.0+ system)
│   ├── _partials/        # Reusable components
│   ├── home.html         # Homepage (was index.html)
│   ├── page.html         # Generic pages (about, links, etc.)
│   ├── list.html         # List pages
│   ├── section.html      # Section pages
│   ├── taxonomy.html     # Taxonomy pages
│   ├── term.html         # Term pages
│   ├── 404.html          # 404 error page
│   ├── search.html       # Search page
│   ├── links.html        # Friend links
│   ├── post/             # Post-specific templates
│   │   └── page.html     # Post single page
│   ├── recent/           # Recent posts section
│   │   └── list.html     # Recent posts list
│   ├── baseof.html       # Base template
│   ├── index.json        # JSON output format
│   └── robots.txt        # Robots metadata
├── assets/
│   ├── css/              # CSS stylesheets (Hugo Pipes)
│   └── js/               # JavaScript files
├── i18n/
│   ├── zh.toml           # Chinese translations
│   └── en.toml           # English translations
├── config/
│   └── _default/
│       └── hugo.toml     # Hugo configuration
├── exampleSite/          # Example/demo site
├── docs/
│   ├── hugo-v0146-migration.md
│   ├── layouts-optimization.md
│   └── template-lookup-analysis.md
└── README.md
```

## Template System (Hugo v0.146.0+)

### Key Changes from Previous System

| Old System | New System | Reason |
|-----------|-----------|--------|
| `_default/` directory | Root level templates | Root is now the default |
| `index.html` | `home.html` | Kind-based naming |
| `single.html` | `page.html` | Clearer semantics |
| `partials/` | `_partials/` | System dirs use `_` prefix |

### Template Lookup Order

**Homepage (Kind = home)**:
1. `home.html` ✅

**Generic Pages (Kind = page)**:
1. `page.html` ✅

**Post Pages (Kind = page, Type = post)**:
1. `post/page.html` ✅
2. `page.html` (fallback)

**Lists/Sections**:
1. `section.html` / `list.html`
2. `taxonomy.html` / `term.html`

## Content Types & Sorting

### Homepage (`layouts/home.html`)
- **Sort by**: `Date` (publication date, descending)
- **Display**: "发布于: YYYY-MM-DD" / "Published: YYYY-MM-DD"
- **Use case**: Newest articles first

### Recent Posts (`layouts/recent/list.html`)
- **Sort by**: `Lastmod` (last modification, descending)
- **Display**: "更新于: YYYY-MM-DD" / "Updated: YYYY-MM-DD"
- **Use case**: Most recently updated articles

### Generic Pages (`layouts/page.html`)
- **Metadata**: Title only (no dates/tags)
- **Use case**: Static pages (about, links, etc.)

### Post Pages (`layouts/post/page.html`)
- **Metadata**: Title, publication date, update date, reading time, categories, tags
- **Use case**: Article content

## Link Handling

### Permalink Usage Guidelines

| Context | Use | Reason |
|---------|-----|--------|
| Internal content links | `.RelPermalink` | Relative URLs for portability |
| Canonical SEO tag | `.Permalink` | Absolute URL for search engines |
| RSS/Feed links | `.Permalink` | Absolute URLs required for feeds |

**Exception**: Links in `_partials/head.html` use `.Permalink` for canonical and RSS (correct).

## CSS Pipeline & Naming

### CSS Build Pipeline
- Main site styles are generated in `layouts/_partials/head.html` via Hugo Pipes:
	- `assets/css/tokens.css`
	- `assets/css/shell.css`
	- `assets/css/content.css`
	- `assets/css/sidebar.css`
	- `assets/css/support.css`
	- `assets/css/mobile.css`
	- `assets/css/theme.css`
- These are concatenated/minified/fingerprinted into one `main.css` output.
- `assets/css/main.css` is an entrypoint note file and is not using `@import` for runtime loading.

### Conditional Stylesheet Loading
- `assets/css/github-markdown.css` is loaded only for `.IsPage` pages in `layouts/_partials/head.html`.
- Do not convert this back to site-wide loading unless explicitly required.

### Naming Conventions (Current)
- Use lowercase kebab-case CSS classes.
- Prefer semantic classes over anonymous wrappers.
- Canonical class for categories is `.post-category`.
- Keep `.post-catagory` only as compatibility alias in CSS (legacy typo support).
- For list rows, prefer:
	- `.post-item-title`
	- `.post-item-link`

## Internationalization (i18n)

### Translation Files
- `i18n/zh.toml` - Chinese (Simplified)
- `i18n/en.toml` - English

### Key Translation Keys

```toml
[published]
other = "发布于" / "Published"

[updated]
other = "更新于" / "Updated"

[read_time]
other = "分钟阅读" / "min read"

[recent_posts]
other = "最新文章" / "Recent"
```

## Build & Development Commands

### Build Static Site
```bash
hugo --source exampleSite --themesDir ../..
```

### Run Development Server
```bash
hugo server --source exampleSite --themesDir ../.. --disableFastRender
```

### Runtime Template Verification (Required for template edits)
```bash
bash scripts/verify_hugo_templates_runtime.sh
```

### Build with Specific Language
```bash
# Chinese only
hugo --themesDir ../.. --defaultLanguageInSubdir=false

# With all translations
hugo --themesDir ../..
```

## Common Development Tasks

### Add New Template
1. Create file in `layouts/`
2. Follow Hugo v0.146.0+ naming (e.g., `kind.html`)
3. Use `_partials/` for reusable components
4. Test with: `hugo --themesDir ../..`

### Add New Translation
1. Edit `i18n/zh.toml` and `i18n/en.toml`
2. Use in templates: `{{ i18n "key" | default "fallback" }}`
3. Test both languages: `hugo server --themesDir ../..`

### Modify List Sorting
1. Edit template (e.g., `layouts/home.html`)
2. Use `sort $pages "Field" "direction"`
3. Valid fields: `Date`, `Lastmod`, `Title`, `Weight`

## Best Practices

### DO ✅
- Use `.RelPermalink` for internal content links
- Use `_partials/` for reusable components
- Keep CSS naming semantic and consistent with template classes
- Group content-type-specific templates in subdirectories (e.g., `post/`)
- Add translations before adding new UI text
- Test with `hugo --themesDir ../..` before commit
- Use `kind.html` naming (e.g., `page.html`, `section.html`)

### DON'T ❌
- Use `.Permalink` for internal navigation links
- Keep partial templates in root level (use `_partials/`)
- Create duplicate templates with identical content
- Use old naming conventions (`index.html`, `single.html`)
- Skip internationalization for user-facing strings
- Reintroduce `@import` in `assets/css/main.css`
- Rename/remove legacy class aliases without compatibility check
- Store generated `public/` directory in version control

## Potential Pitfalls

### Dashboard URLs with Absolute Paths
**Problem**: Homepage links showing `https://example.org/post/xxx` instead of `/post/xxx`  
**Solution**: Use `.RelPermalink` instead of `.Permalink` in content links  
**Files involved**: `layouts/home.html`, `layouts/recent/list.html`

### Template Not Found
**Problem**: Changes to templates not reflecting  
**Solution**: Hugo caches templates. Restart server or hard rebuild:
```bash
hugo --ignoreCache --themesDir ../..
```

### Wrong Sort Order
**Problem**: Articles appearing in wrong order  
**Solution**: Check the sort field matches content front matter:
- `Date` → must have `date:` in front matter
- `Lastmod` → must have `lastmod:` in front matter

### Missing i18n Keys
**Problem**: Untranslated text showing key names  
**Solution**: Add missing keys to `i18n/zh.toml` and `i18n/en.toml`

## Testing Checklist

Before committing changes:
- [ ] `hugo --source exampleSite --themesDir ../..` builds without errors
- [ ] `bash scripts/verify_hugo_templates_runtime.sh` passes after template edits in `layouts/`
- [ ] No 404 pages in `public/`
- [ ] Homepage loads correctly
- [ ] Links use relative paths (not absolute URLs)
- [ ] Sorting order matches expectations
- [ ] Translations display correctly in both languages
- [ ] Search functionality working
- [ ] Mobile responsive design intact

## Reference Documentation

### Generated Docs
- [Hugo v0.146.0+ Migration](docs/hugo-v0146-migration.md)
- [Layouts Optimization](docs/layouts-optimization.md)
- [Template Lookup Analysis](docs/template-lookup-analysis.md)

### Official Hugo Docs
- [Hugo v0.146.0 New Template System](https://gohugo.io/templates/new-templatesystem-overview/)
- [Template Lookup Order](https://gohugo.io/templates/lookup-order/)
- [Hugo Page Kinds](https://gohugo.io/methods/page/kind/)

## Contributing Guidelines

1. **For layout changes**: Update both templates and this file
2. **For new templates**: Document in AGENTS.md
3. **For translations**: Update both language files
4. **For sorting logic**: Ensure consistency with sort descriptions above
5. **For bug fixes**: Reference the "Potential Pitfalls" section

## Version Info

- **Hugo**: v0.157.0+ (requires v0.146.0+ template system)
- **Theme System**: v0.146.0+ (new template system)
- **Last Migration**: 2026-03-08

---

**For AI Agents**: This file is maintained to help agents understand the project structure, conventions, and avoid common pitfalls. When working on this project, always:
1. Check the template system version and naming conventions
2. Verify sort order and translation keys
3. Use relative links for internal content
4. Test builds before suggesting changes
5. Maintain consistency with existing patterns
