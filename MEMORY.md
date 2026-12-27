# MEMORY — CPH1909 persistent technical memory

## Target identity

| Item | Value |
| --- | --- |
| Device | OPPO A5s / CPH1909 (MT6765 / Helio P22), `a46` board |
| RAM | 3/4 GB (not low-RAM) |
| OS | LineageOS 17.1 / Android 10 (`QQ3A.200805.001`) |
| Stock | ColorOS 5.2 / Android 8.1 blobs, FCM 2, sepolicy 27.0 |
| Kernel | 4.9.80, branch `lineageos-no-bakasu-susfs`, `a46_defconfig` |
| Toolchain | Linaro GCC 6.3.1 aarch64-linux-gnu (CI) |

## Pinned content repos (2026-12-27)

- `android_device_oppo_CPH1909`: `845ebaa` — audio effects enabled, Dirac
  removed from XML, 0016 patch and stock `media_profiles.xml` entry removed.
- `android_vendor_oppo_CPH1909`: `aee2f55` — unused
  `vendor/etc/media_profiles.xml` blob removed.
- `A5S-8.1-kernel-source`: `cd90e2f` — `xt_bpf` v1 pinned-path support,
  `CONFIG_NETFILTER_XT_MATCH_BPF=y`, `xt_quota2` uevent alerts + lock fix,
  NULL-key `map_get_next_key` (`90b7988`), FFS AIO `USER_DS` fix (`4fc291340`).

## Key fixes and caveats

- **VoLTE/ViLTE**: donor RMX1941 IMS stack + Airtel carrier config overlay;
  `configs/apns-custom.conf` adds `ims` APNs via `CUSTOM_APNS_FILE`. Patch 0016
  was removed, so dirty flashes keep the old APN DB until a data wipe or
  `ro.build.id` bump.
- **BPF / data limits**: userspace `0015` fallback without `BPF_F_RDONLY`,
  kernel `90b7988` NULL-key iteration, `39b0fe5`/`cd90e2f` xt_bpf v1 +
  quota2 uevent. Old logs predate these fixes; fresh logs needed to confirm
  `bandwidthSetInterfaceQuota` and quota alerts.
- **ADB**: kernel `4fc291340` fixes `ffs_user_copy_worker` `fs=KERNEL_DS`;
  `persist.adb.nonblocking_ffs` / `ro.adb.nonblocking_ffs` removed from
  `system.prop` (no init trigger/service added).
- **Audio**: effects enabled by removing `ro.audio.ignore_effects`; Dirac
  entries removed (32-bit-only libs, services not shipped). Source
  `libreverbwrapper` statically links AOSP `libreverb`; stock
  `/vendor/lib{,64}/libreverb.so` is a different MTK library required by
  `audio.primary.mt6765.so`.
- **Media profiles**: device copy `configs/media/media_profiles_V1_0.xml`
  installed as `/vendor/etc/media_profiles_V1_0.xml` (Android 10 search path,
  `media.settings.xml` override); stock vendor `media_profiles.xml` removed.
- **Hotspot NAT**: `TARGET_IGNORES_FTP_PPTP_CONNTRACK_FAILURE := true`
  omits the two CT helper rules this kernel lacks.

## Evidence

`evidence/device-logs/` holds captured logcat/dmesg/kmsg text from the
pre-fix bring-up sessions (`all_logcat.txt`, `hotspot_logcat.txt`,
`volte_logcat.txt`, `volte_test.txt`, `dmesg.txt`, `kmsg.txt`, etc.) with
`SHA256SUMS`. They are historical evidence, not post-fix verification.
