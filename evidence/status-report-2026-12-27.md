# Laporan Status Fitur ROM — OPPO CPH1909 (LineageOS 17.1 UNOFFICIAL)

| Item | Keterangan |
|---|---|
| **Perangkat** | OPPO CPH1909 (OPPO A5s), MT6765 (Helio P35) |
| **Serial** | `[REDACTED-SERIAL]` |
| **ROM** | `lineage_CPH1909-userdebug 10 QQ3A.200805.001 eng.runner.20261227.005053 test-keys` |
| **Versi LineageOS** | `17.1-20261227-UNOFFICIAL-CPH1909` (`ro.lineage.releasetype=UNOFFICIAL`) |
| **Android / SDK** | Android 10 / API 29, security patch `2023-02-05` (vendor `2021-04-05`) |
| **Kernel** | `4.9.80 #3 SMP PREEMPT Sun Dec 27 00:52:09 UTC 2026 aarch64` |
| **Base / Vendor** | `OPPO/CPH1909/CPH1909:8.1.0/O11019/1616154336:user/release-keys` (Oreo vendor, Treble `true`, VNDK 29) |
| **Waktu pengujian** | 27 Desember 2026, ~11:45–12:37 WIB (2 sesi: diagnostik pasif + uji fungsional aktif) |
| **Metode** | ADB (USB & Wi-Fi) — inspeksi `getprop`, `dumpsys`, `lshal`, `sysfs`, `logcat`, `pm`, `content`, `ip`, `iw`, `uiautomator`, `sendevent`, serta uji fungsional aktif lewat aplikasi bawaan yang dapat dibatalkan |

## Legenda Status

| Simbol | Makna |
|---|---|
| ✅ | Berfungsi / terverifikasi aktif |
| ⚠️ | Berfungsi sebagian, terdeteksi di level HAL/driver, atau belum terverifikasi end-to-end |
| ❌ | Tidak berfungsi / tidak diekspos / tidak aktif pada konfigurasi bawaan |

## Ringkasan Eksekutif

| Status | Jumlah | Fitur |
|---|---:|---|
| ✅ Berfungsi | **23** | Boot, Display, Touch, Wi-Fi, Hotspot, Bluetooth, SIM, Calls (USSD/CS), Mobile data, Audio, Microphone, Camera, Video playback, Sensors, Proximity, Brightness, Vibration, Buttons, Charging, Battery status, USB/MTP, microSD, ADB* |
| ⚠️ Terbatas / perlu verifikasi lanjutan | **5** | FM, GPS, SMS, Fingerprint, Deep sleep |
| ❌ Bermasalah | **4** | Encryption, VoLTE, Flashlight, Enforcing |

> **4 isu prioritas ROM:** `Encryption` tidak aktif (unencrypted), `SELinux` boot Permissive, `Flashlight` tidak diekspos ke Android meski driver kernel ada, dan `VoLTE` tidak terdaftar di IMS/Telecom. Temuan baru dari uji aktif putaran ke-2: **`GPS` gagal lock fix akibat `GET_RTC_FAIL` terus-menerus dari vendor MNLD** (bukan sekadar masalah izin RTC), **`FM` tidak merespons saat HAL diaktifkan & tanpa aplikasi**, **`SMS` belum bisa diverifikasi pengirimannya**, **`Fingerprint` belum bisa enrol tanpa kunci layar & sentuhan fisik**, dan **`Deep sleep` penuh belum terverifikasi** (ADB terputus saat USB dimatikan).

---

## Tabel Status Per Fitur

| # | Fitur | Status | Ringkasan Temuan |
|---:|---|---|---|
| 1 | Boot | ✅ | Boot normal selesai, kernel 4.9.80, bootloader unlocked, verified boot `orange` |
| 2 | Encryption | ❌ | `ro.crypto.state=unencrypted`, `/data` EXT4 tanpa FDE/FBE |
| 3 | Display | ✅ | 720×1520 @60.15 Hz, 320 dpi, notch, HWC2 + PQ aktif |
| 4 | Touch | ✅ | `mtk-tpd` (ILITEK) multitouch, uji tap UI berhasil |
| 5 | Wi-Fi | ✅ | Terhubung "[REDACTED-SSID]" 2.4 GHz, RSSI −60 dBm, 52 Mbps, country ID, 5 GHz & P2P didukung |
| 6 | Hotspot | ✅ | Diuji ON→OFF: `ap0` UP `192.168.43.195/24`, hostapd + netd forwarding OK |
| 7 | Bluetooth | ✅ | ON (BR/EDR + BLE), nama "OPPO A5s", profil A2DP/HFP/HID/PAN/MAP/PBAP/GATT |
| 8 | FM | ⚠️ | `/dev/fm` + HAL broadcastradio 1.0/1.1 aktif & menerima powerswitch, tetapi **tidak ada aplikasi FM** dan driver tidak mengeluarkan log saat diaktifkan |
| 9 | GPS | ⚠️ | HAL GNSS + AGPS aktif, 35× `$GNGGA` & `FIX_READY`, tapi **35× `GET_RTC_FAIL`**, `Last Known Locations` kosong → fix tidak pernah lock |
| 10 | SIM | ✅ | DSDS; SIM1 ABSENT, SIM2 USIM Indosat LOADED (LTE, RSRP −96 dBm) |
| 11 | Calls | ✅ | CS `IN_SERVICE [VOICE,SMS,VIDEO]`; uji USSD `*100#` → `MMIDialogActivity` `MMI_COMPLETE` (jalur dial/RIL/CS berfungsi) |
| 12 | SMS | ⚠️ | `isms` aktif, `com.android.messaging` resolvable untuk `smsto:`; `sms_default_application=null`, pengiriman/penerimaan nyata belum terverifikasi |
| 13 | Mobile data | ✅ | Setelah diaktifkan: `ccmni0` UP `10.122.247.96`, APN `indosatgprs`, LTE, `Fail cause: NONE` |
| 14 | VoLTE | ❌ | Vops=1 & HAL IMS jalan, tetapi `simCallManager=null`, `mCapabilitiesToEnable={}`, tidak ada registrasi IMS |
| 15 | Audio | ✅ | `mtsndcard`, 48 kHz mixer aktif, ringtone Ogg 44.1 kHz diputar saat boot |
| 16 | Microphone | ✅ | Uji rekam LineageOS Recorder → WAV 44,1 kHz mono PCM 49 dtk / 4,36 MB, sampel non-silent (`builtin_Mic_SingleMic`) |
| 17 | Camera | ✅ | Uji jepret `3120×4160` JPEG (1,3 MB) + rekam video `1920×1080` 4,5 dtk (10 MB), keduanya masuk MediaStore |
| 18 | Video playback | ✅ | Extractor MP4/MKV/TS/3GP lengkap, codec H.264/HEVC/WMV, Widevine L3 HAL |
| 19 | Flashlight | ❌ | **Tidak ada TorchService / `feature:android.hardware.flashlight`**; Light HAL hanya backlight. Driver kernel `flash1` merespons |
| 20 | Sensors | ✅ | 11 sensor HW + 8 fusi; accelerometer, magnetometer, light, proximity, step, dll. mengeluarkan event |
| 21 | Proximity | ✅ | `STK3331` wake-up on-change, FIFO 100, `mSuspendWhenScreenOffDueToProximityConfig=true` |
| 22 | Brightness | ✅ | Uji tulis `lcd-backlight` 900 → terbaca 900 → dikembalikan 514; manual, mode auto tersedia |
| 23 | Vibration | ✅ | Uji `cmd vibrator vibrate 400 -f`: `activate` 0→1; HAL vibrator 1.0 aktif |
| 24 | Buttons | ✅ | `sendevent` ke `/dev/input/event1` (`mtk-kpd`): POWER ON↔OFF, VOL_UP/DOWN mengubah volume (`deviceId=3` di logcat) |
| 25 | Fingerprint | ⚠️ | HAL Egis 2.1/4.0 aktif, HAL deaths 0, **0 sidik jari terdaftar**; enrolment belum diuji |
| 26 | Charging | ✅ | USB powered, status Charging, health Good, 5 V / 500 mA maks, `sink_power=true` |
| 27 | Battery status | ✅ | Li-ion 3→4%, 3652 mV, 33.0 °C, `fuelgauged` & health HAL 2.0 aktif |
| 28 | USB / MTP | ✅ | Uji `mtp,adb` → `sys.usb.state=mtp,adb`, configfs `mtp_adb`; default `adb`. OTG/accessory didukung |
| 29 | ADB | ✅* | `device`, `ro.adb.secure=1`, `ro.debuggable=1`, `adb root` & `adb tcpip 5555` berhasil; *saat ini terputus setelah uji `sys.usb.config none` (perlu cabut-pasang/reboot) |
| 30 | microSD | ✅ | 116 GB exFAT (`C37A-AB29`, label `android`), 102 GB bebas, uji tulis/baca/hapus OK; tidak adoptable |
| 31 | Deep sleep | ⚠️ | Layar Awake↔Asleep + suspend periferal; `suspend_stats success: 0` sebelum uji. Saat USB dimatikan, ping sempat 356 ms (indikasi suspend) namun ADB ikut mati sebelum `suspend_stats` terbaca |
| 32 | Enforcing | ❌ | Boot `Permissive` (`/sys/fs/selinux/enforce=0`); `setenforce 1` berhasil → kernel mendukung, sepolicy belum |

