# Design Document: Data-Driven Windows Registry & Service Tweaker (`Tweak.bat`)

## Overview
Re-architects `TMTweak` into a Data-Driven framework. Services to disable are stored line-by-line in `services.txt`, and standard registry tweaks are stored line-by-line in `registry_tweaks.txt` (`Key|ValueName|Type|Data`). `Tweak.bat` dynamically parses both configuration files, executes specialized multi-string filter driver cleanups (`LowerFilters` & `UpperFilters`), logs default and updated values into `tweak_log.txt`, and displays post-tweak system repair recommendations.

## System Architecture & File Structure

```text
c:\Project GIT\TMTweak\
├── Tweak.bat               # Main Orchestrator Batch Script
├── services.txt            # List of Windows services to set Start = 4
├── registry_tweaks.txt     # Data-driven registry tweaks (Pipe-delimited)
└── tweak_log.txt          # Output execution log
```

### 1. Services Configuration (`services.txt`)
Contains 46 target services to disable (`Start = 4`):
`afunix`, `bam`, `bfs`, `BcastDVRUserService`, `bindflt`, `bluetoothuserservice`, `bthusb`, `bttflt`, `cdfs`, `CDPSvc`, `cimfs`, `circlass`, `cldflt`, `clfs`, `ch4iscsi`, `cht4vbd`, `dam`, `diagsvc`, `dsmsvc`, `dot3svc`, `dssvc`, `dfsc`, `eaphost`, `ebdrv`, `fdc`, `filecrypt`, `filetrace`, `flypdisk`, `GameInputSvc`, `lltdio`, `lltsvc`, `ndu`, `pmem`, `PRM`, `PktMon`, `psched`, `routepolicy`, `scardsvr`, `scfilter`, `wanarp`, `wbengine`, `webthreatdefsvc`, `rdyboost`, `fvevol`, `iorate`, `volsnap`.

### 2. Registry Tweaks Configuration (`registry_tweaks.txt`)
Uses pipe-delimited format: `RootKey\SubKey|ValueName|Type|Data`. Lines starting with `#` or `;` are ignored as comments.

Entries include:
- **Background Apps**:
  - `HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications|GlobalUserDisabled|REG_DWORD|1`
  - `HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search|BackgroundAppGlobalToggle|REG_DWORD|0`
  - `HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy|LetAppsRunInBackground|REG_DWORD|2`
- **Attachment Warning**:
  - `HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments|SaveZoneInformation|REG_DWORD|1`
- **Core Parking**:
  - `HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583|Attributes|REG_DWORD|0`
  - `HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583|ValueMax|REG_DWORD|0`
  - `HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584|Attributes|REG_DWORD|0`
  - `HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584|ValueMax|REG_DWORD|0`
- **Performance & System**:
  - `HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|Win32PrioritySeparation|REG_DWORD|38`
  - `HKLM\System\CurrentControlSet\Control\Session Manager\kernel|GlobalTimerResolutionRequests|REG_DWORD|1`
  - `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System|EnableLUA|REG_DWORD|0`
  - `HKLM\SYSTEM\CurrentControlSet\Control|SvcHostSplitThresholdInKB|REG_DWORD|67108864`
  - `HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|NonPagedPoolSize|REG_DWORD|1024`
  - `HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|PagedPoolSize|REG_DWORD|1024`

### 3. Class Driver Filters Advanced Tweaks (`{71a27cdd-812a-11d0-bec7-08002be2092f}`)
Handled in `Tweak.bat` code for string manipulation:
- **LowerFilters**: Strips `rdyboost` and `fvevol`.
- **UpperFilters**: Strips `volsnap`.

### 4. Post-Tweak Notice
Console display at completion:
```text
==================================================
[ + ] REKOMENDASI SETELAH TWEAK & UPDATE WINDOWS
Jalankan perintah berikut pada CMD (Administrator) setelah selesai tweak / Update Windows:
 1. DISM /Online /Cleanup-Image /RestoreHealth
 2. sfc /scannow
 3. Restart PC
==================================================
```

## Verification Plan
1. Test parsing `registry_tweaks.txt` and `services.txt`.
2. Test registry modifications and `tweak_log.txt` output.
