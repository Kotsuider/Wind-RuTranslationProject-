@echo off
chcp 65001 >nul
cd /d "%~dp0"

set PATH=C:\msys64\mingw32\bin;%PATH%
gcc.exe -O2 -shared -s -Wall -Wextra -finput-charset=UTF-8 -fexec-charset=UTF-8 ^
    -o "..\winmm.dll" wind_hook.c winmm_proxy.S winmm.def ^
    -luser32 -lgdi32 -Wl,--enable-stdcall-fixup
if %ERRORLEVEL% equ 0 (
    echo [OK] Built ..\winmm.dll
) else (
    echo [ERROR] Build failed
    exit /b 1
)
chcp 65001 >nul
call "%~dp0..\Обновить_Манифест.bat"
if errorlevel 1 exit /b 1
exit /b 0