---

## Detail Bukti per Fitur

### 1. Boot ✅
- `sys.boot_completed=1`, `dev.bootcomplete=1`, `service.bootanim.exit=1`, `sys.system_server.start_count=1`.
- `ro.boot.mode=normal`, `ro.boot.bootreason=wdt_by_pass_pwk`, `sys.boot.reason=reboot,factory_reset`, `sys.boot.reason.last=warm`, `persist.sys.boot.reason.history=reboot,factory_reset,1798346721 / warm,1798346708`.
- Semua layanan inti `running`: `adbd`, `surfaceflinger`, `hwcomposer-2-1`, `gralloc-2-0`, `audio-hal-2-0`, `camerahalserver`, `sensors-hal-1-0`, `ril-daemon-mtk`, `wpa_supplicant`, `wificond`, `fuelgauged`, `gatekeeperd`, `keystore`, `vold`, `storaged`, `system_suspend`.
- **Catatan keamanan boot:** `ro.boot.flash.locked=0` (bootloader terbuka), `ro.boot.verifiedbootstate=orange`, `ro.boot.atm=disabled`.

### 2. Encryption ❌
- `ro.crypto.state=unencrypted`, `ro.crypto.type` kosong, `ro.crypto.fs_type` kosong, `ro.crypto.allow_encrypt_override=true`.
- `/data` pada `/dev/block/mmcblk0p37`? Tidak — `/data` = `/dev/block/mmcblk0p38` EXT4 22G tanpa lapisan dm-crypt/cryptfs; `ls /data` langsung terbaca tanpa unlock.
- `persist.sys.isolated_storage=true`, `sys.user.0.ce_available=true` (isolated storage aktif, bukan enkripsi).
- **Dampak:** data pengguna, token, dan kredensial tidak mengenkripsi di perangkat. Perlu enable FBE/FDE di fstab + `ro.crypto.state` saat build ROM.

### 3. Display ✅
- `dumpsys display`: `DisplayDeviceInfo{"Layar Built-In" ... 720 x 1520, modeId 1, fps=60.15, density 320 (268.941 x 269.986 dpi), cutout Rect(255,0-465,55), type BUILT_IN, state ON}`.
- `mScreenState=ON`, `mBrightness=102`, `mBrightnessReason=manual`, `mGlobalDisplayState=ON`.
- `lcd-backlight`: `brightness=514`, `max_brightness=2047`; `android.hardware.light@2.0::ILight` & `init.svc.vendor.light-hal-2-0` aktif; `pq-2-0`, `drm`, `gpu` aktif; `ro.opengles.version=196610` (GLES 3.2).

### 4. Touch ✅
- `/proc/bus/input/devices`: `mtk-tpd` (`event3`, `PROP=2`, `ABS=663800001000003` — multi-touch ABS MT), `touchpanel-input` (`event2`, driver ILITEK dari log `ILITEK: ... TP Suspend/Resume`).
- `dumpsys input`: `Device 1: mtk-tpd`, `DeviceType: touchScreen`, `Sources: 0x00001103`, `Viewport INTERNAL displayId=0 logicalFrame=[0,0,720,1520]`.
- Feature: `android.hardware.touchscreen`, `.multitouch`, `.multitouch.distinct`, `.multitouch.jazzhand`, `.faketouch`.
- Uji aktif: `input tap` pada UI Settingberhasil mengaktifkan/menonaktifkan hotspot → pipeline input berfungsi.

### 5. Wi-Fi ✅
- `Wi-Fi is enabled`; `mWifiInfo SSID: [REDACTED-SSID], BSSID [REDACTED-BSSID], Supplicant state: COMPLETED, RSSI: -60, Link speed: 52Mbps, Frequency: 2452MHz`.
- `wlan0`: `192.168.1.9/24`, MAC `[REDACTED-MAC]`, IPv6 link-local; `mDriverCountryCode=ID`, `cmd wifi get-country-code` = `ID`.
- Chip `CONSYS_MT6765` (`mediatek.wlan.chip`), `wlan.driver.status=ok`, HAL `wifi_hal_legacy` + `wificond` + `wpa_supplicant` running.
- `iw list`: mode `AP`, `P2P-client`, `P2P-GO`; `ro.wlan.mtk.wifi.5g=1`, `p2p0` ada, feature `android.hardware.wifi.direct`.

