# Hugo Theme EasyHack

EasyHack is a security-focused Hugo blog theme.

## Naming

- Theme display name: `EasyHack`
- Recommended repository name: `hugo-theme-easyhack`
- Theme folder name used by Hugo in this project: `easyhack-theme`

## Requirements

- Hugo `>= 0.146.0`

## Quick Start

```bash
hugo server --source exampleSite --themesDir ../.. --disableFastRender
```

Build demo site:

```bash
hugo --source exampleSite --themesDir ../.. --destination ./public-demo
```

## Theme Structure

- `layouts/` templates
- `layouts/_partials/` modern partials structure
- `assets/` Hugo Pipes assets
- `static/` static files
- `i18n/` localization files
- `data/` theme data files
- `config/_default/` starter config templates
- `exampleSite/` runnable demo site

## Install Into Your Site

1. Copy this theme into your site `themes/easyhack-theme`.
2. Set `theme = "easyhack-theme"` in site `hugo.toml`.
3. Copy needed params/menu from `config/_default/hugo.toml`.

## Search

Search page template exists at `/search/` and outputs can include JSON via:

```toml
[outputs]
home = ["HTML", "RSS", "JSON"]
```

Default search provider is `local`, reading `/index.json`.

To enable Algolia, configure:

```toml
[params.search]
provider = "algolia"
hits_per_page = 8

  [params.search.algolia]
  app_id = "YOUR_APP_ID"
  search_api_key = "YOUR_SEARCH_ONLY_API_KEY"
  index_name = "YOUR_INDEX_NAME"
```

Do not use Admin API keys in frontend code. Use Search-only API keys.

More details:

- Index contract and sync scripts: `docs/integrations/algolia.md`
- CI example workflow: `.github/workflows/algolia-sync.example.yml`
