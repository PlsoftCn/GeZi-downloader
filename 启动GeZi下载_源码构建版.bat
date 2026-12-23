@echo off
setlocal
cd /d "%~dp0"
set "EXE=%~dp0build\GeZi\GeZi-download.exe"

echo ==========================================
echo   鸽子下载 GeZi（源码构建版 v2.4.5）
echo ==========================================
echo.

if exist "%EXE%" goto RUN

echo [..] 未找到构建产物，开始编译...
where dotnet >nul 2>nul
if errorlevel 1 goto NODOTNET

dotnet build GeZi.slnx -c Release
if errorlevel 1 goto BUILDFAIL

python tools\package_release.py --from-build --out artifacts
if errorlevel 1 goto PACKFAIL

if not exist "%~dp0build" mkdir "%~dp0build"
powershell -NoProfile -Command "Expand-Archive -LiteralPath '%~dp0artifacts\GeZi-v2.4.5-win-x64.zip' -DestinationPath '%~dp0build' -Force"
if errorlevel 1 goto PACKFAIL
echo [OK] 构建完成
echo.

:RUN
echo 正在启动...
start "" "%EXE%"
exit /b 0

:NODOTNET
echo [X] 未安装 .NET SDK，无法构建
echo     下载: https://dotnet.microsoft.com/download
pause
exit /b 1

:BUILDFAIL
echo [X] 编译失败，请查看上方报错
pause
exit /b 1

:PACKFAIL
echo [X] 打包或解压失败，请查看上方报错
pause
exit /b 1