@echo off
setlocal enabledelayedexpansion
title TMTweak Service Tweaker

:: Check Administrator Privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Script ini harus dijalankan sebagai Administrator!
    echo Silakan klik kanan Tweak.bat lalu pilih "Run as administrator".
    echo.
    pause
    exit /b 1
)

set "SERVICE_FILE=%~dp0services.txt"
set "LOG_FILE=%~dp0tweak_log.txt"

if not exist "%SERVICE_FILE%" (
    echo.
    echo [ERROR] File %SERVICE_FILE% tidak ditemukan!
    echo Pastikan file services.txt berada di folder yang sama dengan Tweak.bat.
    echo.
    pause
    exit /b 1
)

:: Clear / Initialize Log File
echo ================================================== > "%LOG_FILE%"
echo TMTweak Service Tweaker Log >> "%LOG_FILE%"
echo Date: %DATE% %TIME% >> "%LOG_FILE%"
echo ================================================== >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

echo ==================================================
echo         TMTWEAK SERVICE DISABLE SCRIPT
echo ==================================================
echo.
echo Memproses service dari services.txt...
echo.

:: Loop through services.txt
for /f "usebackq eol=; tokens=*" %%S in ("%SERVICE_FILE%") do (
    set "SERVICE_NAME=%%S"
    
    :: Remove whitespace if any
    for /f "tokens=*" %%A in ("!SERVICE_NAME!") do set "SERVICE_NAME=%%A"
    
    if not "!SERVICE_NAME!"=="" (
        echo Processing: !SERVICE_NAME!
        
        :: Query existing Start value
        set "DEFAULT_VAL="
        for /f "tokens=3" %%V in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\!SERVICE_NAME!" /v Start 2^>nul ^| findstr /i "Start"') do (
            set "HEX_VAL=%%V"
            set /a "DEFAULT_VAL=!HEX_VAL!" 2>nul
        )
        
        if defined DEFAULT_VAL (
            :: Write to log
            >> "%LOG_FILE%" echo [!SERVICE_NAME!]
            >> "%LOG_FILE%" echo Default = !DEFAULT_VAL!
            >> "%LOG_FILE%" echo Tweak = 4
            >> "%LOG_FILE%" echo.
            
            :: Set Start = 4 (Disabled)
            reg add "HKLM\SYSTEM\CurrentControlSet\Services\!SERVICE_NAME!" /v Start /t REG_DWORD /d 4 /f >nul 2>&1
            if !errorlevel! equ 0 (
                echo   [OK] Start value changed to 4 ^(Default: !DEFAULT_VAL!^)
            ) else (
                echo   [FAIL] Failed to update registry value
            )
        ) else (
            :: Service key or Start value not found
            >> "%LOG_FILE%" echo [!SERVICE_NAME!]
            >> "%LOG_FILE%" echo Status = Service registry key not found ^(Skipped^)
            >> "%LOG_FILE%" echo.
            
            echo   [SKIP] Service registry key not found
        )
    )
)

echo.
echo ==================================================
echo Proses tweak selesai. Log disimpan ke: tweak_log.txt
echo ==================================================
echo.
echo [PERHATIAN / SAFE MODE NOTICE]
echo Service Defender/Security berikut TIDAK dimatikan oleh script ini.
echo Jika ingin mematikannya, harap lakukan secara manual via SAFE MODE:
echo.
echo  - MsSecCore         - wdnisdrv
echo  - MDCORESVC        - wdnissvc
echo  - wdboot            - wtd
echo  - wdfilter          - windefend
echo  - wildsvc           - wpnservice
echo  - wpnuserservice
echo ==================================================
echo.
pause
