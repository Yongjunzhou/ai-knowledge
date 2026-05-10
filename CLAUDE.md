# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

个人 Markdown 知识库 + 项目文档仓库。主要包含两类内容：
- **技术方案文档**：VS Code + Claude Code 的安装配置方案（`20260506-vscode及claude插件安装配置方案.md`），已从 CCR 迁移至 cc-switch（2026-05-08）
- **项目文档/笔记**：使用 Mermaid 图表（流程图、甘特图）和 Markmap 思维导图（`mind.html`）的文档模板

## 目录结构

```
/
├── CLAUDE.md                    # 本文件
├── .claude/
│   ├── settings.json             # Claude Code 项目级权限配置
│   └── settings.local.json       # 本地覆写配置
├── 20260509-git小白尝鲜指南.md      # Git 入门指南（含撤销、认证等实操内容）
├── 20260506-vscode及claude插件安装配置方案.md  # 主文档：VS Code + Claude Code 完整配置方案（含 CCR 历史配置）
├── mind.html                     # Markmap 思维导图导航页
├── a.md / ab.md                  # 项目文档导航模板（含 Mermaid 流程图）
├── 20260421-练习2.md             # 练习笔记（Mermaid 甘特图）
├── Markdown报告2.md              # 报告模板（Mermaid 甘特图 + 流程图）
├── config.md                     # 配置说明模板
└── install.md                    # 安装指南模板
```

## 文档规范

- **语言**：所有内容用中文撰写
- **格式**：Markdown 文件使用 `#` 一级标题作为文档标题
- **图表**：流程图/甘特图使用 Mermaid 语法，思维导图使用 Markmap 生成 `mind.html`
- **文件链接**：Markdown 中使用相对路径链接引用其他 `.md` 文件（如 `[安装指南](install.md)`）
- **Mermaid 链接**：使用 `click` 语法或 `href` 实现流程图节点跳转到其他 markdown 文件

## Git 操作

- 尚未有提交记录，首次提交可使用：`git add . && git commit -m "initial: 项目文档"`

## 常用操作

- 预览 Markdown：VS Code 内置 Markdown 预览（`Ctrl+Shift+V`）
- 查看思维导图：浏览器打开 `mind.html`
- 修改 Claude Code 配置：编辑 `.claude/settings.json` 或 `.claude/settings.local.json`

## 关键上下文

- 本项目的 Claude Code 通过 cc-switch 连接 DeepSeek API（Anthropic 兼容端点），配置见 `.claude/settings.json`
- API 端点：`ANTHROPIC_BASE_URL = https://api.deepseek.com/anthropic`（无需本地代理）
- 配置层级：`.claude/settings.json`（最高优先级） > VS Code 设置 > 系统环境变量
