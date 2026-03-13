# EasyHack

[![Hugo Version](https://img.shields.io/badge/Hugo-%3E=0.146.0-blue.svg)](https://gohugo.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**EasyHack** is a clean, security-focused Hugo blog theme designed for technical blogs, security researchers, and developers.

[Demo Site](https://www.blackh4t.org/) | [Report Bug](https://github.com/darkr4y/hugo-theme-easyhack/issues) | [中文文档](README.zh.md)

## ✨ Features

- 🎨 **Clean & Minimal Design** - Focus on content with distraction-free reading experience
- 🌓 **Dark/Light Theme** - Auto/manual theme switching with persistent preferences
- 🔍 **Powerful Search** - Built-in local search + optional Algolia integration
- 🌐 **i18n Ready** - Multi-language support (English & Chinese included)
- 📱 **Fully Responsive** - Mobile-first design that works on all devices
- ⚡ **Performance Optimized** - Fast loading with Hugo Pipes asset processing
- 📝 **Rich Content Types** - Posts, notes, pages, and custom taxonomies
- 🔗 **Friend Links** - Dedicated page for blogroll/friend sites
- 📊 **SEO Friendly** - Open Graph, structured data, sitemap, RSS
- 🎯 **Modern Template System** - Hugo v0.146.0+ template architecture

## 📋 Requirements

- **Hugo Extended** `>= 0.146.0`
- Git (for installation)

## 🚀 Quick Start

### Preview the Demo Site

```bash
git clone https://github.com/darkr4y/hugo-theme-easyhack.git
cd hugo-theme-easyhack
hugo server --source exampleSite --themesDir ../.. --disableFastRender
```

Visit `http://localhost:1313/` to see the theme in action.

### Build Demo Site

```bash
hugo --source exampleSite --themesDir ../.. --destination ./public-demo
```

## 📦 Installation

### Method 1: Git Clone (Recommended)

```bash
cd your-hugo-site
git clone https://github.com/darkr4y/hugo-theme-easyhack.git themes/easyhack-theme
```

### Method 2: Git Submodule

```bash
cd your-hugo-site
git submodule add https://github.com/darkr4y/hugo-theme-easyhack.git themes/easyhack-theme
git submodule update --init --recursive
```

### Method 3: Hugo Modules

Add to your `hugo.toml`:

```toml
[module]
  [[module.imports]]
    path = "github.com/darkr4y/hugo-theme-easyhack"
```

Then run:

```bash
hugo mod get -u
```

### Method 4: Download ZIP

Download the [latest release](https://github.com/darkr4y/hugo-theme-easyhack/releases) and extract to `themes/easyhack-theme`.

## ⚙️ Configuration

### Quick Start Configuration

The theme includes a complete example configuration file with all available options:

```bash
# Copy the example config to your site root
cp themes/easyhack-theme/hugo.toml.example hugo.toml

# Or view it directly
cat themes/easyhack-theme/hugo.toml.example
```

### Basic Setup

1. **Create your site configuration** (`hugo.toml`):

```toml
baseURL = "https://example.com/"
languageCode = "en"
title = "My Blog"
theme = "easyhack-theme"

# Enable pagination
[pagination]
  pagerSize = 20

# Output formats (JSON required for search)
[outputs]
  home = ["HTML", "RSS", "JSON"]

[params]
  author = "Your Name"
  description = "A blog about technology and security"
  keyword = "blog,security,tech"
  
  # Header settings
  [params.header]
    title = "My Blog"
    slogan = "Security research & technical notes"
  
  # Sidebar settings
  [params.sidebar]
    profile_name = "Your Name"
    profile_link = "https://github.com/yourusername"
    profile_image = "/img/profile.png"
  
  # Search settings
  [params.search]
    provider = "local"  # or "algolia"
    hits_per_page = 8

# Menu configuration
[menus]
  [[menus.main]]
    identifier = "home"
    name = "Home"
    pageRef = "/"
    weight = 1
  [[menus.main]]
    identifier = "posts"
    name = "Posts"
    pageRef = "/post"
    weight = 2
  [[menus.main]]
    identifier = "about"
    name = "About"
    pageRef = "/about"
    weight = 3
```

2. **Alternative: Use the starter config template**:

```bash
# Copy theme's default config as a starting point
cp themes/easyhack-theme/config/_default/hugo.toml config/_default/
```

### Configuration Options

#### Core Parameters

| Parameter | Type | Description | Default |
|-----------|------|-------------|---------|
| `author` | string | Site author name | - |
| `description` | string | Site description for SEO | - |
| `keyword` | string | Site keywords (comma-separated) | - |
| `daily_quote_enabled` | boolean | Show daily quote on homepage | `true` |

#### Header Configuration

```toml
[params.header]
  title = "Site Title"           # Header title
  slogan = "Your tagline"        # Header slogan/subtitle
  logo = "/img/logo.png"         # Logo image (optional)
```

#### Sidebar Configuration

```toml
[params.sidebar]
  profile_name = "Your Name"                    # Profile name
  profile_link = "https://github.com/username"  # Profile link
  profile_image = "/img/profile.png"            # Avatar image
```

#### Footer Configuration

```toml
[params.footer]
  owner = "Your Name"                 # Copyright owner
  since = 2024                        # Start year
  tagline = "Your custom tagline"    # Footer tagline
```

### Advanced Configuration

#### Search Configuration

**Local Search (Default)**

Local search is enabled by default. The theme reads from `/index.json`.

**Algolia Search**

To enable Algolia:

```toml
[params.search]
  provider = "algolia"
  hits_per_page = 8

  [params.search.algolia]
    app_id = "YOUR_APP_ID"
    search_api_key = "YOUR_SEARCH_ONLY_API_KEY"  # Use search-only key, NOT admin key
    index_name = "YOUR_INDEX_NAME"
```

See [`docs/ALGOLIA.md`](docs/ALGOLIA.md) for detailed setup instructions.

#### Social Links

Edit `data/social.toml`:

```toml
[[links]]
  name = "GitHub"
  icon = "fab fa-github"
  url = "https://github.com/yourusername"

[[links]]
  name = "Twitter"
  icon = "fab fa-twitter"
  url = "https://twitter.com/yourusername"
```

#### Friend Links

Edit `data/friends.toml`:

```toml
[[friends]]
  name = "Friend's Blog"
  description = "An awesome blog"
  url = "https://example.com"
  avatar = "https://example.com/avatar.png"
```

## 📝 Content Management

### Creating Posts

```bash
hugo new post/my-first-post.md
```

Example front matter:

```yaml
---
title: "My First Post"
date: 2026-03-08T10:00:00+08:00
lastmod: 2026-03-08T12:00:00+08:00
draft: false
tags: ["hugo", "blog"]
categories: ["Tech"]
---

Your content here...
```

### Creating Notes

```bash
hugo new notes/quick-note.md
```

### Creating Pages

```bash
hugo new about.md
```

## 🌐 Internationalization

The theme includes built-in support for English and Chinese.

### Enable Multi-language

```toml
defaultContentLanguage = "en"
defaultContentLanguageInSubdir = false

[languages]
  [languages.en]
    languageName = "English"
    weight = 1
  
  [languages.zh]
    languageName = "中文"
    weight = 2
```

Translation files are located in `i18n/en.toml` and `i18n/zh.toml`.

## 🎨 Customization

### Custom CSS

Add custom styles in `assets/css/custom.css` and import in your config.

### Custom JavaScript

Add custom scripts in `assets/js/custom.js`.

### Override Templates

Copy any template from `themes/easyhack-theme/layouts/` to your site's `layouts/` directory to override.

## 📁 Theme Structure

```
easyhack-theme/
├── archetypes/          # Content templates
├── assets/              # Hugo Pipes assets (CSS, JS)
├── config/              # Config templates
├── data/                # Data files (social, friends)
├── docs/                # Documentation
├── exampleSite/         # Demo site
├── i18n/                # Translation files
├── layouts/             # Template files
│   ├── _partials/       # Reusable components
│   ├── post/            # Post templates
│   └── recent/          # Recent posts templates
├── static/              # Static assets
│   ├── css/             # Stylesheets
│   ├── img/             # Images
│   └── js/              # JavaScript
├── hugo.toml            # Theme module config
├── LICENSE              # MIT License
├── README.md            # This file
└── theme.toml           # Theme metadata
```

## 🛠️ Development

### Prerequisites

- Hugo Extended `>= 0.146.0`
- Git
- Basic knowledge of Go templates

### Local Development

```bash
# Clone the repository
git clone https://github.com/darkr4y/hugo-theme-easyhack.git
cd hugo-theme-easyhack

# Start development server
hugo server --source exampleSite --themesDir ../.. --disableFastRender

# Build for production
hugo --source exampleSite --themesDir ../.. --minify
```

### Running Tests

```bash
# Audit tracked files and git history for hardcoded credentials
bash scripts/audit_secrets.sh

# Verify scaffold structure
bash scripts/verify_scaffold.sh

# Verify Hugo template runtime (server render + key page probes)
bash scripts/verify_hugo_templates_runtime.sh

# Verify sidebar/home/recent functionality
bash scripts/verify_sidebar_home_recent.sh
```

## 📚 Documentation

- [Hugo v0.146.0+ Migration Guide](docs/hugo-v0146-migration.md)
- [Template Lookup Analysis](docs/template-lookup-analysis.md)
- [Algolia Integration](docs/ALGOLIA.md)
- [Security & Theme Audit](docs/AUDIT.md)
- [Agent Guidelines](AGENTS.md) - For AI-assisted development

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

Please read our [Contributing Guidelines](AGENTS.md#contributing-guidelines) for more details.

## 📄 License

This theme is released under the [MIT License](LICENSE).

## 🙏 Acknowledgments

- Built with [Hugo](https://gohugo.io/)
- Icons by [Font Awesome](https://fontawesome.com/)
- GitHub Markdown CSS

## 💬 Support

- 📖 [Documentation](docs/)
- 🐛 [Report Issues](https://github.com/darkr4y/hugo-theme-easyhack/issues)
- 💡 [Request Features](https://github.com/darkr4y/hugo-theme-easyhack/issues/new)

---

**Naming Convention**

- Theme Display Name: `EasyHack`
- Recommended Repository: `hugo-theme-easyhack`
- Theme Folder Name: `easyhack-theme`
