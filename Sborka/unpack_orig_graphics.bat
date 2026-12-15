@echo off
chcp 65001 >nul
setlocal
title Unpack Original Graphics Reference
cd /d "%~dp0"

set "ROOT=%~dp0.."
set "TOOL=%~dp0wind_paz.exe"
set "REF_DIR=%~dp0orig_graphics"

if not exist "%TOOL%" (
    echo [ERROR] wind_paz.exe not found!
    pause
    exit /b 1
)

if not exist "%REF_DIR%" mkdir "%REF_DIR%"

for %%A in (sys1 bg1 bg2) do (
    if exist "%ROOT%\%%A.paz" (
        echo [*] Unpacking %%A.paz...
        "%TOOL%" "%ROOT%\%%A.paz"
        if exist "%ROOT%\unpacked_%%A" (
            if exist "%REF_DIR%\%%A" rmdir /s /q "%REF_DIR%\%%A"
            move /y "%ROOT%\unpacked_%%A" "%REF_DIR%\%%A" >nul
        )
    )
)

echo.
echo [OK] Reference graphics unpacked to "%REF_DIR%"
if /i not "%~1"=="--no-pause" pause
