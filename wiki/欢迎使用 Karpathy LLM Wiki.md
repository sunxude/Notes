---
title: Wiki 创始笔记
type: welcome
created: 2026-10-20
llm_config_status: ok
llm_config_provider: deepseek
llm_config_model: deepseek-v4-pro
---

# 欢迎使用你的 LLM-Wiki

本笔记由 Karpathy LLM Wiki 插件在首次运行时自动生成。你无需编辑它——阅读一次，然后开始摄取。

## 如何验证安装

如果你能用你的 wiki 语言阅读本文，安装就已成功。

LLM 配置本身从**设置 → Karpathy LLM Wiki → LLM 提供者 → 测试连接**进行验证（寻找 ✅）。

## 如何使用此插件

使用 `Ctrl/Cmd + P` 打开命令面板，搜索“Karpathy LLM Wiki”。第一天你只需要使用下面的第一个命令。

| 命令                                              | 作用                                                       |
| ----------------------------------------------- | -------------------------------------------------------- |
| `Karpathy LLM Wiki: Ingest multiple files`      | 选择 N 个源笔记；插件从每个笔记中提取实体/概念/来源，并撰写 wiki 页面。**第一天——从这里开始。** |
| `Karpathy LLM Wiki: Ingest single source`       | 与上面相同，但针对一个文件。                                           |
| `Karpathy LLM Wiki: Ingest from folder`         | 摄取所选文件夹中的每个文件（例如 `inbox/2024/`）。                         |
| `Karpathy LLM Wiki: Query Wiki`                 | 打开右侧聊天面板，针对已摄取的内容提问。                                     |
| `Karpathy LLM Wiki: Lint wiki`                  | 运行 Lint 管道（死链、孤立页面、重复内容）。当 wiki 有约 30 页以上时使用。            |
| `Karpathy LLM Wiki: View operation history`     | 打开一个面板，列出每次 Ingest 调用创建/更新的内容。                           |
| `Karpathy LLM Wiki: Recreate Wiki Welcome Note` | 以当前 wiki 语言重新创建本笔记。                                      |

右侧查询面板也可以通过聊天气泡功能区图标打开。

## Wiki 结构意味着什么

摄取源笔记后，插件会在你的 `wiki/` 文件夹中写入一小组页面。了解三种核心类型——以及其上的可选 Schema 层——是你开始手动管理 wiki 的那一天最有用的背景知识。

### 三种核心页面类型

- **`entities/`**——命名事物：人物、组织、项目、产品、事件、地点。一个源笔记通常会产生多个实体页面。每个实体页面包含别名、摘要、它出现的源笔记（`mentions_in_source`），以及指向相关实体和概念的链接。
- **`concepts/`**——主题、方法、定义、研究领域、反复出现的主题。“PPR”、“心脏病学”、“模式驱动设计”都是概念。概念页面链接到其他概念页面；实体页面链接到概念页面。
- **`sources/`**——每个已摄取的源笔记对应一个页面，包含原始内容以及一个 `source_file` frontmatter 字段。源页面是出处锚点——每个实体/概念页面都会列出提及它的源页面，因此读者可以从一个主题向下追溯到原始笔记。

### Schema 层（可选）

你可以从**设置 → Karpathy LLM Wiki → Schema** 启用 Schema。启用后，插件会维护一个 `wiki/schema/` 文件夹，其中编码了你 wiki 的词汇表——受控的标签类别列表、章节模板和实体/概念类型。

Schema 位于一个 Obsidian 格式的页面中：[[wiki/schema/config]]。打开它即可查看当前词汇表；每当词汇表变化时，插件会重写此页面。

- 摄取提示与此词汇表绑定，因此 LLM 从固定列表中选取标签和章节标题，而不是发明自由格式的文本。
- 当 LLM 注意到漂移（例如词汇表中没有的新概念）时，建议会出现在 Lint 报告模态框中——你可以在其落地之前接受/拒绝。
- 当词汇表变化时，每个现有页面都会被重写以匹配（自动备份到 `.llm-wiki-backups/schema/`，轮转 MAX_BACKUPS=3）。

没有 Schema，插件仍然可以工作——三种核心类型始终会被创建。Schema 增加了结构，使查询在成熟的 wiki 上更可靠。

### Wikilink 图

两个页面之间的每个 `[[wiki-link]]` 都是 LLM 在摄取时建立的关系。插件使用这个图（而非嵌入）进行查询检索——请参阅 v1.23.0 发布说明了解图引擎架构。实际要点：一个精心整理的 wikilink 图就是 wiki 的“搜索索引”。你可以在任何页面中手动添加或编辑 `[[X]]` 链接，下一次查询就会拾取它们。

### 文件夹布局

所有 wiki 文件都位于 `wiki/` 下（可在设置 → Wiki 文件夹中配置）：

```
wiki/
├── entities/    # 命名事物（人物、组织、项目）
├── concepts/    # 主题、方法、定义
├── sources/     # 每个已摄取的笔记对应一页（出处）
├── schema/      # 可选词汇表 + 章节模板
├── index.md     # 自动生成的图索引
└── log.md       # 自动生成的活动日志
```

## 快速开始

1. **选择一些源笔记进行摄取。** 从命令面板运行 `Karpathy LLM Wiki: Ingest multiple files`。勾选你想要的笔记，然后点击**添加到队列**。模态框保持打开，以便你观察进度。
2. **等待摄取完成。** 每个笔记需要 10-60 秒（LLM 提取）。你可以继续工作——完成情况会以通知形式出现。`查看操作历史` 会列出每个批次的结果。
3. **尝试查询。** 打开右侧的 Query Wiki 面板（聊天气泡功能区图标），询问关于你内容的问题。
4. **如有需要，调整设置。** 设置 → Karpathy LLM Wiki：语言、wiki 文件夹、schema、标签词汇表、自动监视。对于新 vault，默认值是合理的。

> 完整指南见 README：github.com/GD4AI/obsidian-llm-wiki