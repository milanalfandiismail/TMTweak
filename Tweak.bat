@echo off
setlocal enabledelayedexpansion
title TMTweak Service & Registry Tweaker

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
set "REG_FILE=%~dp0registry_tweaks.txt"
set "LOG_FILE=%~dp0tweak_log.txt"
set "MANUAL_FILE=%~dp0panduan_manual.txt"

:: Clear / Initialize Log File
echo ================================================== > "%LOG_FILE%"
echo TMTweak Service ^& Registry Tweaker Log >> "%LOG_FILE%"
echo Date: %DATE% %TIME% >> "%LOG_FILE%"
echo ================================================== >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

echo ==================================================
echo         TMTWEAK SERVICE ^& REGISTRY TWEAKER
echo ==================================================
echo.

:: 1. Process services.txt
if exist "%SERVICE_FILE%" (
    echo [1/2] Memproses service dari services.txt...
    echo.
    >> "%LOG_FILE%" echo --------------------------------------------------
    >> "%LOG_FILE%" echo [1] SERVICES TWEAKS
    >> "%LOG_FILE%" echo --------------------------------------------------
    >> "%LOG_FILE%" echo.
    
    for /f "usebackq eol=; eol=# tokens=*" %%S in ("%SERVICE_FILE%") do (
        set "SERVICE_NAME=%%S"
        for /f "tokens=*" %%A in ("!SERVICE_NAME!") do set "SERVICE_NAME=!SERVICE_NAME!"
        
        if not "!SERVICE_NAME!"=="" (
            echo Processing Service: !SERVICE_NAME!
            
            set "DEFAULT_VAL="
            for /f "tokens=2,*" %%V in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\!SERVICE_NAME!" /v Start 2^>nul ^| findstr /i "Start"') do (
                set "DEFAULT_VAL=%%W"
            )
            
            if defined DEFAULT_VAL (
                >> "%LOG_FILE%" echo [!SERVICE_NAME!]
                >> "%LOG_FILE%" echo Default = !DEFAULT_VAL!
                >> "%LOG_FILE%" echo Tweak = 4
                >> "%LOG_FILE%" echo.
                
                reg add "HKLM\SYSTEM\CurrentControlSet\Services\!SERVICE_NAME!" /v Start /t REG_DWORD /d 4 /f >nul 2>&1
                if !errorlevel! equ 0 (
                    echo   [OK] Start value changed to 4 ^(Default: !DEFAULT_VAL!^)
                ) else (
                    echo   [FAIL] Failed to update registry value
                )
            ) else (
                >> "%LOG_FILE%" echo [!SERVICE_NAME!]
                >> "%LOG_FILE%" echo Status = Service registry key not found ^(Skipped^)
                >> "%LOG_FILE%" echo.
                echo   [SKIP] Service registry key not found
            )
            
            :: Check and disable any active per-user service instances (_XXXXX)
            for /f "tokens=*" %%K in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services" 2^>nul ^| findstr /i /r /c:"Services\\\\!SERVICE_NAME!_[0-9a-fA-F]"') do (
                reg add "%%K" /v Start /t REG_DWORD /d 4 /f >nul 2>&1
                if !errorlevel! equ 0 (
                    echo   [OK] Instance: %%~nxK set to 4
                )
            )
        )
    )
    echo.
) else (
    echo [SKIP] File services.txt tidak ditemukan.
    echo.
)

