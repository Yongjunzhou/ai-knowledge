# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

个人 Markdown 知识库 + 项目文档仓库。目录结构如下：

```
/
├── CLAUDE.md
├── mind.html              # Markmap 思维导图导航页（需手动同步更新）
├── .claude/               # Claude Code 项目配置
└── docs/
    ├── 技术方案/          # 技术方案与设计准则
    ├── AI教程/            # 教程指南
    ├── AI模板/            # Mermaid 流程图/甘特图/报告等文档模板
    ├── 零碎笔记/          # 练习笔记与零散记录
    └── 外部资料/          # 外部引用资料
```

## 文件命名规范

- 技术方案/教程/设计文档使用 `YYYYMMDD-主题.md` 格式（如 `20260509-git小白尝鲜指南.md`）
- 模板文件使用 `XX模板.md` 格式（如 `安装指南模板.md`）
- 零碎笔记使用 `YYYYMMDD-主题.md` 格式

## 文档规范

- **语言**：所有内容用中文撰写
- **格式**：Markdown 文件使用 `#` 一级标题作为文档标题，标题格式为 `# 文档主题`
- **图表**：流程图/甘特图使用 Mermaid 语法，思维导图使用 Markmap 生成 `mind.html`
- **文件链接**：Markdown 中使用相对路径链接引用其他 `.md` 文件（如 `[安装指南](../AI模板/安装指南模板.md)`，从任意子目录出发均可）
- **Mermaid 链接**：使用 `click` 语法或 `href` 实现流程图节点跳转到其他 markdown 文件
- **新文档表头**：设计类文档建议包含 `> 日期：YYYY-MM-DD | 状态：初稿/修订 | 版本：VX.X` 元数据行

## 最新文档索引

| 文件 | 内容 |
|------|------|
| `docs/技术方案/20260506-vscode及claude插件安装配置方案.md` | VS Code + Claude Code 完整配置方案（cc-switch） |
| `docs/技术方案/MIS平台设计准则-从Bug修复中提炼.md` | 从 MIS 平台 Bug 修复中提炼的设计准则 |
| `docs/AI教程/20260509-git小白尝鲜指南.md` | Git 入门指南（含配置、认证、撤销等实操内容） |

## 关键上下文

- cc-switch 管理 Claude Code 连接，配置见用户级 `cc-switch` 配置目录
- `.claude/` 目录包含项目级 Settings（`.claude/settings.local.json`）
- 远程配置（`~/.claude/settings.json`）比本地配置（`.claude/settings.local.json`）优先级更高
- 常用操作：预览 Markdown 用 `Ctrl+Shift+V`，查看思维导图浏览器打开 `mind.html`
- Mermaid 模板参考：[多图模板](docs/AI模板/多图模板.md)、[流程图模板](docs/AI模板/流程图模板.md)、[报告模板](docs/AI模板/报告模板.md)
- 更新 `mind.html` 时需同步 Markmap 的 JSON 数据节点（HTML 内嵌 `"content"` 和 `"children"` 结构）
- Git 历史：`initial` → 第二次提交 → CLAUDE.md + MIS准则 + git指南 → ...（当前 main 分支）
