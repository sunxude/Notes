# Obsidian Markdown 导出 PDF 分页与 CSS 可视化

> **版本**：v1.0 | **更新日期**：2026-06-24 | **编写**：Claudian

---

## 一、核心结论

Markdown 本身没有原生分页语法，但可以通过插入 HTML 标签实现分页，配合 CSS 片段在编辑器内可视化显示分页标记。

---

## 二、两种分页 HTML 写法

| 写法                                               | 含义          | 适用场景     |
| ------------------------------------------------ | ----------- | -------- |
| `<div style="page-break-after: always;"></div>`  | 此元素**之后**分页 | 目录前、章节结尾 |
| `<div style="page-break-before: always;"></div>` | 此元素**之前**分页 | 新章节开头    |

### 使用示例

```markdown
一些前言内容...

<div style="page-break-after: always;"></div>

# 目录

- 第一章 xxx
- 第二章 xxx
```

> [!warning] 注意
> 这些 HTML 标签在 Obsidian 内部预览**不会显示分页效果**，只有在**导出 PDF（Ctrl+P 打印）**或 **Pandoc 转 Word** 时才生效。

---

## 三、CSS 可视化分页标记

由于 HTML 分页标签在编辑器内不可见，可通过 CSS 片段让它们显示为带颜色的虚线标记。

### 配置步骤

1. 打开 Obsidian 设置 → **外观** → **CSS 代码片段** → 打开文件夹
2. 新建文件 `page-break.css`
3. 粘贴下方 CSS 内容
4. 回到设置页面启用该片段

### CSS 代码

```css
/* 可视化分页符 — page-break-after（在目录前分页） */
div[style*="page-break-after"] {
  border-top: 2px dashed red !important;
  margin: 1em 0 !important;
  padding: 0.3em 0 !important;
}

div[style*="page-break-after"]::after {
  content: "📄 分页" !important;
  color: red !important;
  font-size: 0.8em !important;
  font-weight: bold !important;
}

/* 可视化分页符 — page-break-before（新章节前分页） */
div[style*="page-break-before"] {
  border-top: 2px dashed blue !important;
  margin: 1em 0 !important;
  padding: 0.3em 0 !important;
}

div[style*="page-break-before"]::after {
  content: "📄 新页起" !important;
  color: blue !important;
  font-size: 0.8em !important;
  font-weight: bold !important;
}
```

### 显示效果

| 写法 | 编辑器中显示 | 颜色 |
|------|-------------|------|
| `page-break-after` | 📄 分页 | 红色虚线 |
| `page-break-before` | 📄 新页起 | 蓝色虚线 |

### 导出 PDF 前记得关闭 CSS 片段

| | 靠什么实现 | 关 CSS 后 |
|---|---|---|
| **实际分页效果** | HTML 标签 `page-break-after/before` | ✅ 不受影响，照样分页 |
| **编辑器里的红蓝虚线** | CSS 片段 | ✅ 消失，导出干净 |

**推荐工作流：**
- **平时写文档**：开着 CSS → 能看到分页标记位置
- **导出 PDF 前**：关掉 CSS → 导出的 PDF 没有虚线和"📄 分页"文字，只有干净的分页效果

操作：设置 → 外观 → CSS 代码片段 → 关闭 `page-break`

---

## 四、踩坑记录

### ❌ 不要使用 `<div><br></div>` 作为分页标记

原因：Obsidian 渲染 Markdown 时，**空行之间会自动生成 `<div><br></div>`**。如果用这个写法作为分页标记并写 CSS 匹配它，会导致页面上**所有空行都变成橙色虚线**。

正确做法：始终使用带 `style="page-break-xxx"` 的写法，选择器唯一，不会误匹配。

---

## 五、效果演示

以下两处分页标记在编辑器中可见（需先开启 CSS 片段）：

这是演示页面的上半部分内容。

<div style="page-break-after: always;"></div>

这是演示页面的下半部分内容，上方红色虚线即为 `page-break-after` 的可视化效果。

<div style="page-break-before: always;"></div>

这是第二个分页标记之后的内容，上方蓝色虚线即为 `page-break-before` 的可视化效果。

---

## 六、补充知识：CSS 是什么

CSS（Cascading Style Sheets，层叠样式表）用于控制页面的**视觉样式**——颜色、大小、边框、间距等。

在 Obsidian 中的用途：通过 CSS 片段自定义编辑器和预览模式下的显示效果，不需要系统学习，用到什么查什么即可。