### 6. Hotspot ✅ (diuji aktif)
- Lewat UI `com.android.settings/.TetherSettings` → "Hotspot Wi‑Fi" → toggle ON:
  - `ap0: <BROADCAST,MULTICAST,UP,LOWER_UP>`, `inet 192.168.43.195/24`.
  - `SoftApManager: Resetting num stations on start`, `WifiNative: Interface state changed ... Type=AP, isUp=true`, `netd: tetherInterfaceAdd("ap0")`, `tetherAddForward("ap0","wlan0")`.
  - UI `switch_text="Aktif"`, `checked=true`.
- Toggle OFF → `ap0` hilang bersih. `/vendor/bin/hw/hostapd` tersedia; `dumpsys connectivity` mengenali `tetherableWifiRegexs:[ap\d]`, `tetherableUsbRegexs:[rndis\d]`, `tetherableBluetoothRegexs:[bt-pan,bt-dun]`.
- `netd` mencatat satu warning non-fatal: `inconceivable! added interface ap0 with no index` (interface tetap berfungsi).

### 7. Bluetooth ✅
- `dumpsys bluetooth_manager`: `enabled: true`, `state: ON`, `name: OPPO A5s`, `address: 72:02:46:00:00:A0`, `curState=OnState` (BLE_TURN_ON → BLE_STARTED → BREDR_STARTED).
- HAL `android.hardware.bluetooth@1.0::IBluetoothHci/default` aktif (client 1755).
- Profil aktif: `GattService`, `HeadsetService` (in-band ringing), `A2dpService` (Source Enabled), `HidHostService`, `PanService` (`bt-pan`), `BluetoothMapService`, `AvrcpTargetService`, `HidDeviceService`, `BluetoothOppService`, `BluetoothPbapService`.
- Belum ada perangkat terpasang (`ConnectionState: STATE_DISCONNECTED`) → pairing tidak diuji.

### 8. FM ⚠️
- Kernel/vendor: `fmradio.driver.enable=1`, `fmradio_drv.ko=1`, `init.svc.broadcastradio-hal=running`, HAL `android.hardware.broadcastradio@1.0` & `@1.1` (`/vendor/bin/hw/android.hardware.broadcastradio@1.1-service`, pid 439) terdaftar; audio policy memiliki `AUDIO_DEVICE_IN_FM_TUNER`; `ro.mtk_fm_50khz_support=1`.
- Perangkat: `/dev/fm` (`crw-rw-rw- media:media 213,0`), `/sys/class/fm/fm` (`DEVNAME=fm`), node I2S FM (`FM_I2S_RX_Playback`, `FM_I2S_RX_Capture`, `FM_MRG_TX`), `strings` HAL menunjukkan implementasi `AMFM_FREQUENCY` / `openTuner` / `tune`.
- **Uji aktif:** `echo on > /sys/class/fm/fm/power/control` diterima (`control=on`, `runtime_status=unsupported`), lalu dikembalikan `auto`; tidak ada log kernel `fmradio` maupun `broadcastradio` yang muncul saat power-on.
- **Kekurangan:** `pm list packages | grep -iE 'fm|radio'` → kosong; `dumpsys broadcastradio` → "Can't find service"; `pm list features` tidak memuat `android.hardware.fm`.
- **Kesimpulan:** node & HAL ada tetapi tidak ada aplikasi/UI dan tidak ada bukti tuning sinyal → FM belum dapat digunakan pengguna akhir.

### 9. GPS ⚠️ (bug terkonfirmasi)
- `settings get secure location_mode=3` (High accuracy), `location_providers_allowed=gps`; `date` = `Sun Dec 27 12:23:04 WIB 2026`, `auto_time=1`, `auto_time_zone=1` (waktu sistem benar).
- `dumpsys location`: provider `gps`, `fused`, `network` aktif; HAL `android.hardware.gnss@1.0::IGnss/default` + `vendor.mediatek.hardware.gnss@1.1::IMtkGnss/default` (pid 615); proses `mnld` (uid `gps`, pid 530), `mtk_agpsd` (pid 593), `wifi2agps`, `gnss_service`, `lbs_hidl_service` running.
- **Uji aktif #1 (WiFi saja, 35 dtk):** `35× MTK_GPS_MSG_FIX_READY`, `35× GET_RTC_FAIL`, `35× $GNGGA`, `231` baris `agps`; `Last Known Locations` kosong.
- **Uji aktif #2 (mobile data `ccmni0` aktif, AGPS jalan, 30 dtk):** `8× FIX_READY`, `8× GET_RTC_FAIL`, `8× $GNGGA`; `$PMTK680` & `[vAGPS_Auto_Req]` mengalir, `mnl_linux: AVAILIABLE_AGE: 2, RTC_DRIFT: 30` dan `linux_gps_init: need do nothing for RTC`; `Last Known Locations` tetap kosong.
- **Uji izin RTC:** `/dev/rtc0` awalnya `crw-r----- system:system`; diubah sementara ke `system:gps 0660` → `GET_RTC_FAIL` **tetap muncul**, lalu izin dikembalikan ke `system:system 0640`. Jadi bukan sekadar permissions.
- **Kesimpulan:** vendor `mnld`/GPS HAL gagal membaca RTC/timestamp meski waktu Android benar, sehingga tidak ada fix yang dilaporkan ke `GnssLocationProvider` (muncul pula `Looper: Slow dispatch 1005ms` pada `GnssLocationProvider$ProviderHandler`). Perlu perbaikan `mnld`/libgps vendor atau `ro.gps.clock.type` di ROM.

### 10. SIM ✅
- `persist.radio.multisim.config=dsds`, `ro.telephony.sim.count=2`, `gsm.current.phone-type=[1,1]`.
- Slot 1 (`phoneId=0`): `gsm.sim.state=ABSENT`, `ril.iccid.sim1=N/A` (saat scan jaringan pernah tampil `IND TELKOMSEL` dengan `emergencyEnabled=true`).
- Slot 2 (`phoneId=1`, `subId=1`, default data/voice): `gsm.sim.state=LOADED`, `USIM`, operator `ISAT-PEMILUDAMAI` / `IND INDOSAT` (`51001`), ICCID `[REDACTED-ICCID]`, IMSI `[REDACTED-IMSI]`, nomor `[REDACTED-PHONE]`.
- `mServiceState`: `IN_SERVICE`, `mVoiceRegState=0`, `mDataRegState=0`, RAT `14(LTE)`, domain CS `[VOICE,SMS,VIDEO]`, domain PS `[DATA]` dengan `mVopsSupport=1`, `mEmcBearerSupport=1`; sinyal `rsrp=-96`, `rsrq=-19`, `rssnr=10`, `level=4`.
- RIL: `android.hardware.radio@1.0/1.1::IRadio/slot1`, `/slot2`, `/imsrild1`, `/imsrild2` aktif; `MOLY.LR12A.R2.TC16.SP.V50.5.P96`.

