# Data-Driven TMTweak Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Re-architect `TMTweak` into a data-driven system with `services.txt` and `registry_tweaks.txt`, implementing all requested service, registry, filter driver, and post-tweak notice features.

**Architecture:** `Tweak.bat` reads service names from `services.txt` and pipe-delimited registry entries from `registry_tweaks.txt`, performs Class Filter driver string cleanups (`LowerFilters`/`UpperFilters`), logs default and new values to `tweak_log.txt`, and displays post-tweak system repair recommendations.

**Tech Stack:** Windows Batch (`.bat`), `services.txt`, `registry_tweaks.txt`, `tweak_log.txt`.

## Global Constraints

- Must run as Administrator.
- Pure Batch script (`.bat`), no external binary dependencies or PowerShell required.

---

### Task 1: Update `services.txt` with new service entries

**Files:**
- Modify: `services.txt`

- [ ] **Step 1: Append `rdyboost`, `fvevol`, `iorate`, and `volsnap` to `services.txt`**
- [ ] **Step 2: Commit `services.txt`**

---

### Task 2: Create `registry_tweaks.txt` configuration file

**Files:**
- Create: `registry_tweaks.txt`

- [ ] **Step 1: Write `registry_tweaks.txt` with all requested registry tweaks**

```text
# Background Apps Tweaks
HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications|GlobalUserDisabled|REG_DWORD|1
HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search|BackgroundAppGlobalToggle|REG_DWORD|0
HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy|LetAppsRunInBackground|REG_DWORD|2

# Attachment Download Caution Tweak
HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments|SaveZoneInformation|REG_DWORD|1

# Core Parking Tweaks
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583|Attributes|REG_DWORD|0
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583|ValueMax|REG_DWORD|0
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584|Attributes|REG_DWORD|0
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584|ValueMax|REG_DWORD|0

# Performance & System Tweaks
HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|Win32PrioritySeparation|REG_DWORD|38
HKLM\System\CurrentControlSet\Control\Session Manager\kernel|GlobalTimerResolutionRequests|REG_DWORD|1
HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System|EnableLUA|REG_DWORD|0
HKLM\SYSTEM\CurrentControlSet\Control|SvcHostSplitThresholdInKB|REG_DWORD|67108864
HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|NonPagedPoolSize|REG_DWORD|1024
HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|PagedPoolSize|REG_DWORD|1024
```

- [ ] **Step 2: Commit `registry_tweaks.txt`**

---

### Task 3: Refactor `Tweak.bat` to support Data-Driven Registry Tweaks & Advanced Filters

**Files:**
- Modify: `Tweak.bat`

- [ ] **Step 1: Write updated `Tweak.bat` with `registry_tweaks.txt` parser, Class Filters cleanup, and post-tweak notice**

