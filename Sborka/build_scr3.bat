@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "ROOT=%~dp0.."
set "TOOL=%~dp0wind_paz.exe"
set "MD_DIR=%~dp0scripts_md"
set "ORIG_SCR2=%ROOT%\scr2.paz"
set "TPL_DIR=%~dp0_tmp\unpacked_scr2"
set "BUILD_SCR3=%~dp0_tmp\scr3"
set "OUT_PAZ=%ROOT%\scr3.paz"
set "WRAP_LIMIT=56"

if not exist "%TOOL%" (
    echo [ERROR] wind_paz.exe not found at "%TOOL%"
    exit /b 1
)

if not exist "%MD_DIR%" (
    echo [ERROR] scripts_md folder not found at "%MD_DIR%"
    exit /b 1
)

if not exist "%TPL_DIR%" (
    if not exist "%ORIG_SCR2%" (
        echo [ERROR] Original scr2.paz not found at "%ORIG_SCR2%"
        exit /b 1
    )
    echo [*] Unpacking original scr2.paz template...
    if not exist "%~dp0_tmp" mkdir "%~dp0_tmp"
    if exist "%ROOT%\unpacked_scr2" (
        xcopy /e /i /y /q "%ROOT%\unpacked_scr2" "%TPL_DIR%" >nul
    ) else (
        "%TOOL%" "%ORIG_SCR2%"
        if !ERRORLEVEL! NEQ 0 exit /b 1
        xcopy /e /i /y /q "%ROOT%\unpacked_scr2" "%TPL_DIR%" >nul
    )
)

if exist "%BUILD_SCR3%" rmdir /s /q "%BUILD_SCR3%"
mkdir "%BUILD_SCR3%"

echo [*] Importing translations from scripts_md (wrap=%WRAP_LIMIT%)...
"%TOOL%" import-md "%MD_DIR%" "%TPL_DIR%" "%BUILD_SCR3%" %WRAP_LIMIT%
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Translation import failed!
    exit /b 1
)

rem Skip the English patch preface after import. Latin-1 preserves every script byte.
powershell.exe -NoProfile -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "$file = Join-Path $env:BUILD_SCR3 'A001.mis';" ^
    "$enc = [Text.Encoding]::GetEncoding(28591);" ^
    "$src = [IO.File]::ReadAllText($file, $enc);" ^
    "$prefix = '(?m)(?<=^\.label\tnotClear\r\n)\.transition\t0\t\*\t60\r\n\.stage\t\*\tBLACK\.png\t0\t0\r\n\.panel\t10\r\n';" ^
    "$messages = (2..9 | ForEach-Object { '\.message\t' + $_ + '\t[^\r\n]*\r\n' }) -join '';" ^
    "$block = [regex]($prefix + $messages + '\.panel\t0\r\n(?=\.playSE\tA3_01001\.ogg\t)');" ^
    "if ($block.Matches($src).Count -ne 1) { throw 'Unexpected A001 preface' };" ^
    "[IO.File]::WriteAllText($file, $block.Replace($src, ''), $enc)"
if errorlevel 1 exit /b 1

echo [*] Packing scr3.paz...
"%TOOL%" pack "%BUILD_SCR3%" "%OUT_PAZ%"
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Packing scr3.paz failed!
    exit /b 1
)

if defined WIND_BATCH_BUILD goto :packed
chcp 65001 >nul
call "%~dp0..\Обновить_Манифест.bat"
if errorlevel 1 exit /b 1
:packed
echo [OK] Built "%OUT_PAZ%"
exit /b 0
