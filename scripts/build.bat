@echo off
setlocal EnableExtensions
chcp 65001 >nul
title RRS Launcher - Release Build

rem Adjust these paths if your Qt/MinGW/Ninja installation differs.
set "QT_DIR=C:\Qt\6.8.0\mingw_64"
set "MINGW=C:\Qt\Tools\mingw1310_64\bin"
set "NINJA=C:\Qt\Tools\Ninja"
for %%I in ("%~dp0..") do set "ROOT=%%~fI"
for %%I in ("%~dp0..\..") do set "PARENT=%%~fI"
if not exist "%ROOT%\CMakeLists.txt" (
 echo ERROR: CMakeLists.txt was not found next to this BAT file.
 goto failed
)
set "BUILD=%ROOT%\build-release"
set "OUTPUT=%ROOT%\bin"

rem Remove stale build products.
if exist "%BUILD%" rmdir /s /q "%BUILD%"

echo ==========================================
echo   RRS Launcher - Release Build
echo ==========================================
echo.
if not exist "%QT_DIR%\lib\cmake\Qt6\Qt6Config.cmake" (
 echo ERROR: Qt installation not found: %QT_DIR%
 goto failed
)
if not exist "%MINGW%\g++.exe" (
 echo ERROR: MinGW compiler not found: %MINGW%\g++.exe
 goto failed
)
if not exist "%NINJA%\ninja.exe" (
 echo ERROR: Ninja not found: %NINJA%\ninja.exe
 goto failed
)
where cmake >nul 2>nul
if errorlevel 1 (
 echo ERROR: CMake was not found in PATH.
 goto failed
)
set "PATH=%MINGW%;%NINJA%;%QT_DIR%\bin;%PATH%"
echo [1/2] Configure...
if not exist "%BUILD%" mkdir "%BUILD%"
pushd "%BUILD%"
cmake -G Ninja ^
 -DCMAKE_BUILD_TYPE=Release ^
 -DCMAKE_PREFIX_PATH="%QT_DIR%" ^
 -DCMAKE_CXX_COMPILER="%MINGW%\g++.exe" ^
 -DCMAKE_MAKE_PROGRAM="%NINJA%\ninja.exe" ^
 "%ROOT%"
if errorlevel 1 (
 popd
 goto failed
)

echo.
echo [2/2] Build...
cmake --build . --parallel 8
if errorlevel 1 (
 popd
 goto failed
)
popd
if not exist "%OUTPUT%" mkdir "%OUTPUT%"
if not exist "%BUILD%\single-exe\RRS-launcher.exe" (
 if not exist "%OUTPUT%\RRS-launcher.exe" (
  echo ERROR: RRS Launcher.exe was not created.
  goto failed
 )
)
if exist "%BUILD%\single-exe\RRS-launcher.exe" (
 copy /y "%BUILD%\single-exe\RRS-launcher.exe" "%OUTPUT%\RRS-launcher.exe" >nul
 if errorlevel 1 goto failed
)
for %%F in ("%OUTPUT%\RRS-launcher.exe") do echo EXE size: %%~zF bytes
echo.
echo [3/3] Deploy cfg...
if not exist "%PARENT%\cfg" (
 xcopy /y /e /i "%ROOT%\cfg" "%PARENT%\cfg" >nul
 echo cfg deployed to %PARENT%\cfg
) else (
 echo cfg already exists at %PARENT%\cfg
)

echo [4/4] Deploy Qt runtime...
windeployqt "%OUTPUT%\RRS-launcher.exe" >nul 2>&1
if errorlevel 1 (
 echo WARNING: windeployqt failed. Qt DLLs may be missing.
) else (
 echo Qt runtime deployed to %OUTPUT%
)
echo.
echo BUILD COMPLETE: %OUTPUT%\RRS-launcher.exe
echo Add-on archive extraction still requires 7z.exe from PATH or configured locations.
pause
exit /b 0

:failed
echo.
echo BUILD FAILED. Save the complete console output.
pause
exit /b 1