```bat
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
    echo [1/3] Memproses service dari services.txt...
    echo.
    for /f "usebackq eol=; tokens=*" %%S in ("%SERVICE_FILE%") do (
        set "SERVICE_NAME=%%S"
        for /f "tokens=*" %%A in ("!SERVICE_NAME!") do set "SERVICE_NAME=%%A"
        
        if not "!SERVICE_NAME!"=="" (
            echo Processing Service: !SERVICE_NAME!
            
            set "DEFAULT_VAL="
            for /f "tokens=3" %%V in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\!SERVICE_NAME!" /v Start 2^>nul ^| findstr /i "Start"') do (
                set "HEX_VAL=%%V"
                set /a "DEFAULT_VAL=!HEX_VAL!" 2>nul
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
        )
    )
    echo.
) else (
    echo [SKIP] File services.txt tidak ditemukan.
    echo.
)

:: 2. Process registry_tweaks.txt
if exist "%REG_FILE%" (
    echo [2/3] Memproses tweak registry dari registry_tweaks.txt...
    echo.
    for /f "usebackq eol=# eol=; tokens=1-4 delims=|" %%A in ("%REG_FILE%") do (
        set "R_KEY=%%A"
        set "R_VAL=%%B"
        set "R_TYPE=%%C"
        set "R_DATA=%%D"
        
        if not "!R_KEY!"=="" if not "!R_VAL!"=="" (
            echo Processing Registry: !R_VAL!
            
            set "CURR_DATA="
            for /f "tokens=3" %%V in ('reg query "!R_KEY!" /v "!R_VAL!" 2^>nul ^| findstr /i "!R_VAL!"') do (
                set "HEX_V=%%V"
                set /a "CURR_DATA=!HEX_V!" 2>nul
            )
            
            >> "%LOG_FILE%" echo [!R_VAL!]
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
                    echo   [OK] !R_VAL! set to !R_DATA! ^(Default: !CURR_DATA!^)
                ) else (
                    echo   [OK] !R_VAL! set to !R_DATA! ^(Default: Not Set^)
                )
            ) else (
                echo   [FAIL] Failed to update !R_VAL!
            )
        )
    )
    echo.
) else (
    echo [SKIP] File registry_tweaks.txt tidak ditemukan.
    echo.
)

:: 3. Process Advanced Class Driver Filters
echo [3/3] Memproses Advanced Class Driver Filters...
echo.
set "CLASS_KEY=HKLM\SYSTEM\CurrentControlSet\Control\Class\{71a27cdd-812a-11d0-bec7-08002be2092f}"

:: Clean LowerFilters (rdyboost & fvevol)
set "OLD_LF="
for /f "tokens=3*" %%A in ('reg query "%CLASS_KEY%" /v LowerFilters 2^>nul ^| findstr /i "LowerFilters"') do (
    set "OLD_LF=%%B"
)

if defined OLD_LF (
    set "NEW_LF=!OLD_LF!"
    set "NEW_LF=!NEW_LF:\0rdyboost=!"
    set "NEW_LF=!NEW_LF:rdyboost\0=!"
    set "NEW_LF=!NEW_LF:rdyboost=!"
    set "NEW_LF=!NEW_LF:\0fvevol=!"
    set "NEW_LF=!NEW_LF:fvevol\0=!"
    set "NEW_LF=!NEW_LF:fvevol=!"
    
    if not "!OLD_LF!"=="!NEW_LF!" (
        >> "%LOG_FILE%" echo [Class\{71a27cdd-812a-11d0-bec7-08002be2092f}\LowerFilters]
        >> "%LOG_FILE%" echo Default = !OLD_LF!
        >> "%LOG_FILE%" echo Tweak = !NEW_LF!
        >> "%LOG_FILE%" echo.
        
        if "!NEW_LF!"=="" (
            reg delete "%CLASS_KEY%" /v LowerFilters /f >nul 2>&1
        ) else (
            reg add "%CLASS_KEY%" /v LowerFilters /t REG_MULTI_SZ /d "!NEW_LF!" /f >nul 2>&1
        )
        echo   [OK] LowerFilters cleaned: !NEW_LF! ^(Default: !OLD_LF!^)
    ) else (
        >> "%LOG_FILE%" echo [Class\{71a27cdd-812a-11d0-bec7-08002be2092f}\LowerFilters]
        >> "%LOG_FILE%" echo Status = Already clean ^(fvevol ^& rdyboost not present^)
        >> "%LOG_FILE%" echo.
        echo   [SKIP] LowerFilters already clean
    )
)

:: Clean UpperFilters (volsnap)
set "OLD_UF="
for /f "tokens=3*" %%A in ('reg query "%CLASS_KEY%" /v UpperFilters 2^>nul ^| findstr /i "UpperFilters"') do (
    set "OLD_UF=%%B"
)

if defined OLD_UF (
    set "NEW_UF=!OLD_UF!"
    set "NEW_UF=!NEW_UF:\0volsnap=!"
    set "NEW_UF=!NEW_UF:volsnap\0=!"
    set "NEW_UF=!NEW_UF:volsnap=!"
    
    if not "!OLD_UF!"=="!NEW_UF!" (
        >> "%LOG_FILE%" echo [Class\{71a27cdd-812a-11d0-bec7-08002be2092f}\UpperFilters]
        >> "%LOG_FILE%" echo Default = !OLD_UF!
        >> "%LOG_FILE%" echo Tweak = !NEW_UF!
        >> "%LOG_FILE%" echo.
        
        if "!NEW_UF!"=="" (
            reg delete "%CLASS_KEY%" /v UpperFilters /f >nul 2>&1
        ) else (
            reg add "%CLASS_KEY%" /v UpperFilters /t REG_MULTI_SZ /d "!NEW_UF!" /f >nul 2>&1
        )
        echo   [OK] UpperFilters cleaned: !NEW_UF! ^(Default: !OLD_UF!^)
    ) else (
        >> "%LOG_FILE%" echo [Class\{71a27cdd-812a-11d0-bec7-08002be2092f}\UpperFilters]
        >> "%LOG_FILE%" echo Status = Already clean ^(volsnap not present^)
        >> "%LOG_FILE%" echo.
        echo   [SKIP] UpperFilters already clean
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
echo.
echo ==================================================
echo [ + ] REKOMENDASI SETELAH TWEAK ^& UPDATE WINDOWS
echo Jalankan perintah berikut pada CMD ^(Administrator^) setelah selesai tweak / Update Windows:
echo  1. DISM /Online /Cleanup-Image /RestoreHealth
echo  2. sfc /scannow
echo  3. Restart PC
echo ==================================================
echo.
pause
```

- [ ] **Step 2: Commit `Tweak.bat`**

---

### Task 4: Verification & Execution Test

- [ ] **Step 1: Run `cmd /c "Tweak.bat"` and verify output & `tweak_log.txt`**
