@echo off
echo === 快速停止商城项目 ===

REM 直接杀死进程
taskkill /F /IM java.exe > nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo Java进程已停止
) else (
    echo 未找到运行的Java进程
)

REM 额外检查端口
netstat -ano | findstr :28019 > nul
if %ERRORLEVEL% EQU 0 (
    echo 端口28019仍在使用，尝试强制关闭...
    for /f "tokens=5" %%a in ('netstat -ano ^| findstr :28019') do (
        taskkill /F /PID %%a > nul
    )
)

echo 停止完成
pause