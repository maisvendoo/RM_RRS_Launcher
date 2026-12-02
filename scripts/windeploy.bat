@echo off
setlocal EnableExtensions
chcp 65001 >nul
title RRS Launcher - Deploy Qt Runtime

if "%1"=="" (
 echo Usage: windeploy.bat ^<path-to-exe-dir^>
 echo Example: windeploy.bat ..\..\bin
 exit /b 1
)

set "BIN_DIR=%~f1"
if not exist "%BIN_DIR%\RRS Launcher.exe" (
 echo ERROR: RRS Launcher.exe not found in %BIN_DIR%
 exit /b 1
)

echo Deploying Qt runtime for RRS Launcher...
echo Target: %BIN_DIR%

windeployqt "%BIN_DIR%\RRS Launcher.exe"
if errorlevel 1 (
 echo ERROR: windeployqt failed.
 pause
 exit /b 1
)

echo.
echo Deploy complete.
pause
exit /b 0