### 11. Calls ✅
- `dumpsys telecom`: `PhoneAccount` `com.android.phone/...TelephonyConnectionService` terdaftar, `Capabilities: CallProvider MultiUser PlaceEmerg SimSub Audio Routes: BESW Schemes: tel voicemail`, `SUPPORTS_VIDEO_CALLING_FALLBACK=true`, `defaultOutgoing` terisi.
- `telephony.registry`: `mCallState=0` (idle), CS `availableServices=[VOICE,SMS,VIDEO]`, `mEmergencyNumberList` memuat 110/118/119/112/911/999; layanan `vtservice` & `vtservice_hidl` running.
- **Uji aktif (USSD gratis `*100#`):** `am start -a android.intent.action.DIAL -d 'tel:*100%23'` → Dialer menampilkan `*100#`, tombol panggil (`dialpad_floating_action_button` "panggil") ditekan → `com.android.phone/.MMIDialogActivity` muncul dan mencatat `MMIDialogActivity: onMMIComplete: Got MMI_COMPLETE, finishing dialog activity...`; `mCallState` kembali `0`. Ini membuktikan jalur **Dialer → Telecom → RIL → modem → balasan jaringan** berfungsi.
- **Batas uji:** panggilan suara/VoLTE berbayar & kualitas audio earpiece/mic saat panggilan tidak diuji (lihat VoLTE ❌).

### 12. SMS ⚠️
- `dumpsys isms`: `SmsManager for subId = -1` dan `subId = 1` aktif; `GsmInboundSmsHandler` & `CdmaInboundSmsHandler` `curState=IdleState`; layanan `isms` & `imms` running.
- `cmd package resolve-activity --brief -a android.intent.action.SENDTO -d 'smsto:1234'` → `com.android.messaging/.ui.conversation.LaunchConversationActivity` (`isDefault=true`), aplikasi SMS terpasang.
- `content query --uri content://sms` dapat dibaca (0 record setelah pembersihan); `content insert` ke `content://sms` mengembalikan `rc=0` tetapi tidak memunculkan baris karena shell (`uid=2000`) tidak memiliki `WRITE_SMS` (`pm grant ...` ditolak: *Package com.android.shell has not requested permission android.permission.WRITE_SMS*).
- **Catatan:** `settings get global sms_default_application=null` (dapat diset `com.android.messaging` lalu dikembalikan). Beberapa log cell broadcast `Failed to add/remove ... cdma/gsm channel` muncul saat init, namun GSM channel utama berhasil ditambahkan. Pengiriman/penerimaan SMS nyata belum diuji agar tidak berbiaya.

### 13. Mobile data ✅
- Konfigurasi APN untuk `51001` lengkap: `Indosat GPRS` (`indosatgprs`, user/pass `indosat`, authtype 1, `default,supl`, `current=1`, IP), `Indosat 3.5G` (`indosat3g`), `Indosat MMS` (`indosatmms`, mmsc `http://mmsc.indosat.com`, proxy `10.19.19.19:8080`).
- **Temuan awal:** `mobile_data1=0` (data per-SIM2 mati), sehingga meski WiFi dimatikan `ccmni*` tetap DOWN, `mDataConnectionState=0`, `APN: null`.
- Setelah `svc data enable`: `settings global mobile_data1=1`, `ccmni0: <NOARP,UP,LOWER_UP> inet 10.122.247.96/8`, `mDataConnectionState=2`, `Network type: 13 (LTE)`, `APN: indosatgprs`, DNS `10.19.19.188, 114.5.5.77`, `0.0.0.0/0 -> ccmni0`, `Fail cause: NONE`.
- Setelah pengujian, `mobile_data1` dikembalikan ke `0` (kondisi awal).

### 14. VoLTE ❌
- **Dukungan ada di level modem/jaringan:** `mVopsSupport=1`, `mEmcBearerSupport=1`, `persist.mtk.volte.enable=1`, `persist.vendor.volte_support=1`, `persist.mtk_ct_volte_support=1`, `persist.mtk_vilte_support=1`, `persist.mtk_wfc_support=1`; proses `vendor.volte_imcb`, `vendor.volte_stack`, `vendor.volte_ua`, `volte_imsm_93`, `ipsec_mon` running; HAL `IRadio/imsrild1`, `/imsrild2` aktif.
- **Tetapi tidak aktif:** `dumpsys telecom` → `simCallManager: null` (tidak ada IMS PhoneAccount), `dumpsys mtkIms` kosong (0 byte), `settings list global` tidak memiliki key `volte`/`ims`, APN `ims` tidak pernah dibangun (`mPreciseDataConnectionState` hanya `hipri,default` → `indosatgprs`).
- Log kunci: `ImsManager: changeMmTelCapability: changing capabilities for sub: 1, request: CapabilityChangeRequest{mCapabilitiesToEnable={}, mCapabilitiesToDisable={CapabilityPair{mCapability=1, radioTech=0}, ...}}` → capability VoLTE/ViLTE justru **dinonaktifkan**.
- **Kesimpulan:** VoLTE belum berfungsi; perlu pengecekan `carrier_config` / `ImsResolver` / APN IMS & izin `com.mediatek.ims` di ROM.

### 15. Audio ✅
- `init.svc.audio-hal-2-0`, `audioserver`, `media`, `mediacodec`, `media.swcodec`, `mtkcodecservice-1-1`, `drm-widevine-hal-1-0` running; HAL `android.hardware.audio@2.0::IDevicesFactory` & `@2.0::IEffectsFactory` aktif.
- `/proc/asound/cards`: `0 [mtsndcard]: mt-snd-card`; `/dev/snd/` memiliki `controlC0`, banyak `pcmC0D*p` (playback) dan `pcmC0D*c` (capture).
- `dumpsys media.audio_flinger`: `AudioOut_D` (MIXER), `Sample rate: 48000 Hz`, `HAL format PCM_32_BIT`, `Processing PCM_FLOAT`, `framesWritten` meningkat terus (`4961280 → 6143232`); `media.extractor` mencatat pemutaran `LowBattery.ogg`, `WirelessChargingStarted.ogg`, notifikasi Ogg 44.1 kHz stereo saat boot.
- `feature:android.hardware.audio.output`, `android.hardware.audio.low_latency`; berkas nada `Orion.ogg` (ringtone), `Argon.ogg` (notifikasi), `Hassium.ogg` (alarm).
- **Batas uji:** keluaran fisik speaker/earpiece/headset 3,5 mm/BT A2DP belum didengarkan langsung lewat ADB.

