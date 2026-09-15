# Design Document: Windows Gaming & Performance Tweaks Integration (`TMTweak`)

## 1. Overview
This design document defines the architectural and functional integration of an extensive Windows Gaming & Performance Optimization suite into `TMTweak`.

### Key Adjustments based on User Feedback:
1. **Automation Boundary**:
   - `services.txt`: Contains services that are safely and automatically disabled (`Start = 4`).
   - `registry_tweaks.txt`: Contains data-driven registry optimizations (`REG_DWORD` and `REG_MULTI_SZ`).
   - **Class Driver Filters Automation Removed**: The automated cleanup of `LowerFilters` (rdyboost, fvevol) and `UpperFilters` (volsnap) in `{71a27cdd-812a-11d0-bec7-08002be2092f}` is removed from `Tweak.bat`. These drivers (`fvevol`, `iorate`, `rdyboost`, `volsnap`) are moved to the **Advanced Services (Manual / Safe Mode)** section because they impact vdisk compacting, BitLocker, and core storage stack functionality.
2. **Advanced Services & Safe Mode Manual Section**:
   - Includes Defender services (`MsSecCore`, `MsSecFlt`, `MsSecWfp`, `WdBoot`, `WdNisDrv`, `WdNisSvc`, `WinDefend`, etc.) and storage/filter drivers (`fvevol`, `iorate`, `rdyboost`, `volsnap`).
   - Step-by-step registry permission takeover guide and System Restore Point creation instructions are provided in the script notice and documentation.
3. **Interactive Verification**:
   - Post-tweak interactive prompt to run `DISM /Online /Cleanup-Image /RestoreHealth` and `sfc /scannow`.

---

## 2. Architecture & File Structure

```text
c:\Project GIT\TMTweak\
├── Tweak.bat               # Main Orchestrator Batch Script (2 automated stages: Services & Registry + Interactive DISM/SFC)
├── services.txt            # Safe-to-disable Windows services
├── registry_tweaks.txt     # Data-driven registry tweaks (Multimedia, Pagefile, QoS, Power Throttling, etc.)
├── tweak_log.txt          # Output execution log
└── docs\
    └── superpowers\
        ├── specs\
        │   └── 2026-09-15-windows-gaming-performance-tweaks-design.md
        └── plans\
            └── 2026-09-15-windows-gaming-performance-tweaks.md
```

---

## 3. Detailed Component Specifications

### 3.1. Services Configuration (`services.txt`)
Contains standard, safe-to-disable services (one per line). `fvevol`, `iorate`, `rdyboost`, and `volsnap` are excluded from this file and handled manually under Advanced Services.

Target List (50 services):
- `afunix`
- `bam`
- `bfs`
- `BcastDVRUserService`
- `bindflt`
- `bluetoothuserservice`
- `bthusb`
- `bttflt`
- `cdfs`
- `CDPSvc`
- `cimfs`
- `circlass`
- `cldflt`
- `clfs`
- `ch4iscsi`
- `cht4vbd`
- `dam`
- `diagsvc`
- `dsmsvc`
- `dot3svc`
- `dssvc`
- `dfsc`
- `DPS`
- `eaphost`
- `ebdrv`
- `fdc`
- `filecrypt`
- `filetrace`
- `flypdisk`
- `GameInputSvc`
- `lltdio`
- `lltsvc`
- `ndu`
- `NgcSvc`
- `NgcCtnrSvc`
- `pmem`
- `PRM`
- `PktMon`
- `psched`
- `routepolicy`
- `RmSvc`
- `scardsvr`
- `scfilter`
- `wanarp`
- `WdiSystemHost`
- `wbengine`
- `webthreatdefsvc`
- `webthreatdefusersvc`
- `WpnService`
- `WpnUserService`

---

### 3.2. Registry Tweaks Configuration (`registry_tweaks.txt`)
Format: `RootKey\SubKey|ValueName|Type|Data|Label`.

