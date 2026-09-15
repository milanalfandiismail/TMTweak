# 🚀 TMTweak - Windows Gaming & Performance Optimizer

[![Windows Support](https://img.shields.io/badge/Windows-10%20%7C%2011%20%7C%20Server-0078D6?logo=windows&logoColor=white)](https://microsoft.com/windows)
[![Architecture](https://img.shields.io/badge/Architecture-Data--Driven-brightgreen)]()
[![Type](https://img.shields.io/badge/Language-Batch%20%7C%20Registry-orange)]()
[![License](https://img.shields.io/badge/License-MIT-blue.svg)]()

**TMTweak** adalah paket automasi dan panduan optimasi Windows berorientasi data (*data-driven*) yang dirancang khusus untuk meningkatkan performa gaming kompetitif, responsivitas sistem, latensi rendah, privasi maksimal, serta kompatibilitas lingkungan *diskless* & *virtual disk (vdisk)*.

---

## 📌 Daftar Isi
- [Fitur Utama](#-fitur-utama)
- [Struktur Repositori](#-struktur-repositori)
- [Daftar Tweak yang Diterapkan](#-daftar-tweak-yang-diterapkan)
  - [1. Optimasi Registry Otomatis](#1-optimasi-registry-otomatis)
  - [2. Optimasi Services Otomatis](#2-optimasi-services-otomatis)
  - [3. Advanced Services (Manual / Safe Boot)](#3-advanced-services-manual--safe-boot)
- [Petunjuk Penggunaan](#-petunjuk-penggunaan)
  - [Langkah 1: Buat System Restore Point](#langkah-1-buat-system-restore-point-sangat-disarankan)
  - [Langkah 2: Jalankan Tweak.bat](#langkah-2-jalankan-tweakbat)
  - [Langkah 3: Verifikasi Integritas File Sistem](#langkah-3-verifikasi-integritas-file-sistem)
  - [Langkah 4: Restart PC](#langkah-4-restart-pc)
- [Panduan Manual Advanced Services & Safe Boot](#-panduan-manual-advanced-services--safe-boot)
- [Kustomisasi Tweak Sendiri](#-kustomisasi-tweak-sendiri)
- [Disclaimer](#-disclaimer)

---

## ✨ Fitur Utama

- ⚡ **Data-Driven Architecture**: Skrip `Tweak.bat` tidak bersifat *hardcoded*. Semua daftar service dan tweak registry disimpan di file konfigurasi terpisah (`services.txt` dan `registry_tweaks.txt`).
- 🛡️ **51 Safe Windows Services**: Menonaktifkan background services, telemetri, geolokasi (`lfsvc`), dan logging diagnosa tanpa merusak fungsionalitas inti Windows.
- 🔄 **Per-User Service Dynamic Disabling**: Otomatis mendeteksi dan menonaktifkan instance user service aktif dengan akhiran acak (misal `webthreatdefusersvc_XXXXX`, `WpnUserService_XXXXX`).
- 🎮 **Multimedia & Latency Tuning**: Mengatur `NetworkThrottlingIndex` ke `ffffffff` dan `SystemResponsiveness` ke `0` untuk prioritas paket data game maksimum.
- 💾 **Custom Multi-String Pagefile**: Mengonfigurasi `PagingFiles` (`c:\pagefile.sys 16 16384`) bertipe `REG_MULTI_SZ`.
- 🖥️ **Multi-Plane Overlay (MPO) Fix**: Mengatasi bug layar hitam (*black screen*), stuttering, atau crash saat Alt+Tab pada game dengan custom aspect ratio (seperti 4:3 *stretched*).
- 🚫 **Driver Update Overwrite Blocker**: Mencegah Windows Update menimpa driver GPU atau chipset kustom Anda secara sepihak.
- 🔒 **Privasi & Anti-Telemetri Penuh**: Menonaktifkan pelacakan aktivitas (*Activity History*), telemetri data Microsoft, pencarian web Bing di Start Menu, ID iklan, dan iklan/tips Lock Screen.
- 📝 **Automatic Logging**: Setiap nilai default sebelum tweak dicatat ke dalam `tweak_log.txt` untuk audit/kemudahan rollback.
- 🩺 **Interactive DISM & SFC Integration**: Opsi interaktif langsung untuk memeriksa dan memperbaiki integritas file sistem Windows pasca-tweak.
- 💿 **Unattended Setup Support**: Disertai template `autounattend.xml` untuk integrasi langsung ke installer ISO kustom Windows.

---

## 📁 Struktur Repositori

```text
c:\Project GIT\TMTweak\
├── Tweak.bat               # Skrip orchestrator utama (Run as Administrator)
├── services.txt            # Daftar service Windows yang dinonaktifkan otomatis (Start = 4)
├── registry_tweaks.txt     # Daftar konfigurasi registry (Pipe-delimited format)
├── panduan_manual.txt      # Panduan lengkap offline (Restore Point, Safe Boot, gpedit, dll.)
├── autounattend.xml        # Template konfigurasi instalasi unattended ISO Windows
├── tweak_log.txt          # Output log eksekusi (dibuat otomatis saat Tweak.bat dijalankan)
└── docs\
    └── superpowers\
        ├── specs\          # Dokumen spesifikasi desain teknis
        └── plans\          # Rencana langkah implementasi
```

---

## ⚙️ Daftar Tweak yang Diterapkan

### 1. Optimasi Registry Otomatis (`registry_tweaks.txt`)

| Komponen | Path Registry | Value Name | Type | Value | Tujuan |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Network Throttling** | `HKLM\...\Multimedia\SystemProfile` | `NetworkThrottlingIndex` | `REG_DWORD` | `ffffffff` | Menonaktifkan pembatasan bandwidth jaringan |
| **System Responsiveness**| `HKLM\...\Multimedia\SystemProfile` | `SystemResponsiveness` | `REG_DWORD` | `0` | Memberikan 100% prioritas CPU ke game |
| **Custom Pagefile** | `HKLM\...\Memory Management` | `PagingFiles` | `REG_MULTI_SZ` | `c:\pagefile.sys 16 16384` | Menetapkan ukuran virtual memory optimal |
| **QoS Bandwidth Limit** | `HKLM\Policies\...\Psched` | `NonBestEffortLimit` | `REG_DWORD` | `0` | Menghapus reservasi bandwidth 20% Windows |
| **Power Throttling** | `HKLM\Policies\...\PowerThrottling` | `PowerThrottlingOff` | `REG_DWORD` | `1` | Mencegah CPU throttling pada aplikasi aktif |
| **MPO Fix** | `HKLM\SOFTWARE\Microsoft\Windows\Dwm` | `OverlayTestMode` | `REG_DWORD` | `5` | Memperbaiki black screen saat Alt+Tab |
| **Driver Searching** | `HKLM\...\DriverSearching` | `SearchOrderConfig` | `REG_DWORD` | `0` | Mencegah Windows Update menimpa driver GPU |
| **Windows Telemetry** | `HKLM\Policies\...\DataCollection` | `AllowTelemetry` | `REG_DWORD` | `0` | Mematikan pengiriman data telemetri ke Microsoft |
| **Bing Start Search** | `HKCU\Software\Policies\...\Explorer` | `DisableSearchBoxSuggestions` | `REG_DWORD` | `1` | Mematikan hasil web Bing di pencarian Start Menu |
| **Personalized Ads** | `HKCU\...\AdvertisingInfo` | `Enabled` | `REG_DWORD` | `0` | Mematikan ID iklan & pelacakan iklan tertarget |
| **Activity History** | `HKLM\Policies\...\System` | `PublishUserActivities` | `REG_DWORD` | `0` | Menghentikan pelacakan riwayat aktivitas user |
| **Lock Screen Ads** | `HKCU\...\ContentDeliveryManager` | `SubscribedContent-338387Enabled` | `REG_DWORD` | `0` | Menghilangkan tips, fakta, dan promosi Lock Screen |
| **Core Parking** | `HKLM\...\PowerSettings\...` | `Attributes` & `ValueMax` | `REG_DWORD` | `0` | Membuka kunci seluruh core CPU |
| **Win32 Priority** | `HKLM\...\PriorityControl` | `Win32PrioritySeparation` | `REG_DWORD` | `38` | Menyesuaikan alokasi quantum foreground |
| **Global Timer** | `HKLM\...\Session Manager\kernel` | `GlobalTimerResolutionRequests` | `REG_DWORD` | `1` | Memaksa timer resolution presisi tinggi |
| **Background Apps** | `HKCU & HKLM\...\AppPrivacy` | `GlobalUserDisabled` | `REG_DWORD` | `1` & `2` | Mematikan aplikasi latar belakang UWP |

### 2. Optimasi Services Otomatis (`services.txt`)
51 layanan sistem dinonaktifkan (`Start = 4`), mencakup:
- **Telemetri, Geolokasi & Diagnosa**: `diagsvc`, `dsmsvc`, `dssvc`, `DPS`, `WdiSystemHost`, `lfsvc`.
- **Notifikasi & Sinkronisasi**: `CDPSvc`, `WpnService`, `WpnUserService`, `BcastDVRUserService`.
- **Fitur Windows yang jarang dipakai**: `bluetoothuserservice`, `bthusb`, `cdfs`, `circlass`, `scardsvr`, `scfilter`, `wbengine`, `GameInputSvc`, `RmSvc`.
- **Keamanan Web Ringan**: `webthreatdefsvc`, `webthreatdefusersvc`.

### 3. Advanced Services (Manual / Safe Boot)
Layanan berikut **TIDAK diubah otomatis** oleh script karena memerlukan Safe Boot atau dibutuhkan untuk lingkungan tertentu:
- **Storage / VDisk Drivers**: `fvevol` (BitLocker), `iorate` (I/O filter vdisk), `rdyboost` (ReadyBoost), `volsnap` (Volume Shadow Copy).
- **Defender Core Services**: `MsSecCore`, `MsSecFlt`, `MsSecWfp`, `WdBoot`, `WdNisDrv`, `WdNisSvc`, `WinDefend`, `MDCORESVC`, `wdfilter`, `wtd`, `wildsvc`.

---

## 📖 Petunjuk Penggunaan

### Langkah 1: Buat System Restore Point (SANGAT DISARANKAN)
Sebelum menjalankan modifikasi sistem:
1. Tekan tombol `Windows` dan ketik **"View advanced system settings"**.
2. Masuk ke tab **System Protection**.
3. Pilih drive `C:` lalu klik **Create...**.
4. Beri nama (contoh: `Sebelum Tweak TMTweak`) lalu klik **Create**.

### Langkah 2: Jalankan Tweak.bat
1. Klik kanan pada file **`Tweak.bat`**.
2. Pilih **"Run as administrator"**.
3. Skrip akan otomatis:
   - Memeriksa hak akses administrator.
   - Menerapkan penonaktifan 51 services dari `services.txt`.
   - Mengaplikasikan seluruh konfigurasi registry dari `registry_tweaks.txt`.
   - Menyimpan seluruh status nilai default ke `tweak_log.txt`.

### Langkah 3: Verifikasi Integritas File Sistem
Di akhir proses `Tweak.bat`, akan muncul pertanyaan:
```text
Jalankan DISM RestoreHealth & SFC Scannow sekarang? [Y/N] (Default: N):
```
- Ketik **`Y`** lalu tekan Enter untuk langsung menjalankan perbaikan image Windows dan pengecekan file sistem.
- Atau ketik **`N`** jika ingin menjalankannya nanti secara manual.

### Langkah 4: Restart PC
Restart komputer Anda untuk menerapkan seluruh perubahan secara sempurna.

---

## 🔒 Panduan Manual Advanced Services & Safe Boot

Jika Anda menggunakan Windows khusus diskless atau murni mesin game dan ingin mematikan proteksi Windows Defender secara penuh:

1. **Masuk ke Safe Boot**:
   - Tekan `Win + R` -> ketik `msconfig` -> tab **Boot** -> centang **Safe boot** -> Restart PC.
2. **Buka Registry Editor**:
   - Tekan `Win + R` -> ketik `regedit` -> tekan Enter.
3. **Buka Path Service**:
   - Buka `HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Services\<NamaService>`
4. **Take Ownership Permissions**:
   - Klik kanan folder service -> **Permissions...** -> **Advanced**.
   - Pada bagian **Owner**, klik **Change** -> **Advanced** -> **Find Now**.
   - Pilih user akun Anda atau grup **Administrators** -> Klik **OK**.
   - Klik tombol **Disable Inheritance** -> pilih **Remove all inherited permissions from this object**.
   - Klik **Apply** -> **Yes** -> **OK**.
5. **Ubah Nilai Start**:
   - Ubah value `Start` menjadi `4` (`REG_DWORD` / Disabled).
6. **Kembali ke Normal Boot**:
   - Buka `msconfig` -> hapus centang **Safe boot** -> Restart PC.

> 💡 *Panduan selengkapnya dapat Anda baca kapan saja di file offline [panduan_manual.txt](panduan_manual.txt).*

---

## 🛠️ Kustomisasi Tweak Sendiri

### Menambahkan Service Baru
Buka file `services.txt` dengan Notepad, lalu tambahkan nama registry service di baris baru:
```text
NamaServiceBaru
```

### Menambahkan Tweak Registry Baru
Buka file `registry_tweaks.txt` dengan format pipe-delimited (`|`):
```ini
KeyRegistry|ValueName|Type|Data|LabelTampilan
```
Contoh:
```ini
HKLM\SOFTWARE\MyCustomKey|MySetting|REG_DWORD|1|MyCustomSetting_Enabled
```

---

## ⚠️ Disclaimer

- Skrip dan konfigurasi ini disediakan untuk keperluan optimasi performa dan gaming.
- Selalu pastikan Anda telah membuat **System Restore Point** sebelum mengaplikasikan tweak.
- Pengembang tidak bertanggung jawab atas hilangnya data atau ketidakstabilan sistem akibat konfigurasi kustom di luar panduan resmi.

---

**Dikembangkan untuk komunitas performa & gaming Windows.**