:: 2. Process registry_tweaks.txt
if exist "%REG_FILE%" (
    echo [2/2] Memproses tweak registry dari registry_tweaks.txt...
    echo.
    >> "%LOG_FILE%" echo --------------------------------------------------
    >> "%LOG_FILE%" echo [2] REGISTRY TWEAKS
    >> "%LOG_FILE%" echo --------------------------------------------------
    >> "%LOG_FILE%" echo.
    
    for /f "usebackq eol=# eol=; tokens=1-5 delims=|" %%A in ("%REG_FILE%") do (
        set "R_KEY=%%A"
        set "R_VAL=%%B"
        set "R_TYPE=%%C"
        set "R_DATA=%%D"
        set "R_LABEL=%%E"
        if "!R_LABEL!"=="" set "R_LABEL=!R_VAL!"
        
        if not "!R_KEY!"=="" if not "!R_VAL!"=="" (
            echo Processing Registry: !R_LABEL!
            
            set "CURR_DATA="
            for /f "tokens=2,*" %%V in ('reg query "!R_KEY!" /v "!R_VAL!" 2^>nul ^| findstr /i "!R_VAL!"') do (
                set "CURR_DATA=%%W"
            )
            
            >> "%LOG_FILE%" echo [!R_LABEL!]
            if defined CURR_DATA (
                >> "%LOG_FILE%" echo Default = !CURR_DATA!
            ) else (
                >> "%LOG_FILE%" echo Default = Not Set
            )
            >> "%LOG_FILE%" echo Tweak = !R_DATA!
            >> "%LOG_FILE%" echo.
            
            reg add "!R_KEY!" /v "!R_VAL!" /t !R_TYPE! /d "!R_DATA!" /f >nul 2>&1
            if !errorlevel! equ 0 (
                if defined CURR_DATA (
                    echo   [OK] !R_LABEL! set to !R_DATA! ^(Default: !CURR_DATA!^)
                ) else (
                    echo   [OK] !R_LABEL! set to !R_DATA! ^(Default: Not Set^)
                )
            ) else (
                echo   [FAIL] Failed to update !R_LABEL!
            )
        )
    )
    echo.
) else (
    echo [SKIP] File registry_tweaks.txt tidak ditemukan.
    echo.
)

echo ==================================================
echo Proses tweak otomatis selesai. Log disimpan ke: tweak_log.txt
echo ==================================================
echo.
echo --------------------------------------------------
echo [ ! ] PANDUAN MANUAL ^& ADVANCED SERVICES TERSEDIA DI:
echo       panduan_manual.txt
echo --------------------------------------------------
echo File "panduan_manual.txt" telah dibuat untuk referensi Anda:
echo  1. Cara Membuat System Restore Point
echo  2. Panduan Advanced Services (Safe Boot & Take Ownership Registry)
echo  3. Panduan Pengaturan Task Scheduler & Startup Apps
echo  4. Panduan Group Policy Editor (gpedit.msc)
echo  5. Panduan Verifikasi Integritas File Sistem (DISM & SFC)
echo  6. Catatan Khusus Filter Drivers (fvevol, iorate, rdyboost, volsnap)
echo  7. Multi-Plane Overlay (MPO) Black Screen Fix (Alt+Tab Fix)
echo  8. Disable Automatic Driver Updates (SearchOrderConfig = 0)
echo  9. Privasi, Anti-Telemetri & Anti-Iklan Windows
echo.
echo ==================================================
echo [ ? ] VERIFIKASI INTEGRITAS FILE SISTEM ^(DISM ^& SFC^)
echo ==================================================
echo Sangat disarankan menjalankan verifikasi file sistem setelah tweak / update Windows.
echo.
set "RUN_CHECK="
set /p "RUN_CHECK=Jalankan DISM RestoreHealth ^& SFC Scannow sekarang? [Y/N] (Default: N): "
if /i "!RUN_CHECK!"=="Y" (
    echo.
    echo ==================================================
    echo [1/2] Menjalankan DISM /Online /Cleanup-Image /RestoreHealth...
    echo ==================================================
    DISM /Online /Cleanup-Image /RestoreHealth
    echo.
    echo ==================================================
    echo [2/2] Menjalankan sfc /scannow...
    echo ==================================================
    sfc /scannow
    echo.
    echo ==================================================
    echo [OK] Verifikasi sistem selesai. Silakan restart PC Anda.
    echo ==================================================
) else (
    echo.
    echo [INFO] Verifikasi sistem dilewati. Anda dapat membacanya nanti di "panduan_manual.txt".
    echo.
)
echo ==================================================
pause
