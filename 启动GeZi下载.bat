@echo off
setlocal
cd /d "%~dp0"
set "EXE=%~dp0app\GeZi\GeZi-download.exe"

echo ==========================================
echo   鸽子下载 GeZi v2.4.5
echo   夸克 / UC / 阿里云盘 / 迅雷云盘
echo ==========================================
echo.

if not exist "%EXE%" goto NOEXE

for /f "tokens=3" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full" /v Release 2^>nul') do set "NETREL=%%a"
if not defined NETREL goto NONET
if %NETREL% LSS 528040 goto OLDNET
goto RUN

:RUN
echo 正在启动...
start "" "%EXE%"
exit /b 0

:NOEXE
echo [X] 找不到便携版主程序:
echo     %EXE%
echo     请先解压 GeZi-v2.4.5-win-x64.zip 到 app 目录
pause
exit /b 1

:NONET
echo [!] 未检测到 .NET Framework 4.8，程序可能无法启动
echo     下载: https://dotnet.microsoft.com/download/dotnet-framework/net48
echo.
goto RUN

:OLDNET
echo [!] .NET Framework 版本偏低 (Release=%NETREL%)，建议升级到 4.8
echo.
goto RUN