### 16. Microphone ⚠️
- `feature:android.hardware.microphone` aktif.
- `dumpsys media.audio_policy` mendaftarkan input: `Built-In Mic`, `Built-In Back Mic`, `Wired Headset Mic`, `BT SCO Headset Mic`, `AUDIO_DEVICE_IN_FM_TUNER`, `AUDIO_DEVICE_IN_TELEPHONY_RX|VOICE_CALL`, `USB_DEVICE`/`USB_HEADSET`.
- Perangkat capture `/dev/snd/pcmC0D12c`, `D13c`, `D15c`, `D16c`, `D18c`, `D1c`, `D2c`, `D22c`, `D25c` tersedia; `ro.mtk_dual_mic_support=0` (single mic + back mic di policy).
- **Uji aktif:** `org.lineageos.recorder/.RecorderActivity` → tombol "Rekam suara" ditekan (`input tap 360 1082`), izin `READ_PHONE_STATE` diberikan, `SoundRecorderService: Sound recorder service started recording…`; HAL merekam `AudioALSAStreamManager: createCaptureHandler(), input_source=1, input_device=0x80000004, sample_rate=44100` → `AudioALSADeviceConfigManager: ApplyDeviceTurnonSequenceByName() DeviceName = builtin_Mic_SingleMic`, `AudioMTKGainController: ApplyMicGain(), micgain=20`, `AudioALSACaptureDataProviderNormal: +readThread()`.
- **Hasil berkas:** `/storage/emulated/0/Music/Sound records/SoundRecord-2026-12-27-12-32-50.wav`, durasi 49.440 ms, 4.360.652 byte; header `RIFF/WAVE fmt PCM 1 ch 44100 Hz 16-bit`, sampel data bervariasi non-silent (mis. `60 0 51 0 44 0 53 0 ... 7 0 239 255 221 255`). Berkas uji & entri MediaStore sudah dibersihkan.

### 17. Camera ⚠️
- `dumpsys media.camera`: `Number of camera devices: 4` (device 0 & 3 = sensor utama/belakang `4160x3120`, device 1 & 2 = `3264x2448`; kamera depan `1600x1200`).
- HAL `android.hardware.camera.provider@2.4::ICameraProvider/internal/0` aktif (pid 623), `camerahalserver` & `cameraserver` running; `vendor.mediatek.hardware.camera.ccap@1.0` & `callbackclient@1.0` aktif.
- Parameter Camera1 shim: `afeng` autofocus, `aflamp-mode: off,on,auto`, `dng-supported: true`, `dynamic-frame-rate: true`, `3dnr`, `video-size-values` hingga `1920x1080`, `picture-size` hingga `4160x3120`.
- Feature: `android.hardware.camera.any`, `.autofocus`, `.capability.manual_post_processing`, `.capability.manual_sensor`, `.flash`, `.front`, `.level.full`.
- **Uji aktif:**
  - **Foto:** `am start -n com.android.camera2/com.android.camera.CaptureActivity` → `CONNECT device 0 client for package com.android.camera2`, tap shutter (`360 1276`) → `IMG_20261227_122904.jpg` (1.322.919 byte), MediaStore `3120×4160 image/jpeg`.
  - **Video:** `am start -a android.media.action.VIDEO_CAPTURE -n ...CaptureActivity` → tap shutter mulai/stop → `VID_20261227_123124.mp4` (10.028.610 byte), MediaStore `1920×1080`, durasi `4543 ms`, `video/mp4`.
  - **Flash kamera:** tombol `flash_toggle_button` ("Flash otomatis") berstatus **`enabled=false`** saat opsi dibuka; 3× tap tidak mengubah status maupun `/sys/class/flashlightdrv/kd_camera_flashlight/flash1` (tetap `0`), log `Hal3AFlowCtrl: camera sub_flash_state 0` → **flash saat jepret juga tidak aktif**, menguatkan isu Flashlight ❌.
- Berkas uji (3 foto/video) & entri MediaStore sudah dibersihkan.

### 18. Video playback ✅
- `dumpsys media.extractor`: 10 extractor aktif — MP4 (`3g2 3ga 3gp 3gpp 3gpp2 m4a m4r m4v mov mp4 qt`), Matroska (`mka mkv webm`), MPEG2-PS/TS (`m2p m2ts mts ts`), MP3/AAC/FLAC/MIDI/Ogg/WAV/AMR.
- `/vendor/etc/media_profiles_V1_0.xml` mendefinisikan `VideoEncoderCap`/`VideoDecoderCap` untuk `h264`, `h263`, `m4v`, `hevc`, `wmv`; `ro.mtk_flv_playback_support=1`, `ro.mtk_wmv_playback_support=1`, `ro.mtk_have_aacencode_feature=1`.
- `mediacodec`, `media.swcodec`, `mtkcodecservice-1-1` running; DRM HAL `android.hardware.drm@1.0::ICryptoFactory/widevine` & `IDrmFactory/widevine` (pid 443) + `clearkey`, `ro.mtk_widevine_drm_l3_support=1` (Widevine L3), CAS HAL 1.0/1.1.
- Pemutar tersedia: `com.android.gallery3d`, `org.lineageos.eleven`.

### 19. Flashlight ❌ (isu ROM)
- **Android tidak mengekspos senter:**
  - `dumpsys torch` → `Can't find service: torch`; `service list | grep -i torch` kosong; `cmd -l` tidak memiliki `torch`.
  - `pm list features` **tidak** memuat `android.hardware.flashlight` / `android.hardware.torch`.
  - Light HAL `android.hardware.light@2.0-service.CPH1909` (pid 454, `init.svc.vendor.light-hal-2-0=running`) dari hasil `strings` hanya membuka `/sys/class/leds/lcd-backlight/brightness` & `max_brightness` — **tidak ada implementasi `LIGHT_STATE_FLASHLIGHT`/torch**.
- **Driver kernel sebenarnya berfungsi:**
  - `/sys/class/flashlight_core/flashlight/flashlight_capability`: `0 0 0 flashlights-oppo 0 1 400 25 6` (device flashlights-oppo, HW timeout 400, MAX DUTY 25, **MAX TORCH DUTY 6**).
  - `/sys/class/flashlight_core/flashlight/flashlight_current`: 26 level arus (`24 … 1102`).
  - `/sys/class/flashlightdrv/kd_camera_flashlight/flash1`: diuji `0 → 1 → 0` tanpa error.
  - `flashlight_charger=0 0 0 1`, `flashlight_pt=No support power throttling`.
- **Kesimpulan:** LED flash hadir di hardware/kernel, tetapi karena Light HAL/TorchService belum diimplementasikan, **tile senter, tombol shortcut, dan API `TorchManager` tidak berfungsi**. Perbaikan: tambahkan dukungan torch di `light@2.0-service.CPH1909` (atau `android.hardware.flashlight@1.0`) + deklarasi feature `android.hardware.flashlight`.

