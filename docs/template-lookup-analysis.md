# Hugo 模板查找顺序分析

## 当前环境
- **Hugo 版本**：v0.157.0+ (采用 v0.146.0+ 的新模板系统)
- **主题版本**：easyhack-theme (已迁移到新模板系统)

## 关键概念对比

### 1. "Type" vs "Section" vs "Kind"

| 概念 | 说明 | 示例 |
|------|------|------|
| **Kind** | 页面的内在类型（Hugo 自动确定） | page、section、home、taxonomy、term |
| **Type** | 内容类型（可在 front matter 设置） | post、page、note 等 |
| **Section** | 内容所在目录路径的第一级 | content/post → section="post" |

### 2. post 类型为什么会引用 page 模板？

当 `hello-easyhack.md` 使用 `type: "post"` 且是单页（Kind = page）时，Hugo 的查找顺序为：

```
post/single.html（最优先）
└─ 如果不存在，回退到 _default/single.html
   └─ 如果都不存在...（这种情况不会触发 page 模板）
```

**关键发现**：Hugo 不会直接查找 `page.html`！ 

**那用户说的"引用 page 模板"是怎么回事？** 

可能的原因：
1. **混淆了 _default/page.html**：Hugo 0.146.0+ 系统中，`page.html` 是针对 Kind=page 的模板
2. **旧版输出**：在某些情况下被误认为是 page 模板
3. **调试信息可能显示的是广义的"page 类型"**

## Hugo 官方的模板查找顺序

### 旧系统（v0.146.0 之前，仍被向后兼容）

**单页（Kind = page）的查找顺序：**（从最具体到最通用）

```
1. layouts/<TYPE>/<LAYOUT>.html
2. layouts/<TYPE>/single.html
3. layouts/_default/<LAYOUT>.html
4. layouts/_default/single.html
```

其中：
- `<TYPE>` = front matter 中的 type，或内容所在的根 section
- `<LAYOUT>` = front matter 中设置的 layout，默认为空

### 对于 hello-easyhack.md

文件属性：
- 位置：`content/post/hello-easyhack.md`
- Front matter：`type: "post"`
- Kind：page（单页）
- Layout：未指定（默认为空）

**查找顺序**：
1. ~~layouts/post/single.html~~ ✅ 存在（优先使用）
2. layouts/_default/single.html（备选）

## 实际情况分析

```
当前目录结构：
layouts/
├── _default/
│   ├── page.html      ← 仅限于 Kind=page 的通用类型，非针对 post
│   ├── single.html    ← post/single.html 的备选方案
│   └── ...
├── post/
│   └── single.html    ← post 的实际模板
└── ...
```

**结论**：
- `post/single.html` 和 `_default/single.html` **内容完全相同**
- `_default/page.html` 用途不同，与 post 类型无直接关系
- post 类型**不会触发** `page.html`

## 为什么 post/single.html 重复可以删除？

✅ **原因**：
1. 两个文件完全相同，无差异
2. 即使删除 `post/single.html`，Hugo 会自动回退到 `_default/single.html`
3. 符合 DRY（Don't Repeat Yourself）原则

## 推荐方案

### 方案 A：删除冗余（推荐）✅
```diff
layouts/
├── _default/
│   ├── page.html
│   ├── single.html     ← 所有类型的单页统一使用
│   └── ...
├── post/
│   └── single.html     ← DELETE（与 _default/single.html 相同）
└── ...
```

**优势**：
- 代码简洁
- 易于维护
- post 类型特殊化时只需在 post/ 目录添加模板

### 方案 B：保留但标记意图（可选）❌
保留 `post/single.html` 作为"显式声明"post 的模板，但这样做：
- 增加维护成本
- 如果要修改，需要同时修改两处
- 不符合最佳实践

## 官方建议

根据 [Hugo 官方文档](https://gohugo.io/templates/lookup-order/)：

> Templates can live in either the project's or the themes' `layouts` directories, and the most specific templates will be chosen.

如无特殊需求，应使用通用模板（_default/single.html）而非重复模板。

## 总结

**用户提问的答案**：
- ❌ post 类型**不会使用** `_default/page.html`
- ✅ post 类型使用 `post/single.html`（如存在）或 `_default/single.html`
- ✅ 两个 single.html 完全相同，应删除冗余的 `post/single.html`
