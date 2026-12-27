@echo off
rem Builds the Android app (APK or AAB) on Windows. Double-click to open the menu,
rem or pass a menu number: build-android.bat 4
rem When this file is alone in a folder, it downloads the project next to itself.
setlocal
title Murshid - Android build
set "REPO=%~dp0"
if exist "%REPO%tool\build_android.ps1" goto run

set "REPO=%~dp0tawjihi-exams\"
if exist "%REPO%tool\build_android.ps1" goto run
if exist "%REPO%" goto broken

where git >nul 2>nul
if errorlevel 1 goto nogit
echo Downloading the project to "%REPO%" ...
git clone --depth 1 https://github.com/yhejazi2016/tawjihi-exams.git "%~dp0tawjihi-exams"
if errorlevel 1 goto failed
if exist "%REPO%tool\build_android.ps1" goto run

:broken
echo.
echo The project in "%REPO%" has no tool\build_android.ps1.
echo Get the latest version of the project, then try again.
goto failed

:nogit
echo Git is not installed. Get it from https://git-scm.com/download/win
echo then run this file again.

:failed
echo.
pause
exit /b 1

rem Everything after PowerShell stays on its line: the menu can update this file
rem while it runs, and cmd reads the next line from the new version.
:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%REPO%tool\build_android.ps1" %1 || pause & exit /b