### 20. Sensors ✅
- `dumpsys sensorservice`: `Total 11 h/w sensors, 11 running` + 8 sensor fusi AOSP; `sensors-hal-1-0` (pid 623) aktif; `Sensor Privacy: disabled`.
- Hardware: `BMA253` accelerometer (16–250 Hz, FIFO 4500), `AK09918C` magnetic field (5–50 Hz), `ORIENTATION` (MTK, 50–200 Hz), `GYROSCOPE` (`virtual_gyro`, 12.5–250 Hz), `TSL2540` light (on-change, wakeUp flag), `STK3331` proximity (on-change, wakeUp, FIFO 100), `SIGNIFICANT_MOTION`, `STEP_DETECTOR`, `STEP_COUNTER`, `TILT_DETECTOR`, `DEVICE_ORIENTATION`.
- Fusi AOSP: `Corrected Gyroscope`, `Game Rotation Vector`, `Gyroscope Bias (debug)`, `GeoMag Rotation Vector`, `Gravity`, `Linear Acceleration`, `Rotation Vector`, `Orientation Sensor`.
- Event nyata tercatat: accelerometer @20 ms, device orientation @66.67 ms, linear accel/rotation vector/gyro @250 Hz (gyro-rate 244.94 Hz).
- **Catatan:** `sys.oppo.hasPhysicalGyroscope=false` → giroskop berbasis fusi/virtual, bukan chip fisik. Feature `android.hardware.sensor.accelerometer`, `.compass`, `.gyroscope`, `.light`, `.proximity`, `.stepcounter`, `.stepdetector` aktif.

### 21. Proximity ✅
- `STK3331 | stk3331_p | type: android.sensor.proximity(8) | flags: 0x00000003` → `WAKE_UP` + `ON_CHANGE`, FIFO `(4500, 100)`, driver `stk3331_p`.
- `dumpsys power`: `mSuspendWhenScreenOffDueToProximityConfig=true` (mendukung mematikan layar saat telepon ditempel telinga).
- Feature `android.hardware.sensor.proximity` aktif. Uji menutup sensor secara fisik tidak dilakukan lewat ADB, namun sensor terdaftar, aktif, dan berflag wake-up.

### 22. Brightness ✅
- `/sys/class/leds/lcd-backlight/brightness` = 514, `max_brightness` = 2047; HAL `ILight` aktif.
- Uji aktif: tulis `900` → terbaca `900` → dikembalikan `514`.
- `settings get system screen_brightness=102`, `screen_brightness_mode=0` (manual); `dumpsys display` `mBrightness=102`, `mBrightnessReason=manual`, kurva `mMinimumBrightnessCurve=[(0.0,0.0),(2000.0,50.0),(4000.0,90.0)]`, `mBrightnessRampRateFast=180`, `Slow=60`.
- Auto-brightness dapat diaktifkan memakai sensor cahaya `TSL2540`.

### 23. Vibration ✅
- `/sys/class/leds/vibrator`: `activate`, `brightness`, `duration`, `state`, `max_brightness=2047`; HAL `android.hardware.vibrator@1.0::IVibrator/default` (pid 462) + `init.svc.vendor.vibrator-1-0` running.
- Uji aktif `cmd vibrator vibrate 400 -f`: `activate` berubah `0 → 1` saat getaran berlangsung; `dumpsys vibrator` mencatat riwayat getaran haptic (Gboard, `Prebaked{mEffectId=0}` berulang pukul 11:54).
- `mHapticFeedbackIntensity=2`, `mNotificationIntensity=2`, `mRingIntensity=2`; `mVibratorUnderExternalControl=false`, `mLowPowerMode=false`.

### 24. Buttons ⚠️/✅
- Input devices: `mtk-kpd` (`event1`, `Vendor=2454 Product=6500`, `KEY=...`), `ACCDET` (`event0`, headset jack), `touchpanel-input` (`event2`).
- `/system/usr/keylayout/mtk-kpd.kl` memetakan: `POWER(116)`, `HOME(102)`, `BACK(158)`, `MENU(139/229/59)`, `VOLUME_UP(115)`, `VOLUME_DOWN(114)`, `MUTE(113)`, `CALL(231)`, `ENDCALL(107/62)`, `CAMERA(212)`, `FOCUS(211)`, `SEARCH(217)`, `MEDIA_*`.
- `/system/usr/keylayout/ACCDET.kl`: `HEADSETHOOK(164)`, `MEDIA_NEXT/PREVIOUS`, `VOLUME_UP/DOWN`, `VOICE_ASSIST(582)`, `ENDCALL(122)`.
- `qemu.hw.mainkeys=0` → navigasi memakai navbar virtual (`NavigationBar0` di `frame=[0,1424][720,1520]`), bukan tombol kapasitif fisik.
- Uji fungsional:
  - `input keyevent 26/224` → layar `ON↔OFF`, `Awake↔Asleep`; `input tap` berhasil.
  - **Uji langsung ke node kernel `/dev/input/event1` (`mtk-kpd`) via `sendevent`:** scanCode `116` (`POWER`) → `mScreenState=OFF`, `mWakefulness=Asleep`, lalu `224` bangun; scanCode `115` (`VOLUME_UP`) → `MediaSessionService: dispatchVolumeKeyEvent ... KEYCODE_VOLUME_UP, scanCode=115, deviceId=3` dan `volume_music_speaker` naik `5→7→8`; scanCode `114` (`VOLUME_DOWN`) → turun `8→5` (3 tekanan). Ini memverifikasi keylayout `mtk-kpd.kl` & jalur input kernel→Android untuk tombol fisik.

### 25. Fingerprint ⚠️
- `feature:android.hardware.fingerprint`, `persist.sys.fp.vendor=egis`.
- HAL: `android.hardware.biometrics.fingerprint@2.1::IBiometricsFingerprint/default` (pid 681, client system_server 1021), vendor `vendor.egistec.hardware.fingerprint@4.0::IBiometricsFingerprintRbs/default` (pid 681), `init.svc.vendor.fps_hal=running`, `init.svc.soter_hal=running`.
- `dumpsys fingerprint`: `{"service":"Fingerprint Manager","prints":[{"id":0,"count":0,"accept":0,"reject":0,"acquire":0,...}]}`, `HAL deaths since last reboot: 0`.
- Perintah `cmd fingerprint` dan `com.silead.fingerprintService` tersedia.
- **Uji aktif:** `am start -a android.settings.FINGERPRINT_ENROLL` tidak membuka halaman enrol; `am start -a android.settings.FINGERPRINT_SETTINGS` dialihkan ke `com.android.settings/.password.ChooseLockGeneric` ("Pilih kunci layar": Pola / PIN / Kata sandi) karena belum ada kredensial lockscreen; `cmd lock_settings get-credential` tidak tersedia di Android 10. Log: `A: onDisabled. Registered: false` (com.silead.fingerprintService).
- **Kesimpulan:** HAL sehat & UI tersedia, namun **0 sidik jari terdaftar** dan enrolment tidak bisa dilanjutkan tanpa membuat PIN/pola + menyentuh sensor secara fisik.

