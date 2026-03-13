# EasyHack

[![Hugo 版本](https://img.shields.io/badge/Hugo-%3E=0.146.0-blue.svg)](https://gohugo.io/)
[![许可证: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**EasyHack** 是一个简洁、专注于安全领域的 Hugo 博客主题，为技术博客、安全研究人员和开发者设计。

[演示站点](https://www.blackh4t.org/) | [报告问题](https://github.com/darkr4y/hugo-theme-easyhack/issues) | [English](README.md)

## ✨ 特性

- 🎨 **简洁设计** - 专注内容的无干扰阅读体验
- 🌓 **明暗主题** - 自动/手动主题切换，并持久化偏好设置
- 🔍 **强大搜索** - 内置本地搜索 + 可选 Algolia 集成
- 🌐 **国际化** - 多语言支持（内置英文和中文）
- 📱 **完全响应式** - 移动优先设计，适配所有设备
- ⚡ **性能优化** - 使用 Hugo Pipes 快速加载资源
- 📝 **丰富内容类型** - 文章、笔记、页面和自定义分类
- 🔗 **友链页面** - 专门的友情链接页面
- 📊 **SEO 友好** - Open Graph、结构化数据、站点地图、RSS
- 🎯 **现代模板系统** - Hugo v0.146.0+ 模板架构

## 📋 系统要求

- **Hugo Extended** `>= 0.146.0`
- Git（用于安装）

## 🚀 快速开始

### 预览演示站点

```bash
git clone https://github.com/darkr4y/hugo-theme-easyhack.git
cd hugo-theme-easyhack
hugo server --source exampleSite --themesDir ../.. --disableFastRender
```

访问 `http://localhost:1313/` 查看主题效果。

### 构建演示站点

```bash
hugo --source exampleSite --themesDir ../.. --destination ./public-demo
```

## 📦 安装方式

### 方式 1：Git 克隆（推荐）

```bash
cd your-hugo-site
git clone https://github.com/darkr4y/hugo-theme-easyhack.git themes/easyhack-theme
```

### 方式 2：Git 子模块

```bash
cd your-hugo-site
git submodule add https://github.com/darkr4y/hugo-theme-easyhack.git themes/easyhack-theme
git submodule update --init --recursive
```

### 方式 3：Hugo 模块

在 `hugo.toml` 中添加：

```toml
[module]
  [[module.imports]]
    path = "github.com/darkr4y/hugo-theme-easyhack"
```

然后运行：

```bash
hugo mod get -u
```

### 方式 4：下载 ZIP

下载[最新版本](https://github.com/darkr4y/hugo-theme-easyhack/releases)并解压到 `themes/easyhack-theme`。

## ⚙️ 配置

### 快速开始配置

主题包含一个完整的示例配置文件，包含所有可用选项：

```bash
# 复制示例配置到站点根目录
cp themes/easyhack-theme/hugo.toml.example hugo.toml

# 或直接查看
cat themes/easyhack-theme/hugo.toml.example
```

### 基础配置

1. **创建站点配置** (`hugo.toml`)：

```toml
baseURL = "https://example.com/"
languageCode = "zh-cn"
title = "我的博客"
theme = "easyhack-theme"

# 启用分页
[pagination]
  pagerSize = 20

# 输出格式（搜索需要 JSON）
[outputs]
  home = ["HTML", "RSS", "JSON"]

[params]
  author = "你的名字"
  description = "一个关于技术和安全的博客"
  keyword = "博客,安全,技术"
  
  # 头部设置
  [params.header]
    title = "我的博客"
    slogan = "安全研究与技术笔记"
  
  # 侧边栏设置
  [params.sidebar]
    profile_name = "你的名字"
    profile_link = "https://github.com/yourusername"
    profile_image = "/img/profile.png"
  
  # 搜索设置
  [params.search]
    provider = "local"  # 或 "algolia"
    hits_per_page = 8

# 菜单配置
[menus]
  [[menus.main]]
    identifier = "home"
    name = "首页"
    pageRef = "/"
    weight = 1
  [[menus.main]]
    identifier = "posts"
    name = "文章"
    pageRef = "/post"
    weight = 2
  [[menus.main]]
    identifier = "about"
    name = "关于"
    pageRef = "/about"
    weight = 3
```

2. **备选方案：使用启动配置模板**：

```bash
# 复制主题的默认配置作为起点
cp themes/easyhack-theme/config/_default/hugo.toml config/_default/
```

### 配置选项

#### 核心参数

| 参数 | 类型 | 说明 | 默认值 |
|------|------|------|---------|
| `author` | string | 站点作者名称 | - |
| `description` | string | SEO 站点描述 | - |
| `keyword` | string | 站点关键词（逗号分隔） | - |
| `daily_quote_enabled` | boolean | 首页显示每日一言 | `true` |

#### 头部配置

```toml
[params.header]
  title = "站点标题"              # 头部标题
  slogan = "你的标语"            # 头部副标题
  logo = "/img/logo.png"         # Logo 图片（可选）
```

#### 侧边栏配置

```toml
[params.sidebar]
  profile_name = "你的名字"                    # 个人资料名称
  profile_link = "https://github.com/username"  # 个人资料链接
  profile_image = "/img/profile.png"            # 头像图片
```

#### 页脚配置

```toml
[params.footer]
  owner = "你的名字"                # 版权所有者
  since = 2024                      # 起始年份
  tagline = "你的自定义标语"       # 页脚标语
```

### 高级配置

#### 搜索配置

**本地搜索（默认）**

本地搜索已启用，主题从 `/index.json` 读取数据。

**Algolia 搜索**

要启用 Algolia 搜索：

```toml
[params.search]
  provider = "algolia"
  hits_per_page = 8

  [params.search.algolia]
    app_id = "YOUR_APP_ID"
    search_api_key = "YOUR_SEARCH_ONLY_API_KEY"  # 使用仅搜索密钥，不是管理密钥
    index_name = "YOUR_INDEX_NAME"
```

详见 [`docs/ALGOLIA.md`](docs/ALGOLIA.md)。

#### 友情链接

编辑 `data/social.toml`：

```toml
[[links]]
  name = "GitHub"
  icon = "fab fa-github"
  url = "https://github.com/yourusername"

[[links]]
  name = "微博"
  icon = "fab fa-weibo"
  url = "https://weibo.com/yourusername"
```

#### 友情链接

编辑 `data/friends.toml`：

```toml
[[friends]]
  name = "朋友的博客"
  description = "一个很棒的博客"
  url = "https://example.com"
  avatar = "https://example.com/avatar.png"
```

## 📝 内容管理

### 创建文章

```bash
hugo new post/my-first-post.md
```

示例 Front Matter：

```yaml
---
title: "我的第一篇文章"
date: 2026-03-08T10:00:00+08:00
lastmod: 2026-03-08T12:00:00+08:00
draft: false
tags: ["hugo", "博客"]
categories: ["技术"]
---

你的内容...
```

### 创建笔记

```bash
hugo new notes/quick-note.md
```

### 创建页面

```bash
hugo new about.md
```

## 🌐 国际化

主题内置英文和中文支持。

### 启用多语言

```toml
defaultContentLanguage = "zh"
defaultContentLanguageInSubdir = false

[languages]
  [languages.zh]
    languageName = "中文"
    weight = 1
  
  [languages.en]
    languageName = "English"
    weight = 2
```

翻译文件位于 `i18n/en.toml` 和 `i18n/zh.toml`。

## 🎨 自定义

### 自定义 CSS

在 `assets/css/custom.css` 添加自定义样式。

### 自定义 JavaScript

在 `assets/js/custom.js` 添加自定义脚本。

### 覆盖模板

复制 `themes/easyhack-theme/layouts/` 中的任何模板到站点的 `layouts/` 目录即可覆盖。

## 📁 主题结构

```
easyhack-theme/
├── archetypes/          # 内容模板
├── assets/              # Hugo Pipes 资源 (CSS, JS)
├── config/              # 配置模板
├── data/                # 数据文件 (social, friends)
├── docs/                # 文档
├── exampleSite/         # 演示站点
├── i18n/                # 翻译文件
├── layouts/             # 模板文件
│   ├── _partials/       # 可复用组件
│   ├── post/            # 文章模板
│   └── recent/          # 最近文章模板
├── static/              # 静态资源
│   ├── css/             # 样式表
│   ├── img/             # 图片
│   └── js/              # JavaScript
├── hugo.toml            # 主题模块配置
├── LICENSE              # MIT 许可证
├── README.md            # 英文说明文档
├── README.zh.md         # 本文件
└── theme.toml           # 主题元数据
```

## 🛠️ 开发

### 前置要求

- Hugo Extended `>= 0.146.0`
- Git
- Go templates 基础知识

### 本地开发

```bash
# 克隆仓库
git clone https://github.com/darkr4y/hugo-theme-easyhack.git
cd hugo-theme-easyhack

# 启动开发服务器
hugo server --source exampleSite --themesDir ../.. --disableFastRender

# 生产构建
hugo --source exampleSite --themesDir ../.. --minify
```

### 运行测试

```bash
# 审计当前文件与 git 历史中的硬编码凭据
bash scripts/audit_secrets.sh

# 验证脚手架结构
bash scripts/verify_scaffold.sh

# 验证 Hugo 模板运行时（启动 server 并探测关键页面）
bash scripts/verify_hugo_templates_runtime.sh

# 验证侧边栏/首页/最近更新功能
bash scripts/verify_sidebar_home_recent.sh
```

## 📚 文档

- [Hugo v0.146.0+ 迁移指南](docs/hugo-v0146-migration.md)
- [模板查找分析](docs/template-lookup-analysis.md)
- [Algolia 集成](docs/ALGOLIA.md)
- [安全与主题审计](docs/AUDIT.md)
- [Agent 指南](AGENTS.md) - 用于 AI 辅助开发

## 🤝 贡献

欢迎贡献！请随时提交 Pull Request。

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m '添加某个很棒的特性'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 打开 Pull Request

详见[贡献指南](AGENTS.md#contributing-guidelines)。

## 📄 许可证

本主题基于 [MIT 许可证](LICENSE) 发布。

## 🙏 致谢

- 基于 [Hugo](https://gohugo.io/) 构建
- 图标来自 [Font Awesome](https://fontawesome.com/)
- GitHub Markdown CSS

## 💬 支持

- 📖 [文档](docs/)
- 🐛 [报告问题](https://github.com/darkr4y/hugo-theme-easyhack/issues)
- 💡 [功能建议](https://github.com/darkr4y/hugo-theme-easyhack/issues/new)

---

**命名说明**

- 主题显示名称: `EasyHack`
- 推荐仓库名: `hugo-theme-easyhack`
- 主题文件夹名: `easyhack-theme`
