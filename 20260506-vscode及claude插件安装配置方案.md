# VS Code + Claude Code 扩展 + Claude Code Router 安装配置方案

> 日期：2026-05-07 | 目标架构：VS Code → Claude Code扩展 → Claude Code Router → DeepSeek/其他模型
> 
> **更新（2026-05-07）：开机启动方案改为"注册表 Run 键"——无需管理员权限，更可靠。**

`★ Insight ─────────────────────────────────────`
Windows 有三种开机启动方式：启动文件夹（用户可视）、任务计划程序（最强控制）、注册表 Run 键（最轻量）。
经过实战对比，**注册表 Run 键 + 直接执行 node.exe cli.js restart** 是最适合本场景的方案：
1. 不需要管理员权限（当前用户 HKCU 可写入）
2. 登录后几秒即执行，比任务计划程序的 1 分钟延迟更快就绪
3. 直接绕过 ccr.cmd，避免 CMD 窗口一闪而过的经典问题
`─────────────────────────────────────────────────`

---

## 目录

1. [是否需要重启电脑](#1-是否需要重启电脑)
2. [安装 VS Code](#2-安装-vs-code)
3. [安装 Claude Code 扩展](#3-安装-claude-code-扩展)
4. [配置 Claude Code 连接 Router（核心难点）](#4-配置-claude-code-连接-router核心难点)
5. [配置 Claude Code Router（config.json）](#5-配置-claude-code-routerconfigjson)
6. [配置开机启动脚本](#6-配置开机启动脚本)
7. [完整工作流验证](#7-完整工作流验证)
8. [故障排查指南](#8-故障排查指南)
9. [日常使用备忘](#9-日常使用备忘)
10. [附录：文档变更记录](#附录文档变更记录)

---

## 1. 是否需要重启电脑

**不需要强制重启。** 以下情况才需要重启：

| 场景 | 需要重启？ |
|------|-----------|
| VS Code 安装后首次运行 | ❌ 不需要，安装完即可启动 |
| VS Code 卸载后清理残留 | ✅ 推荐重启，确保注册表和进程完全清理 |
| Claude Code Router 设为开机自启 | ❌ 不需要，设置后下次开机生效 |

> 结论：如已卸载旧 VS Code，**建议重启一次确保无残留进程**，再开始全新安装。不重启也可直接开始安装。

---

## 2. 安装 VS Code

### 2.1 下载安装包

访问 https://code.visualstudio.com/ 下载 **System Installer（系统安装版，64位）**。

> 推荐选择 System Installer 而非 User Installer，因为系统安装版对所有用户可用，且权限更完整。

`★ Insight ─────────────────────────────────────`
System Installer 路径在 `C:\Program Files\Microsoft VS Code\`，所有用户都能用；User Installer 装在 `C:\Users\你的用户名\AppData\Local\Programs\`，只有当前用户可用。选 System 省去后续权限问题的麻烦。
`─────────────────────────────────────────────────`

### 2.2 安装步骤

1. 双击下载的 `VSCodeSetup-x64-xxx.exe`
2. 同意许可协议
3. 安装选项建议勾选：
   - [x] 添加到上下文菜单（方便右键用 VS Code 打开文件和目录）
   - [x] 将"通过 Code 打开"操作添加到 Windows 资源管理器文件/目录上下文菜单
   - [x] 将 VS Code 注册为受支持文件类型的编辑器
   - [x] 添加到 PATH（**必须勾选**，否则系统找不到 `code` 命令）
4. 一路下一步完成安装

### 2.3 验证安装

```batch
code --version
```

应输出类似 `1.98.0` 这样的版本号。

---

## 3. 安装 Claude Code 扩展

### 3.1 前置条件

```batch
node -v   # 应 ≥ 18
npm -v
```

### 3.2 安装扩展

**方法一：VS Code 扩展市场（推荐）**

1. 打开 VS Code
2. 按 `Ctrl+Shift+X` 打开扩展面板
3. 搜索 `Claude Code`（发布者：Anthropic）
4. 点击 **Install**

**方法二：命令行安装**

```batch
code --install-extension anthropic.claude-code
```

### 3.3 验证扩展安装

按 `Ctrl+Shift+P`，输入 `Claude Code`，应能看到相关命令，如：

- `Claude Code: Start Session`
- `Claude Code: Explain Code`

> 安装后 VS Code 可能出现 Claude Code 欢迎界面（"Get started with Claude Code"），这是正常的首次启动界面，直接关掉即可。

---

## 4. 配置 Claude Code 连接 Router（核心难点）

### 4.1 配置层级说明（非常重要）

Claude Code 读取 `ANTHROPIC_BASE_URL` 的优先级如下：

| 优先级 | 配置位置 | 文件路径 | 说明 |
|--------|---------|---------|------|
| 🔴 **最高** | Claude 原生配置 | `C:\Users\%USERNAME%\.claude\settings.json` | **本方案的推荐配置位置** |
| 🟡 中等 | VS Code 设置 | VS Code 的 `settings.json`（`claudeCode.environmentVariables`） | 部分扩展版本可能不生效 |
| 🟢 最低 | Windows 系统环境变量 | 系统属性 → 环境变量 | 全局生效但优先级最低 |

**关键结论：** 如果 `.claude\settings.json` 中设置了 `ANTHROPIC_BASE_URL`，它将覆盖所有其他位置的配置。之前排查数小时的问题，根因就是这个高阶配置仍指向旧地址。

`★ Insight ─────────────────────────────────────`
为什么会有三层配置？因为 Claude Code 在不同生命周期阶段被不同方式配置：
1. **早期**：只用系统环境变量（简单部署）
2. **中期**：VS Code 插件时代，插件进程可以注入自己的环境变量
3. **现在**：Claude 原生配置文件（`.claude/settings.json`）是最新的配置方式，优先级最高

如果你改了 VS Code 设置或系统变量却没生效，去 `.claude/settings.json` 看看——它很可能是"罪魁祸首"。
`─────────────────────────────────────────────────`

### 4.2 推荐方案：修改 Claude 原生配置文件（✅ 推荐）

修改 `C:\Users\%USERNAME%\.claude\settings.json`：

```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "你的token",
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:3456",
    "API_TIMEOUT_MS": "3000000",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "deepseek-chat",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "deepseek-chat",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "deepseek-chat"
  }
}
```

关键配置说明：

| 配置项 | 值 | 作用 |
|--------|----|------|
| `ANTHROPIC_BASE_URL` | `http://127.0.0.1:3456` | 指向本地 Router，接管所有 API 请求 |
| `ANTHROPIC_AUTH_TOKEN` | 已有值保留 | 保留原有认证信息 |
| `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` | `1` | 禁用非必要网络请求，减少干扰 |
| 三个 `ANTHROPIC_DEFAULT_*_MODEL` | `deepseek-chat` | 不同场景默认模型指向 Router 可用模型 |

**配置后需 Reload VS Code：** `Ctrl+Shift+P` → `Developer: Reload Window`

### 4.3 备选方案：VS Code 设置（不推荐，部分版本可能不生效）

```json
{
  "claudeCode.environmentVariables": [
    {
      "name": "ANTHROPIC_BASE_URL",
      "value": "http://127.0.0.1:3456"
    },
    {
      "name": "ANTHROPIC_API_KEY",
      "value": "dummy"
    }
  ],
  "claudeCode.suggestionsEnabled": false
}
```

### 4.4 备选方案：Windows 系统环境变量（最弱优先级）

```
ANTHROPIC_BASE_URL = http://127.0.0.1:3456
ANTHROPIC_API_KEY  = dummy
```

### 4.5 验证配置生效

配置完成后，在 VS Code 终端或系统终端运行：

```batch
echo %ANTHROPIC_BASE_URL%
```

确认输出为 `http://127.0.0.1:3456`。

**验证整条链路是否通的命令：**

```batch
ccr code "返回ok即可"
```

如果能正常返回结果，说明 Router → 模型链路正常。

---

## 5. 配置 Claude Code Router（config.json）

配置文件位于 `C:\Users\%USERNAME%\.claude-code-router\config.json`。

### 5.1 完整配置示例

```json
{
  "LOG": true,
  "LOG_LEVEL": "debug",
  "HOST": "127.0.0.1",
  "PORT": 3456,
  "API_TIMEOUT_MS": "600000",
  "Providers": [
    {
      "name": "deepseek",
      "api_base_url": "https://api.deepseek.com/chat/completions",
      "api_key": "你的deepseek-key",
      "models": ["deepseek-chat", "deepseek-reasoner"]
    },
    {
      "name": "laozhang.ai",
      "api_base_url": "https://api.laozhang.ai/v1/chat/completions",
      "api_key": "你的中转key",
      "models": [
        "claude-opus-4-6",
        "claude-haiku-4-5-20251001",
        "claude-sonnet-4-6"
      ]
    }
  ],
  "Router": {
    "default": "deepseek,deepseek-chat",
    "background": "deepseek,deepseek-chat",
    "think": "deepseek,deepseek-reasoner",
    "longContext": "deepseek,deepseek-chat",
    "longContextThreshold": 100000,
    "webSearch": "deepseek,deepseek-chat",
    "image": "laozhang.ai,claude-sonnet-4-6"
  }
}
```

### 5.2 路由规则说明

| 场景 | 路由目标 | 说明 |
|------|---------|------|
| 普通对话 | deepseek-chat | 日常编码对话 |
| 后台任务 | deepseek-chat | 自动任务（如自动补全、lint 修复） |
| 深度思考 | deepseek-reasoner | 需要推理的复杂问题（对应 R1 模型） |
| 长上下文 | deepseek-chat | 超过 100000 token 的对话 |
| 看图 | laozhang.ai → claude-sonnet-4-6 | 多模态请求走中转 Claude |

### 5.3 Router 服务管理命令

```batch
ccr start    # 启动 Router（后台常驻）
ccr stop     # 停止 Router
ccr status   # 查看运行状态（端口、PID）
ccr restart  # 重启
ccr code     # 在终端中使用 Router + Claude 对话
```

### 5.4 Router 日志查看

日志文件位于 `C:\Users\%USERNAME%\.claude-code-router\logs\`，按时间戳命名。

查看最新日志：

```batch
dir /o-d C:\Users\%USERNAME%\.claude-code-router\logs\
```

查看最新日志的最后部分：

```batch
powershell -Command "Get-ChildItem 'C:\Users\%USERNAME%\.claude-code-router\logs\' | Sort-Object LastWriteTime -Descending | Select-Object -First 1 | ForEach-Object { Get-Content $_.FullName -Tail 100 }"
```

---

## 6. 配置开机启动脚本

目标是：**开机后 Router 自动启动 → 双击 VS Code → 直接使用 Claude 扩展对话**。

### 6.1 方法一：注册表 Run 键（✅ 最终推荐）

**原理：** Windows 注册表 `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 中的程序会在用户登录时自动启动。这是 Windows 最原生的开机启动方式——不需要管理员权限，不需要额外服务。

`★ Insight ─────────────────────────────────────`
注册表 Run 键经历了几轮方案迭代后的最终选择：
1. ❌ **启动文件夹 + ccr.cmd** — CMD 窗口一闪而过，进程未驻留
2. ❌ **启动文件夹 + 快捷方式 → node.exe cli.js** — 缺少日志和重试，与 VS Code 并发抢资源
3. ❌ **任务计划程序** — 需要管理员权限，`schtasks` 命令对空格路径的引号转义极为坑人，/delay 参数只支持到分钟级
4. ✅ **注册表 Run 键 + node.exe cli.js restart** — 无需管理员，引号问题简单，开机几秒就启动

核心原则：**直接执行 `node.exe` + `cli.js`，绕过 `ccr.cmd`**。
`─────────────────────────────────────────────────`

**安装命令（一行复制粘贴到 PowerShell）：**

```powershell
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'Claude Code Router' -Value 'C:\Program Files\nodejs\node.exe "C:\Users\HUAWEI\AppData\Roaming\npm\node_modules\@musistudio\claude-code-router\dist\cli.js" restart'
```

**验证是否设置成功：**

```powershell
Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'Claude Code Router'
```

正常输出应包含：
```
Claude Code Router : C:\Program Files\nodejs\node.exe "C:\...\cli.js" restart
```

**一键脚本：** 项目目录中的 `setup_ccr_autostart.bat` 包含完整的安装流程（清理旧方案 + 设置注册表 + 立即启动），双击运行即可。

**为什么要用 `restart` 而不是 `start`？**

| 命令 | 开机场景表现 |
|------|-------------|
| `ccr start` | 启动一个新实例 |
| `ccr restart` | 隐式检查进程状态，先尝试 stop（如果有旧进程）再 start。开机时没有旧进程，等同于 start，但语义更稳健 |

**为什么不直接用 `ccr.cmd restart`？** 因为 `ccr.cmd` 是批处理文件，开机启动时 CMD 窗口一闪而过，Router 进程可能实际未能驻留。直接指向 `node.exe` + `cli.js restart` 跳过 CMD 层，启动更可靠。

**注册表 Run 键的执行时机：** 用户登录完成后、桌面出现后约 **3-8 秒** 即执行。比任务计划程序更快（后者即使设置最短延迟也是 1 分钟）。

⚡ **如需临时测试而不重启：** 在终端手动运行 `ccr restart` 即可。

### 6.2 方法二（备选）：任务计划程序

如果注册表方案不生效（极少数情况），可以改回任务计划程序方案。

1. 按 `Win+R`，输入 `taskschd.msc`，回车
2. 右侧点击"创建基本任务"
3. 名称：`Claude Code Router`
4. 触发器：选 **"当前用户登录时"**（不要选"计算机启动时"）
5. 操作：**启动程序**
   - 程序/脚本：`C:\Program Files\nodejs\node.exe`
   - 参数：`C:\Users\HUAWEI\AppData\Roaming\npm\node_modules\@musistudio\claude-code-router\dist\cli.js restart`

> **为什么用"用户登录时"而非"计算机启动时"？** "系统启动时"执行太早，PATH 和网络环境可能未就绪。

### 6.3 VS Code 桌面快捷方式（可选）

安装 VS Code 后，开始菜单可以找到 VS Code。如果需要手动创建桌面快捷方式：

开始菜单 → 找到 VS Code → 右键 → 更多 → 打开文件位置 → 右键快捷方式 → 发送到 → 桌面快捷方式

---

## 7. 完整工作流验证

### 7.1 验证 Router 运行状态

```batch
ccr status
```

应该看到：

```
📊 Claude Code Router Status
════════════════════════════════════════
✅ Status: Running
🆔 Process ID: xxxx
🌐 Port: 3456
📡 API Endpoint: http://127.0.0.1:3456
```

### 7.2 验证 VS Code + Claude Code 对话

1. 打开 VS Code
2. 点击左侧活动栏的 Claude Code 图标
3. 输入提示词测试对话

### 7.3 完整数据流

```
你输入提示词
    ↓
VS Code Claude Code 扩展
    ↓  读取 ~/.claude/settings.json → ANTHROPIC_BASE_URL = http://127.0.0.1:3456
Claude Code Router (localhost:3456)
    ↓  按 Router 配置路由规则
DeepSeek API / 中转 API
    ↓
模型返回响应
    ↑_______ 逐流返回给 VS Code 显示
```

### 7.4 开机自启验证

1. 重启电脑
2. 打开终端，运行 `ccr status`，应直接看到 Running 状态（不需要手动运行 `ccr start`）
3. 打开 VS Code，Claude Code 应能直接对话

---

## 8. 故障排查指南

### 问题 1：Claude Code 弹出登录界面（"How do you want to log in?"）

**原因：** Claude Code 未找到 `ANTHROPIC_BASE_URL` 配置，尝试直连 Anthropic 官方 API。

**排查步骤：**
1. 检查 `C:\Users\%USERNAME%\.claude\settings.json` 中是否正确配置
2. Reload VS Code 窗口：`Ctrl+Shift+P` → `Developer: Reload Window`
3. 如仍未生效，检查系统环境变量是否设置正确

### 问题 2：请求发出后一直"闪"或转圈，最终超时无响应

**原因：** `ANTHROPIC_BASE_URL` 指向了错误地址（如指向智谱 AI），造成请求发送到错误的服务器，返回 401 认证失败。

**排查步骤：**
1. 查看 VS Code 输出面板（查看 → 输出 → 下拉选 Claude Code），日志中如有 `401` 或"身份验证失败"，说明 BASE_URL 配置有误
2. 重点检查 `C:\Users\%USERNAME%\.claude\settings.json` 中的配置
3. 在终端运行 `echo %ANTHROPIC_BASE_URL%` 确认系统变量

### 问题 3：ccr 命令找不到

```batch
# 检查 npm 全局安装路径是否在 PATH 中
npm list -g ccr
```

### 问题 4：重启后 Router 未自动启动

**现象：** 配置了开机自启，重启电脑后 `ccr status` 显示 Router 未运行，需要手动 `ccr restart`。

**已确认的根因（实战总结）：**

1. ❌ **启动文件夹 + `ccr.cmd start/restart`** — `ccr.cmd` 是批处理文件，开机启动时 CMD 窗口一闪而过，Router 的 Node 进程实际未能驻留。任务计划程序即使返回"成功"(退出码 0)，也只是 CMD 的退出码，不代表 Router 在监听端口。
2. ❌ **任务计划程序 + "系统启动时"** — 该触发器在环境变量、网络尚未完全就绪的早期阶段执行，Node.js 进程无法正常启动。
3. ❌ **启动文件夹快捷方式 + `ccr.cmd`（无参数）** — 等于空操作。
4. ❌ **任务计划程序 + 管理员权限门槛** — `schtasks /create` 需要管理员权限，且对空格路径的引号解析非常坑（`Program Files` 会被当作两个参数），"拒绝访问"困扰了多次安装。
5. ❌ **启动文件夹快捷方式 → node.exe cli.js start（无延迟）** — 开机时与 VS Code 并发启动，Router 还没就绪 VS Code 已经在等它。

**✅ 已验证的修复方案（2026-05-07 实测有效）：**

**步骤 1（推荐）：使用注册表 Run 键**

注册表方案是经过多轮方案迭代后的最终选择，优缺点最均衡：
- ✅ 不需要管理员权限
- ✅ 引号转义简单（`reg add` 参数清晰）
- ✅ 登录后 3-8 秒即启动，比任务计划程序快得多
- ✅ 没有 CMD 窗口一闪而过的问题

在 PowerShell 中运行：

```powershell
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'Claude Code Router' -Value 'C:\Program Files\nodejs\node.exe "C:\Users\HUAWEI\AppData\Roaming\npm\node_modules\@musistudio\claude-code-router\dist\cli.js" restart'
```

**步骤 2：立即启动 Router（无需重启）**

```batch
ccr restart
```

**步骤 3：验证**

重启电脑 → 打开终端 → 运行 `ccr status`，看到 `Running` 即为成功。

**如果仍然失败，运行项目目录中的 `setup_ccr_autostart.bat`（一键安装，清理旧方案 + 设置注册表 + 立即启动）。**

### 问题 5：重复配置导致混乱

如果有多处配置（VS Code settings.json、.claude/settings.json、系统环境变量），**以 .claude/settings.json 为准**，其他位置可以清理掉，避免将来混淆。

---

## 9. 日常使用备忘

| 命令/操作 | 用途 |
|-----------|------|
| `ccr status` | 查看 Router 运行状态 |
| `ccr stop` | 停止 Router |
| `ccr start` | 启动 Router |
| `ccr restart` | 重启 Router |
| `ccr code "提示词"` | 终端中使用 Claude 对话 |
| VS Code → Claude Code 图标 | VS Code 中启动对话 |
| `Ctrl+Shift+P` → `Developer: Reload Window` | 配置更改后重载 VS Code |

### 日常开机流程

```
1. 电脑开机 → 自动登录
2. 注册表 Run 键自动启动 Router（登录后 3-8 秒）
3. 打开 VS Code
4. 点 Claude Code 图标开始对话
```

> **如开机后 `ccr status` 显示未运行：** 手动 `ccr restart` 即可（或者运行 `setup_ccr_autostart.bat` 修复），不影响 VS Code 中使用。

### 遇到问题时优先检查

1. `ccr status` — Router 是否在运行？
2. `.claude/settings.json` — `ANTHROPIC_BASE_URL` 是否为 `http://127.0.0.1:3456`？
3. VS Code → 输出面板 → Claude Code — 有无错误日志？
4. Router 日志 — 最新日志中有无报错？

---

---
## 附录：文档变更记录

| 日期 | 变更内容 |
|------|---------|
| 2026-05-06 | 初版创建 |
| 2026-05-06 | 更新：启动文件夹法降级为次选，任务计划程序升为推荐；补充启动文件夹局限性说明；新增故障排查"重启后 Router 未自动启动"及一键创建 BAT 脚本；新增快捷方式验证 PowerShell 命令 |
| 2026-05-06 | 更新：启动文件夹改为直接执行 `node.exe cli.js start` 绕过 `ccr.cmd`，避免窗口一闪而过；任务计划程序触发器改为"用户登录时"；故障排查问题 4 重写为实战验证后的修复方案 |
| 2026-05-07 | **大版本更新：** 最终推荐方案改为 **注册表 Run 键**；清理了桌面和 `~/.claude-code-router/` 中的所有旧脚本残留；文档全面更新第 6 节、故障排查问题 4、日常开机流程；新增 `setup_ccr_autostart.bat` 为注册表方案；统一使用 `ccr restart` 替代 `ccr start`；新增实战 Insight 说明注册表方案迭代历程，用 `ccr restart` 替代 `ccr start` 的理由；配置模型字段更新为 `glm-4.5-air`/`glm-4.7`/`glm-5`

*方案文档结束 | 最后更新：2026-05-07*