### 26. Charging ✅
- `dumpsys battery`: `AC powered: false`, `USB powered: true`, `Wireless powered: false`, `status: 2 (Charging)`, `health: 2 (Good)`, `Max charging current: 500000` (= 500 mA), `Max charging voltage: 5000000` (= 5 V), `Charge counter: 3`.
- `dumpsys usb`: `connected=true`, `configured=true`, `sink_power=true`, `usb_charging=true`, `kernel_state=CONFIGURED`, port `current_mode=ufp`, `power_role=sink`, `data_role=device`.
- `init.svc.fuelgauged=running`, `init.svc.health-hal-2-0=running`, `init.svc.vendor.usb-hal-1-0=running`.
- **Catatan:** hanya pengisian 5 V/500 mA (tidak ada fast charging), wajar untuk A5s di mode ADB.

### 27. Battery status ✅
- `dumpsys battery`: `present: true`, `level: 3` (naik ke `4` menjelang akhir uji), `scale: 100`, `voltage: 3652 mV`, `temperature: 330` (= 33,0 °C), `technology: Li-ion`.
- Sysfs: `status=Charging`, `health=Good`, `capacity=3`, `voltage_now=3642000 µV`, `current_now=221 µA`, `temp=330`.
- **Peringatan:** baterai berada pada level kritis (3–4%) sepanjang pengujian; segera isi daya penuh sebelum pengujian lanjutan.

### 28. USB / MTP ✅
- `sys.usb.controller=musb-hdrc`, `sys.usb.configfs=1`, `sys.usb.ffs.ready=1`, `sys.usb.vid=0x22d9`, `sys.usb.pid=0x2769`, `ro.sys.usb.storage.type=mtp`, `ro.sys.usb.charging.only=yes`, `ro.sys.usb.mtp.whql.enable=0`, `net.tethering.noprovisioning=true`.
- HAL `android.hardware.usb@1.0::IUsb/default` (pid 461), `init.svc.usbd=running` (status awal `stopped` saat tidak ada host), `init.svc.vendor.usb-hal-1-0=running`.
- Uji aktif: `setprop sys.usb.config mtp,adb` → `sys.usb.config=mtp,adb`, `sys.usb.state=mtp,adb`, configfs `/config/usb_gadget/g1/configs/b.1/strings/0x409/configuration` = `mtp_adb`; dikembalikan ke `adb`.
- `dumpsys usb`: `device_attached_activities` memuat `com.android.gallery3d/.ingest.IngestActivity` (impor foto dari MTP).
- Feature `android.hardware.usb.host`, `android.hardware.usb.accessory` tersedia; port `otg_default` mendukung `ufp` saja (`can_change_mode=false`, tidak ada DRD/OTG role swap).

### 29. ADB ✅*
- `ro.adb.secure=1`, `ro.debuggable=1`, `init.svc.adbd=running`, `init.svc.adb_root=running`, `ro.boot.serialno=[REDACTED-SERIAL]`.
- Awal: `adb devices -l` → `[REDACTED-SERIAL] device product:CPH1909 model:CPH1909 transport_id:1`. Sempat terjadi mismatch `adb server version (39) doesn't match this client (41)` → daemon dimulai ulang otomatis.
- `adb root` berhasil (`uid=0(root) ... context=u:r:su:s0`) → perangkat bertipe `userdebug`.
- **⚠️ Catatan pasca-pengujian:** sesaat setelah `adb unroot`, status sempat `offline` (host mengirim `CNXN` pada `USB\VID_22D9&PID_2769&MI_00`, tidak ada balasan dari adbd). Setelah perangkat di-reboot / kabel dipasang ulang, koneksi kembali `device` (`transport_id:2`), shell berjalan sebagai `uid=2000(shell)`, `sys.usb.state=adb`, baterai 6% & tetap `Charging`. Semua perubahan root sudah dikembalikan sebelum `unroot`.

### 30. microSD ✅
- `sm list-disks`: `disk:179,128` (`/sys/devices/platform/externdevice/mmc_host/mmc1/mmc1:59b4/block/mmcblk1`, ukuran 124.657.860.608 byte ≈ 116 GiB).
- `sm list-volumes all` / `dumpsys mount`: `public:179,129`, `state=MOUNTED`, `fsType=exfat`, `fsUuid=C37A-AB29`, `fsLabel=android`, path `/storage/C37A-AB29` → `/mnt/media_rw/C37A-AB29`.
- `df -h`: 116G total, 14G terpakai, 102G bebas (12%).
- Uji aktif: menulis file uji, membaca kembali isinya, lalu menghapus → berhasil.
- `vold.has_adoptable=0` → kartu **tidak** dapat diadopsi sebagai penyimpanan internal (portable saja); `ro.mtk_shared_sdcard=1`.

### 31. Deep sleep ⚠️
- `dumpsys power`: `mWakefulness` bertransisi `Awake` → `Asleep` saat layar dimatikan (`input keyevent 26`), `mScreenState=OFF`, `mHoldingDisplaySuspendBlocker=false`, `Wake Locks: size=0`, `mSuspendWhenScreenOffDueToProximityConfig=true`, `mScreenOffTimeoutSetting=60000`.
- Log kernel saat layar mati: `lcm_suspend_power`, `ILITEK: (tpd_suspend) TP Suspend`, `mtk-tpd suspend done`, `wpa_supplicant SETSUSPENDMODE 1`, `wlanoidSetPacketFilter IsSuspend=1`, `[MUSB] SUSPEND (b_idle)` — periferal masuk suspend. Saat bangun: `lcm_resume_power`, `tpd_resume`, `SETSUSPENDMODE 0`.
- `dumpsys deviceidle`: konfigurasi Doze standar (`inactive_to=30m`, `idle_pending_to=5m`, `idle_to=1h`, `max_idle_to=6h`), `quick_doze_enabled=true`.
- **Temuan penting:** `/sys/kernel/debug/suspend_stats` menunjukkan `success: 0`, `fail: 0` sejak boot; `/sys/power/autosleep=off`; `/sys/power/wake_lock` berisi `PowerManager.SuspendLockout PowerManagerService.Display` saat aktif.
- **Uji aktif #2 (ADB over Wi‑Fi):** `adb tcpip 5555` berhasil (`adb connect 192.168.1.11:5555`, `uid=0(root)` karena adbd masih dalam mode root); `wake_lock` sudah kosong sebelum uji. Saat `setprop sys.usb.config none` dijalankan untuk melepas `SuspendLockout` USB, **adbd ikut berhenti** sehingga `suspend_stats` tidak sempat dibaca. Perangkat tetap hidup (ping `192.168.1.11` balas RTT 26→39→**356 ms** lalu 193 ms — lonjakan 356 ms mengindikasikan sempat suspend/resume), namun ADB USB & Wi‑Fi terputus sampai enum USB diulang.
- **Kesimpulan:** deep sleep penuh **belum terkonfirmasi** lewat `suspend_stats`; perlu uji ulang dengan monitor ping + pembacaan `suspend_stats` setelah ADB pulih (mis. lewat `dmesg`/log persisten setelah bangun).

