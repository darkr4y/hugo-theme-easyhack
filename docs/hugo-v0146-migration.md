# Hugo v0.146.0+ 新模板系统迁移

## 迁移日期
2026-03-08

## 概述
按照 Hugo v0.146.0+ 新规范完全重构 layouts 目录，采用更清晰、更现代的模板系统。

## 迁移前后对比

### 旧系统（v0.145 及更早）
```
layouts/
├── _default/              # 默认模板目录（冗余）
│   ├── baseof.html
│   ├── page.html
│   ├── single.html       # ❌ 重复
│   ├── list.html
│   ├── section.html
│   ├── taxonomy.html
│   ├── term.html
│   ├── 404.html
│   ├── links.html
│   ├── search.html
│   └── index.json
├── index.html            # ❌ 首页使用 index.html
├── partials/             # ❌ 命名不符合规范
│   ├── header.html
│   ├── footer.html
│   └── ...
├── post/
│   └── single.html       # ❌ 与 _default/single.html 重复
└── recent/
    └── list.html
```

### 新系统（v0.146.0+）
```
layouts/
├── home.html             # ✅ 首页用 home.html
├── page.html             # ✅ 单页模板（对应 kind=page）
├── list.html             # ✅ 列表模板
├── section.html          # ✅ 栏目页
├── taxonomy.html         # ✅ 分类法页面
├── term.html             # ✅ 分类项页面
├── 404.html              # ✅ 404 页面
├── links.html            # ✅ 友链页面
├── search.html           # ✅ 搜索页面
├── index.json            # ✅ JSON 输出
├── baseof.html           # ✅ 基础模板
├── robots.txt
├── _partials/            # ✅ 新命名规则：_partials
│   ├── header.html
│   ├── footer.html
│   ├── sidebar.html
│   ├── head.html
│   └── pagination.html
├── _shortcodes/          # ✅ （可选）shortcodes 也用 _ 前缀
├── _markup/              # ✅ （可选）标记渲染
├── post/                 # ✅ 内容类型特定模板
│   └── page.html         # ✅ 单页模板（改为 page.html）
└── recent/
    └── list.html         # ✅ 列表模板
```

## 核心变化

### 1. 移除 `_default/` 目录 ✅
- **原因**：新系统中根层级即为默认模板位置
- **操作**：所有默认模板从 `_default/` 移到根层级
- **文件**：
  - `_default/baseof.html` → `baseof.html`
  - `_default/page.html` → `page.html`
  - `_default/list.html` → `list.html`
  - `_default/section.html` → `section.html`
  - `_default/taxonomy.html` → `taxonomy.html`
  - `_default/term.html` → `term.html`
  - `_default/404.html` → `404.html`
  - 等等

### 2. 重命名 `partials` → `_partials` ✅
- **原因**：新系统规定系统目录使用 `_` 前缀
- **操作**：`partials/` 重命名为 `_partials/`
- **自动寻址**：Hugo 的 `partial` 函数会自动识别 `_partials/` 目录
- **无需修改引用**：模板中的 `{{ partial "head.html" . }}` 保持不变

### 3. 首页改用 `home.html` ✅
- **原因**：新系统中 `index.html` 已弃用，统一用 Kind 来指代
- **操作**：`index.html` → `home.html`
- **效果**：与 page、section、taxonomy、term 等 Kind 对齐

### 4. 单页模板统一为 `page.html` ✅
- **原因**：Kind = page（而非 single）更清晰直观
- **操作**：
  - `_default/single.html` → `page.html`
  - `post/single.html` → `post/page.html`
- **优点**：与 Hugo 的 page kinds（page、section、taxonomy、term、home）对齐

### 5. 删除冗余的 `post/single.html` ✅
- **原因**：与 `_default/single.html`（现已改名 `page.html`）完全相同
- **操作**：删除后自动使用根层级的 `page.html`
- **结果**：减少维护负担

## 新系统的模板查找顺序

### 单页（Kind = page）
对于 `content/post/hello-easyhack.md`（type = post）：

**优先级顺序**：
1. `post/page.html` ✅ 存在（使用）
2. `post/page.html` 的 layout 变体（如果 front matter 设置）
3. `page.html` ✅ 备选

### 首页（Kind = home）
**查找顺序**：
1. `home.html` ✅ 存在（使用）

### 栏目页（Kind = section）
**查找顺序**：
1. `section.html` ✅ 存在（使用）
2. `list.html` ✅ 备选

## 命名规则总结

Hugo v0.146.0+ 新系统的文件命名规则：

```
<kind>.<layout>.<language>.<format>.<suffix>
```

其中：
- **kind**：page、home、section、taxonomy、term（Page Kinds）
- **layout**：front matter 中指定的 layout（可选）
- **language**：语言代码，如 en、zh（可选）
- **format**：html、rss、json 等（可选）
- **suffix**：html、xml、json 等

### 示例
- `page.html` → Kind = page, format = html
- `home.html` → Kind = home, format = html
- `section.html` → Kind = section, format = html
- `page.en.html` → Kind = page, language = en, format = html
- `page.rss.xml` → Kind = page, format = rss

## 特殊目录

| 目录 | 用途 | 新系统命名 |
|------|------|----------|
| 默认模板 | 通用模板 | 根层级（无特殊目录） |
| 部分模板 | 可复用组件 | `_partials/` |
| 短代码 | Shortcodes | `_shortcodes/` |
| 标记渲染 | Markdown 渲染钩子 | `_markup/` |
| 内容类型 | 特定类型的模板 | `<type>/` 或 `<section>/` |

## 向后兼容性

✅ **Hugo v0.157.0 完全支持新系统**

- 旧的 `_default/` 目录结构在 v0.157 中仍被支持（向后兼容）
- 但新系统更清晰、更强大、更易维护
- 官方推荐迁移到新系统

## 验证结果

✅ **构建测试通过**
```bash
hugo --themesDir ../..
# Total in 118 ms
# Pages: ZH=41, EN=40
# ✅ 无错误、无警告
```

✅ **功能验证**
- 首页（home.html）正常显示
- 文章页面（post/page.html）正常显示
- 分类/标签列表（section/taxonomy/term）正常显示
- 404 页面正常显示
- 所有 partial 正常加载（_partials）

## 迁移清单

- ✅ `partials/` → `_partials/`
- ✅ `_default/*` → 根层级
- ✅ `index.html` → `home.html`
- ✅ `_default/single.html` → `page.html`
- ✅ `post/single.html` → `post/page.html`
- ✅ 验证构建成功
- ✅ 验证所有功能正常

## 后续建议

1. **可选**：添加其他 Kind 特定的模板
   - `section.<content-type>.html` 用于特定栏目
   - `taxonomy.<taxonomy-type>.html` 用于特定分类

2. **可选**：使用多种输出格式
   - `page.rss.xml` for RSS output
   - `page.json` for JSON output

3. **可选**：添加 `_markup/` 目录自定义 Markdown 渲染
   - `_markup/render-link.html`
   - `_markup/render-codeblock.html`

## 参考文档

- [Hugo v0.146.0 新模板系统](https://gohugo.io/templates/new-templatesystem-overview/)
- [模板查找顺序](https://gohugo.io/templates/lookup-order/)
- [Page Kinds](https://gohugo.io/methods/page/kind/)
