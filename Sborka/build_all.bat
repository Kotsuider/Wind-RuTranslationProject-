@echo off
chcp 65001 >nul
setlocal
set "WIND_BATCH_BUILD=1"
title Wind RU - Build All PAZ Archives
cd /d "%~dp0"

echo ==================================================
echo   Wind RU - Building scr3.paz, sys2.paz, bg3.paz
echo ==================================================
echo.

echo [1/3] scr3.paz (scripts)...
call "%~dp0build_scr3.bat"
if %ERRORLEVEL% NEQ 0 goto :fail
echo.

echo [2/3] sys2.paz (UI graphics)...
call "%~dp0build_sys2.bat"
if %ERRORLEVEL% NEQ 0 goto :fail
echo.

echo [3/3] bg3.paz (BG / dates / CG)...
call "%~dp0build_bg3.bat"
if %ERRORLEVEL% NEQ 0 goto :fail
echo.

echo ==================================================
chcp 65001 >nul
call "%~dp0..\Обновить_Манифест.bat"
if errorlevel 1 goto :fail
echo   [SUCCESS] All ready archives placed in root!
echo ==================================================
if /i not "%~1"=="--no-pause" pause
exit /b 0

:fail
echo.
echo [FAILED] Build stopped with error %ERRORLEVEL%.
if /i not "%~1"=="--no-pause" pause
exit /b 1