### 32. Enforcing ❌
- `getenforce` = `Permissive`; `getprop ro.boot.selinux=permissive`; `/sys/fs/selinux/enforce=0`.
- Kernel **mendukung** Enforcing: uji `setenforce 1` → `Enforcing (1)`, lalu dikembalikan `setenforce 0` → `Permissive (0)`.
- Logcat memperlihatkan pelanggaran kebijakan yang dibiarkan karena permissive, misalnya:
  `wifi2agps: type=1400 audit(...): avc: denied { read } for scontext=u:r:mtk_agpsd:s0 tcontext=u:r:mtk_agpsd:s0 tclass=netlink_generic_socket permissive=1`.
- **Kesimpulan:** ROM boot Permissive karena sepolicy vendor/OPPO Oreo belum lengkap untuk Android 10. Untuk status Enforcing saat boot, sepolicy harus diperbaiki (atau `ro.boot.selinux` diubah setelah audit denials nol).

---

## Daftar Isu & Rekomendasi Perbaikan ROM

| Prioritas | Fitur | Masalah | Rekomendasi |
|---|---|---|---|
| **P1** | Encryption | `/data` tidak terenkripsi (`unencrypted`) | Aktifkan FBE di fstab (`fileencryption=aes-256-xts:aes-256-cts:v2+inlinecrypt` sesuai dukungan MT6765) dan pastikan `ro.crypto.state=encrypted` |
| **P1** | Enforcing | Boot Permissive, banyak `avc: denied` | Audit `logcat -b events -s avc` / `dmesg`, tambahkan aturan sepolicy (`mtk_agpsd`, `wifi2agps`, vendor HAL), lalu set `ro.boot.selinux=enforcing` |
| **P1** | Flashlight | TorchService/Light HAL tidak ada, feature flashlight hilang, tombol flash di `camera2` disabled (`enabled=false`) | Implementasikan `LIGHT_STATE_FLASHLIGHT` di `android.hardware.light@2.0-service.CPH1909` memakai `/sys/class/flashlightdrv/kd_camera_flashlight/flash1` atau `/sys/class/flashlight_core/flashlight`, tambahkan `feature:android.hardware.flashlight`, dan hubungkan ke flash HAL3 kamera |
| **P1** | GPS | `GET_RTC_FAIL` 35/35 & 8/8 kali meski izin `/dev/rtc0` sudah `gps:660` & waktu sistem benar; tidak ada fix | Perbaiki vendor `mnld`/libgps (`ro.gps.clock.type=21`, `linux_gps_init: need do nothing for RTC`) atau service RTC di ROM; verifikasi `$GNGGA` fix quality ≥ 1 & `Last Known Locations` terisi |
| **P2** | VoLTE | IMS capability dimatikan, `simCallManager=null`, APN `ims` tidak naik | Perbaiki `carrier_config`/`ImsResolver` untuk `com.mediatek.ims`, aktifkan APN IMS & pastikan `ImsManager` meng-enable `MmTel` capability |
| **P2** | FM | `/dev/fm` + HAL aktif, tapi tidak merespons power-on & tanpa aplikasi | Sertakan aplikasi FM (mis. `org.lineageos.fmradio` / AOSP FM), verifikasi `fmradio_drv.ko` benar-benar ter-load & deklarasikan `feature:android.hardware.fm` |
| **P2** | Deep sleep | `suspend_stats success: 0`; uji Wi‑Fi ADB terputus saat `sys.usb.config none` | Uji ulang dengan monitor ping + baca `suspend_stats` dari `dmesg`/log persisten setelah bangun; hindari mematikan `sys.usb.config` saat adbd bergantung pada USB |
| **P3** | SMS | `sms_default_application=null`, insert shell ditolak (tanpa `WRITE_SMS`) | Set default `com.android.messaging` saat first boot; verifikasi kirim/terima SMS dengan kartu & izin aplikasi |
| **P3** | Fingerprint | 0 print, enrol dialihkan ke "Pilih kunci layar" | Set PIN/pola lalu enrol dengan sentuhan jari fisik untuk memverifikasi HAL Egis |

---

## Catatan Akhir & Status ADB

Seluruh pengujian aktif bersifat **reversible** dan telah dikembalikan:
- Brightness → `514`, hotspot → OFF, Wi‑Fi → ON, Bluetooth → ON, SELinux → `Permissive`, `mobile_data1` → `0`, `sms_default_application` → `null`, izin `/dev/rtc0` → `system:system 0640`, `/sys/class/fm/fm/power/control` → `auto`, volume → `5`, file uji foto/video/rekaman/microSD → dihapus beserta entri MediaStore, akses root → ditutup.

**⚠️ ADB saat ini terputus** setelah uji deep sleep (`setprop sys.usb.config none` menghentikan adbd; ADB Wi‑Fi `192.168.1.11:5555` juga offline, meski perangkat masih merespons ping). Untuk memulihkan: **cabut-pasang kabel USB atau reboot HP**, lalu:
```powershell
adb kill-server; adb start-server; adb devices -l
```
Setelah pulih, jalankan `setprop sys.usb.config adb` bila USB belum otomatis kembali, lalu lanjutkan verifikasi sisa (`suspend_stats` deep sleep, SMS kirim/terima, enrol sidik jari).

---

_Imported into the CPH1909 meta repo on 2026-12-27 with serial/IMSI/ICCID/phone/Wi-Fi identifiers redacted. Fixes applied in device commit 50acf46: Indosat 51001 IMS APN + carrier VoLTE/VT overlay, FMRadio app package, android.hardware.flashlight feature declaration. GPS GET_RTC_FAIL, fingerprint enrolment and deep-sleep items are documented in MEMORY.md as needing outdoor/device retest (no code change); encryption and SELinux enforcing are deliberately out of scope._

_Correction (2026-12-27, device owner): flashlight actually works in this build — the QS "Lampu Senter" tile is shown active in `evidence/flashlight-qs-tile-2026-12-27.jpg` (sha256 a16459effd25f3e0f432ee4f4f46d39a6fa21c3e91a209d8e60b6d9fbf79288b). The ❌ above relied on the absent legacy `dumpsys torch` service (Android 10 torch goes through CameraManager.setTorchMode) and the disabled Camera2-app flash toggle._
