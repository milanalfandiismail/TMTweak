# Design Document: Windows Services Batch Tweaker (`Tweak.bat`)

## Overview
A pure Windows Batch script (`Tweak.bat`) and external service configuration file (`services.txt`) to disable a specified list of Windows services by setting their registry `Start` value in `HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\<ServiceName>` to `4` (`REG_DWORD`). The script logs the original default value and the modified value to a log file (`tweak_log.txt`), and displays a list of Security/Defender services that should be manually disabled in Safe Mode.

## System Architecture & Components

### 1. External Configuration (`services.txt`)
Contains line-delimited list of Windows service registry names to disable.
Users can easily add or remove service names (one per line) using Notepad.

Default contents include 42 services:
`afunix`, `bam`, `bfs`, `BcastDVRUserService`, `bindflt`, `bluetoothuserservice`, `bthusb`, `bttflt`, `cdfs`, `CDPSvc`, `cimfs`, `circlass`, `cldflt`, `clfs`, `ch4iscsi`, `cht4vbd`, `dam`, `diagsvc`, `dsmsvc`, `dot3svc`, `dssvc`, `dfsc`, `eaphost`, `ebdrv`, `fdc`, `filecrypt`, `filetrace`, `flypdisk`, `GameInputSvc`, `lltdio`, `lltsvc`, `ndu`, `pmem`, `PRM`, `PktMon`, `psched`, `routepolicy`, `scardsvr`, `scfilter`, `wanarp`, `wbengine`, `webthreatdefsvc`.

### 2. Excluded / Safe Mode Services (Information Only)
The following 11 services are **NOT** modified by the script, but are presented in an informational notice at the end of execution:
`MsSecCore`, `MDCORESVC`, `wdboot`, `wdfilter`, `wdnisdrv`, `wdnissvc`, `wtd`, `windefend`, `wildsvc`, `wpnservice`, `wpnuserservice`.

### 3. Log File Format (`tweak_log.txt`)
When a service key exists and has a `Start` value:
```text
[ServiceName]
Default = 3
Tweak = 4
```
If a service key or `Start` value does not exist:
```text
[ServiceName]
Status = Service registry key not found (Skipped)
```

## Technical Implementation Details

1. **Admin Rights Check**:
   - Uses `net session >nul 2>&1` to check for elevated privileges.
   - Prompts the user and exits if not running as Administrator.

2. **Reading `services.txt`**:
   - Uses `FOR /F "usebackq eol=; tokens=*" %%S IN ("services.txt") DO (...)` to iterate line-by-line, skipping empty lines and comments (starting with `;`).
   - If `services.txt` does not exist, prompts error and aborts.

3. **Registry Value Extraction**:
   - Queries `HKLM\SYSTEM\CurrentControlSet\Services\%%S` for value `Start`.
   - Uses `FOR /F` loop to parse `REG_DWORD` output (e.g. `0x3`).
   - Evaluates `0x3` to integer `3` using `set /a` for clean logging format (`Default = 3`).

4. **Registry Value Modification**:
   - Executes `reg add "HKLM\SYSTEM\CurrentControlSet\Services\%%S" /v Start /t REG_DWORD /d 4 /f` to set `Start` value to `4`.

5. **Safe Mode Summary Display**:
   - Displays formatted colored/clear ASCII warning box informing the user to disable Defender/Security services in Safe Mode.

## Verification Plan

1. **Syntax & Local Test**:
   - Test running `Tweak.bat` with `services.txt` on test services to ensure `tweak_log.txt` captures `Default` integer value and sets `Tweak = 4`.
2. **Log Verification**:
   - Verify `tweak_log.txt` structure meets user requirements.

