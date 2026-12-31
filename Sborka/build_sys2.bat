@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

set "ROOT=%~dp0.."
set "TOOL=%~dp0wind_paz.exe"
set "SRC_DIR=%~dp0sys2"
set "OUT_PAZ=%ROOT%\sys2.paz"

if not exist "%TOOL%" (
    echo [ERROR] wind_paz.exe not found at "%TOOL%"
    exit /b 1
)

if not exist "%SRC_DIR%" mkdir "%SRC_DIR%"

dir /b /s /a-d "%SRC_DIR%" 2>nul | findstr /r "." >nul
if %ERRORLEVEL% NEQ 0 (
    echo [SKIP] Folder Sborka\sys2 is empty - sys2.paz not built.
    exit /b 0
)

echo [*] Packing sys2.paz from "%SRC_DIR%"...
"%TOOL%" pack "%SRC_DIR%" "%OUT_PAZ%"
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Packing sys2.paz failed!
    exit /b 1
)

if defined WIND_BATCH_BUILD goto :packed
chcp 65001 >nul
call "%~dp0..\Обновить_Манифест.bat"
if errorlevel 1 exit /b 1
:packed
echo [OK] Built "%OUT_PAZ%"
exit /b 0
