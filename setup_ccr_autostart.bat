@echo off
chcp 65001 >nul
title Claude Code Router 开机启动设置
cd /d "%~dp0"

echo =======================================================
echo   Claude Code Router - 开机启动设置
echo   方案：注册表 Run 键（无需管理员权限）
echo   目标：开机后 ccr status = Running
echo =======================================================
echo.

set NODE_PATH=C:\Program Files\nodejs\node.exe
set CLIJS_PATH=C:\Users\HUAWEI\AppData\Roaming\npm\node_modules\@musistudio\claude-code-router\dist\cli.js

:: ── 验证关键路径 ──
echo [验证] 检查 Router 相关文件...
if not exist "%NODE_PATH%" (
    echo   ❌ 找不到 node.exe，路径：%NODE_PATH%
    pause
    exit /b 1
)
if not exist "%CLIJS_PATH%" (
    echo   ❌ 找不到 cli.js，路径：%CLIJS_PATH%
    echo   可能原因：ccr 未安装或未装全局包
    pause
    exit /b 1
)
echo   ✅ node.exe    ✓
echo   ✅ cli.js      ✓
echo.

:: ═══════════════════════════════════════════════
:: 步骤 1：清理旧的启动方式
:: ═══════════════════════════════════════════════
echo [1/3] 清理旧的启动方式...

:: 删除启动文件夹快捷方式
set STARTUP_DIR=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
if exist "%STARTUP_DIR%\Claude Code Router.lnk" (
    del "%STARTUP_DIR%\Claude Code Router.lnk"
    echo   ✅ 已删除启动文件夹快捷方式
)

:: 删除旧计划任务（如果有）
schtasks /delete /tn "Claude Code Router" /f >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo   ✅ 已删除旧版计划任务
) else (
    echo   ℹ️ 无旧计划任务残留
)

:: 删除旧注册表键（如果有）
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Claude Code Router" /f >nul 2>&1
echo   ✅ 已清理旧注册表项
echo.

:: ═══════════════════════════════════════════════
:: 步骤 2：创建注册表 Run 键
:: ═══════════════════════════════════════════════
echo [2/3] 设置注册表 Run 键（开机自启）...

:: 使用 reg add 写入当前用户的 Run 键
:: 值 = node.exe "C:\...\cli.js" start
:: 双引号包裹 cli.js 路径以保护空格
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" ^
    /v "Claude Code Router" ^
    /t REG_SZ ^
    /d "\"%NODE_PATH%\" \"%CLIJS_PATH%\" restart" ^
    /f >nul

if %ERRORLEVEL% EQU 0 (
    echo   ✅ 注册表 Run 键设置成功
    echo      └─ 路径：HKCU\...\Run\Claude Code Router
    echo      └─ 值：%NODE_PATH% "%CLIJS_PATH%" restart
    echo      └─ 生效时机：下次用户登录时
) else (
    echo   ❌ 注册表写入失败
    pause
    exit /b 1
)
echo.

:: ═══════════════════════════════════════════════
:: 步骤 3：立即启动 Router
:: ═══════════════════════════════════════════════
echo [3/3] 立即启动 Router（本次会话立即可用）...
start "Claude Code Router" "%NODE_PATH%" "%CLIJS_PATH%" restart
echo   ✅ Router 已启动
echo.

:: ═══════════════════════════════════════════════
:: 完成
:: ═══════════════════════════════════════════════
echo ────────────────────────────────────────────
echo   ✅ 全部完成！
echo.
echo   🔹 本次会话：Router 已启动，可直接使用
echo   🔹 下次开机：登录后自动启动（注册表 Run 键）
echo.
echo   🔍 验证状态：ccr status
echo   📋 日志目录：%USERPROFILE%\.claude-code-router\logs\
echo.
echo   ⚠️ 如需移除开机自启，运行：
echo      reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Claude Code Router" /f
echo ────────────────────────────────────────────
echo.
pause
