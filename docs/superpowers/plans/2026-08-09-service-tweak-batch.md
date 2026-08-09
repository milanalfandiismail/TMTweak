# Windows Services Batch Tweaker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a pure Windows Batch script (`Tweak.bat`) and external service configuration file (`services.txt`) to set `Start = 4` (Disabled) for specified services, log default and new values to `tweak_log.txt`, and display a Safe Mode notification for Security/Defender services.

**Architecture:** A standalone Batch script reads service names line-by-line from `services.txt`, queries registry `HKLM\SYSTEM\CurrentControlSet\Services\<ServiceName>` for existing `Start` value, records hex-to-integer default value into `tweak_log.txt`, updates the registry value to `4`, and prints safe mode instructions upon completion.

**Tech Stack:** Windows Batch script (`.bat`), `reg.exe` (`reg query`, `reg add`), plain text (`services.txt`, `tweak_log.txt`).

## Global Constraints

- Must run as Administrator.
- Pure Batch script (`.bat`), no external binary dependencies or PowerShell required.
- Log format must match:
  ```text
  [ServiceName]
  Default = 3
  Tweak = 4
  ```

---

### Task 1: Create `services.txt` configuration file

**Files:**
- Create: `services.txt`

**Interfaces:**
- Produces: Line-delimited service list used by `Tweak.bat`.

- [ ] **Step 1: Write `services.txt` file with 42 target services**

```text
afunix
bam
bfs
BcastDVRUserService
bindflt
bluetoothuserservice
bthusb
bttflt
cdfs
CDPSvc
cimfs
circlass
cldflt
clfs
ch4iscsi
cht4vbd
dam
diagsvc
dsmsvc
dot3svc
dssvc
dfsc
eaphost
ebdrv
fdc
filecrypt
filetrace
flypdisk
GameInputSvc
lltdio
lltsvc
ndu
pmem
PRM
PktMon
psched
routepolicy
scardsvr
scfilter
wanarp
wbengine
webthreatdefsvc
```

- [ ] **Step 2: Commit `services.txt`**

---

### Task 2: Implement `Tweak.bat` script

**Files:**
- Create: `Tweak.bat`

**Interfaces:**
- Consumes: `services.txt`
- Produces: `tweak_log.txt` and registry changes under `HKLM\SYSTEM\CurrentControlSet\Services\`

- [ ] **Step 1: Write `Tweak.bat` script**

```bat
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
            echo [!SERVICE_NAME!]>> "%LOG_FILE%"
            echo Default = !DEFAULT_VAL!>> "%LOG_FILE%"
            echo Tweak = 4>> "%LOG_FILE%"
            echo.>> "%LOG_FILE%"
            
            :: Set Start = 4 (Disabled)
            reg add "HKLM\SYSTEM\CurrentControlSet\Services\!SERVICE_NAME!" /v Start /t REG_DWORD /d 4 /f >nul 2>&1
            if !errorlevel! equ 0 (
                echo   [OK] Start value changed to 4 ^(Default: !DEFAULT_VAL!^)
            ) else (
                echo   [FAIL] Failed to update registry value
            )
        ) else (
            :: Service key or Start value not found
            echo [!SERVICE_NAME!]>> "%LOG_FILE%"
            echo Status = Service registry key not found ^(Skipped^)>> "%LOG_FILE%"
            echo.>> "%LOG_FILE%"
            echo   [SKIP] Service registry key not found
        )
    )
)

echo.
echo ==================================================
echo Proses tweak selesai! Log disimpan ke: tweak_log.txt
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
```

- [ ] **Step 2: Commit `Tweak.bat`**

---

### Task 3: Verification & Test Execution

- [ ] **Step 1: Test `services.txt` reading logic and batch execution**
Verify syntax of `Tweak.bat` and `services.txt`.
