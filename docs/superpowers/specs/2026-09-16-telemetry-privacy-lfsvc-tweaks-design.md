# Design Document: Windows Telemetry, Privacy & Geolocation Tweaks (`TMTweak`)

## 1. Overview
This design document defines the addition of telemetry, privacy, advertising ID, and geolocation optimization tweaks to the `TMTweak` codebase.

---

## 2. Components to Modify

### 2.1. Services Configuration (`services.txt`)
- Add `lfsvc` (Geolocation Service) to `services.txt` for automatic disabling (`Start = 4`).
- Total target services increases from 50 to 51.

### 2.2. Registry Tweaks Configuration (`registry_tweaks.txt`)
Add 5 new privacy and telemetry tweaks:
1. **Disable Windows Telemetry & Diagnostic Data**:
   - `HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection|AllowTelemetry|REG_DWORD|0|Disable_AllowTelemetry`
2. **Disable Bing Web Results in Start Menu Search**:
   - `HKCU\Software\Policies\Microsoft\Windows\Explorer|DisableSearchBoxSuggestions|REG_DWORD|1|Disable_SearchBoxSuggestions_BingSearch`
3. **Disable Personalized Ads & Advertising ID**:
   - `HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo|Enabled|REG_DWORD|0|Disable_AdvertisingInfo_PersonalizedAds`
4. **Disable Activity History Tracking**:
   - `HKLM\SOFTWARE\Policies\Microsoft\Windows\System|PublishUserActivities|REG_DWORD|0|Disable_PublishUserActivities`
5. **Remove Lock Screen Tips and Ads**:
   - `HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-338387Enabled|REG_DWORD|0|Disable_LockScreen_TipsAndAds`

### 2.3. Documentation Updates
- Update `panduan_manual.txt` with a new section: **Privasi, Telemetri & Anti-Iklan Windows**.
- Update `README.md` table and service count (51 services).

---

## 3. Verification Plan
- Verify parsing of `services.txt` and `registry_tweaks.txt`.
- Validate that `Tweak.bat` logs and applies new entries without syntax errors.
