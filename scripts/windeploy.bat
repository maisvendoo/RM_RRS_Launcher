@echo off
setlocal EnableExtensions
chcp 65001 >nul
title RRS Launcher - Deploy Qt Runtime

rem Определяем корень проекта и bin относительно скрипта
for %%I in ("%~dp0..\..") do set "ROOT=%%~fI"
set "BIN_DIR=%ROOT%\bin"

if not exist "%BIN_DIR%\RRS-launcher.exe" (
 echo ERROR: RRS-launcher.exe not found in %BIN_DIR%
 echo Run scripts\build.bat first.
 pause
 exit /b 1
)

set "QT_DIR=C:\Qt\6.8.0\mingw_64"

echo Deploying Qt runtime for RRS Launcher...
echo Target: %BIN_DIR%

if exist "%QT_DIR%\bin\windeployqt.exe" (
 set "WIN_DEPLOY=%QT_DIR%\bin\windeployqt.exe"
) else (
 set "WIN_DEPLOY=windeployqt"
)

"%WIN_DEPLOY%" "%BIN_DIR%\RRS-launcher.exe"
if errorlevel 1 (
 echo ERROR: windeployqt failed.
 pause
 exit /b 1
)

echo.
echo Deploy complete. Qt DLLs deployed to %BIN_DIR%
pause
exit /b 0