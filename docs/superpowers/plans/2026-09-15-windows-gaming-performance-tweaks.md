# Windows Gaming & Performance Tweaks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Integrate a comprehensive suite of Windows gaming and performance optimization tweaks into `TMTweak`, including multimedia/network throttling fixes, custom pagefile setup, group policy registry equivalents, 50 automated services management with per-user dynamic discovery, manual safe-mode/advanced services guidance (including `fvevol`, `iorate`, `rdyboost`, `volsnap`, and Defender services), removal of automated class filter modifications from batch, and interactive DISM/SFC system verification.

**Architecture:** Data-driven orchestrator architecture where `Tweak.bat` parses line-by-line configuration from `services.txt` and pipe-delimited records from `registry_tweaks.txt`. Automated class filter driver modification is removed from `.bat` and documented for manual tweaking. Enhanced to handle `REG_MULTI_SZ` strings with spaces, large hex DWORD values, per-user service instances (`_XXXXX`), and interactive post-tweak system maintenance.

**Tech Stack:** Windows Batch Scripting (`.bat`), Windows Registry (`reg.exe`), Windows Services (`sc.exe` / registry), Windows System File Tools (`DISM.exe`, `sfc.exe`).

**Spec:** `docs/superpowers/specs/2026-09-15-windows-gaming-performance-tweaks-design.md`

## Global Constraints

- Pure Windows Batch compatibility (Windows 10 / Windows 11 / Windows Server).
- Preserves existing error handling, administrator privilege checks, and `tweak_log.txt` structured logging.
- Multi-string values (`REG_MULTI_SZ`) like `c:\pagefile.sys 16 16384` and spaces must be preserved and parsed without corruption.
- `fvevol`, `iorate`, `rdyboost`, and `volsnap` are removed from automated scripts and managed under Advanced Services (Manual).
- Automated Class Driver Filters section in `Tweak.bat` is removed.

---

### Task 1: Update `services.txt` (Excluding Advanced Manual Services)

**Files:**
- Modify: `services.txt`

**Interfaces:**
- Consumes: Target 50 safe-to-disable services (excluding `fvevol`, `iorate`, `rdyboost`, `volsnap`).
- Produces: Clean list for `Tweak.bat` automated disabling.

- [ ] **Step 1: Write `services.txt` content**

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
DPS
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
NgcSvc
NgcCtnrSvc
pmem
PRM
PktMon
psched
routepolicy
RmSvc
scardsvr
scfilter
wanarp
WdiSystemHost
wbengine
webthreatdefsvc
webthreatdefusersvc
WpnService
WpnUserService
```

- [ ] **Step 2: Verify `services.txt` content**

Ensure all 50 services are present and no advanced filter drivers (`fvevol`, `iorate`, `rdyboost`, `volsnap`) remain in `services.txt`.

---

### Task 2: Update `registry_tweaks.txt`

**Files:**
- Modify: `registry_tweaks.txt`

**Interfaces:**
- Consumes: Specifications for Multimedia SystemProfile, Pagefile, QoS Psched, PowerThrottling.
- Produces: Pipe-delimited records: `Key|ValueName|Type|Data|Label`.

- [ ] **Step 1: Write `registry_tweaks.txt`**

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

### Task 3: Refactor `Tweak.bat` (Remove Automated Filters, Add Multi-Type Registry, Advanced Manual Notice, and DISM/SFC Prompt)

**Files:**
- Modify: `Tweak.bat`

**Interfaces:**
- Consumes: `services.txt`, `registry_tweaks.txt`.
- Produces: Streamlined 2-stage execution (`[1/2] Services`, `[2/2] Registry`), advanced notice, and interactive system check.

- [ ] **Step 1: Refactor `Tweak.bat`**

1. Remove the automated `[3/3] Class Driver Filters` block.
2. Update step labels to `[1/2]` and `[2/2]`.
3. Enhance `reg query` parser for `REG_MULTI_SZ` / strings with spaces and `REG_DWORD`.
4. Add per-user service instance detection and disabling (`_XXXXX`).
5. Update Advanced Services Notice to detail:
   - Storage/vdisk drivers: `fvevol`, `iorate`, `rdyboost`, `volsnap` (manual registry note).
   - Defender services: `MsSecCore`, `MsSecFlt`, `MsSecWfp`, `WdBoot`, `WdNisDrv`, `WdNisSvc`, `WinDefend`, `MDCORESVC`, `wdfilter`, `wtd`, `wildsvc`.
   - Safe Mode takeover instructions and System Restore Point creation steps.
6. Add interactive DISM & SFC Scannow prompt.

---

### Task 4: Verification & Log Validation

**Files:**
- Read: `Tweak.bat`, `services.txt`, `registry_tweaks.txt`, `tweak_log.txt`

- [ ] **Step 1: Check batch script syntax and execution flow**
- [ ] **Step 2: Confirm clean logging format in `tweak_log.txt`**