```ini
# Background Apps Tweaks
HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications|GlobalUserDisabled|REG_DWORD|1|BackgroundAccess_GlobalUserDisabled
HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search|BackgroundAppGlobalToggle|REG_DWORD|0|Search_BackgroundAppGlobalToggle
HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy|LetAppsRunInBackground|REG_DWORD|2|Policies_LetAppsRunInBackground

# Attachment Download Caution Tweak
HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments|SaveZoneInformation|REG_DWORD|1|Attachments_SaveZoneInformation

# Core Parking Tweaks
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583|Attributes|REG_DWORD|0|CoreParking_83_Attributes
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583|ValueMax|REG_DWORD|0|CoreParking_83_ValueMax
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584|Attributes|REG_DWORD|0|CoreParking_84_Attributes
HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584|ValueMax|REG_DWORD|0|CoreParking_84_ValueMax

# Performance & System Tweaks
HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|Win32PrioritySeparation|REG_DWORD|38|Win32PrioritySeparation
HKLM\System\CurrentControlSet\Control\Session Manager\kernel|GlobalTimerResolutionRequests|REG_DWORD|1|GlobalTimerResolutionRequests
HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System|EnableLUA|REG_DWORD|0|EnableLUA
HKLM\SYSTEM\CurrentControlSet\Control|SvcHostSplitThresholdInKB|REG_DWORD|67108864|SvcHostSplitThresholdInKB
HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|NonPagedPoolSize|REG_DWORD|1024|NonPagedPoolSize
HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|PagedPoolSize|REG_DWORD|1024|PagedPoolSize

# Multimedia & Network Optimization (Gaming & Responsiveness)
HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile|NetworkThrottlingIndex|REG_DWORD|ffffffff|NetworkThrottlingIndex
HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile|SystemResponsiveness|REG_DWORD|0|SystemResponsiveness

# Memory Management - Custom Paging File
HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|PagingFiles|REG_MULTI_SZ|c:\pagefile.sys 16 16384|PagingFiles

# Group Policy Equivalents (Network & Power)
HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched|NonBestEffortLimit|REG_DWORD|0|QoS_LimitReservableBandwidth_0
HKLM\SOFTWARE\Policies\Microsoft\Windows\Power\PowerThrottling|PowerThrottlingOff|REG_DWORD|1|PowerThrottlingOff
```

---

### 3.3. Advanced Services (Manual & Safe Mode Guide)

These services are **NOT** modified automatically by `Tweak.bat` and require manual user intervention or Safe Mode:

1. **Storage & Virtual Disk Related**:
   - `fvevol` (BitLocker driver / required for compact vdisk)
   - `iorate` (I/O rate filter / required for compact vdisk)
   - `rdyboost` (ReadyBoost driver / LowerFilters in Class `{71a27cdd-812a-11d0-bec7-08002be2092f}`)
   - `volsnap` (Volume Shadow Copy / UpperFilters in Class `{71a27cdd-812a-11d0-bec7-08002be2092f}`)

2. **Windows Defender & Security Core**:
   - `MsSecCore`, `MsSecFlt`, `MsSecWfp`, `WdBoot`, `WdNisDrv`, `WdNisSvc`, `WinDefend`, `MDCORESVC`, `wdfilter`, `wtd`, `wildsvc`.

3. **Manual Procedure (Take Ownership & Safe Boot)**:
   - Path: `HKLM\SYSTEM\CurrentControlSet\Services\<ServiceName>`
   - Permissions -> Advanced -> Change Owner to Local Administrator / Users -> Disable Inheritance -> Remove all inherited permissions -> Set `Start = 4`.

---

### 3.4. Batch Script Flow (`Tweak.bat`)

1. **Admin Check**: Exits if not elevated.
2. **Stage 1**: Process `services.txt` -> sets `Start = 4` and logs default value to `tweak_log.txt`. Dynamically disables per-user service instances if present (`webthreatdefusersvc_*`, `WpnUserService_*`).
3. **Stage 2**: Process `registry_tweaks.txt` -> supports `REG_MULTI_SZ` strings with spaces, `REG_DWORD` hex/decimal values, and logs to `tweak_log.txt`.
4. **Display**: Shows formatted summary of Advanced Services (Safe Boot / Manual Registry changes) and Restore Point instructions.
5. **Stage 3 (Interactive)**: Prompts user to run `DISM /Online /Cleanup-Image /RestoreHealth` and `sfc /scannow`.
