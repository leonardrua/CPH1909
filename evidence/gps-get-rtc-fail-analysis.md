# GPS `GET_RTC_FAIL` analysis (2026-12-27)

## Symptom

On-device status report (`status-report-2026-12-27.md`, GPS section):
indoors via ADB, `35× GET_RTC_FAIL` (Wi-Fi only) and `8× GET_RTC_FAIL`
(mobile data on), `$GNGGA` sentences flowing but no fix reported to the
framework (`Last Known Locations` empty). Changing `/dev/rtc0` to
`system:gps 0660` did not change the log line.

## Where the log line comes from

`GET_RTC_FAIL` is printed by the vendor `mnld` daemon in
`mtk_gps_sys_gps_mnl_callback()` on `MTK_GPS_MSG_FIX_READY`:

```c
if (mtk_gps_get_rtc_info(&dfRtcD, &dfAge) == MTK_GPS_SUCCESS) {
    MND_MSG("MTK_GPS_MSG_FIX_READY, GET_RTC_OK, %.3lf, %.3lf\n", dfRtcD, dfAge);
    /* ... forward drift/age to the FM chip via /proc/fm + FM_IOCTL_GPS_RTC_DRIFT ... */
} else {
    MND_MSG("MTK_GPS_MSG_FIX_READY,GET_RTC_FAIL\n");
}
```

Sources (searched via `gh search code` + web, 2026-12-27):

- Old mnld: <https://github.com/lbule/android_hardware_mediatek/blob/master/gps/mnl/mnl_aosp/mnld/src/mnld.c>
  (`gps/mnl/mnl_aosp/mnld/src/mnld.c`, `mtk_gps_get_rtc_info` call site)
- Newer mnld_entity: <https://github.com/almondnguyen/android_device_samsung_grandppltedx/blob/master/mtk/gps/mtk_mnld/mnld_entity/src/gps_controller.c>
  (identical callback structure, same else-log)
- Community field notes with the same symptom and no RTC-driver fix:
  <https://github.com/F-to-pay/PostmarketOS-begonia/blob/main/gps/NOTES.md>
  ("set GPS_CLOCK_TYPE_P No such file", `GET_RTC_FAIL`, EMI notes),
  <https://github.com/helllopratik/lenovo-tb351fu-pmos-kernel/blob/main/deploy/gnss/README.md>
  (same log line at mnld start; GPS only works outdoors/with aiding),
  MTK GPS debugging notes <https://www.jianshu.com/p/24226ecb409b>
  (shows `GET_RTC_FAIL` transitioning to `GET_RTC_OK, -22.070, 0.007`
  once the receiver achieves a fix with aiding).

Key points from the source:

1. The FAIL branch only logs. The success branch only forwards
   drift/age to the FM chip for FM/GPS coexistence
   (`open("/proc/fm")`, `FM_IOCTL_GPS_RTC_DRIFT` on `/dev/fm`).
   Location reporting to the framework happens on the separate NMEA
   output path, so this log line does **not** gate fixes.
2. `mtk_gps_get_rtc_info()` (in closed `libmnl`) returns the GPS
   receiver's own RTC drift/age. It fails when the receiver has no
   valid time solution yet — i.e. cold start without ephemeris/sky
   view. It is a symptom of no-fix, not a cause.
3. `gps.clock.type` is an **output** property: mnld detects the clock
   type via `ioctl(dsp_fd, 8)` and `property_set("gps.clock.type", …)`
   for YGPS display (values `10/11/20/21/30/31/40/41/90/91`).
   Pre-setting it (e.g. `ro.gps.clock.type=21`) does not fix anything
   and can misdescribe the TCXO/co-clock mode. Do not set it.

## Evidence on this device/build

- Our `mnld` binary contains no `/dev/rtc*` reference (only
  `clock_gettime` paths in libmnl), so the kernel RTC driver is not in
  this path. Kernel side is present anyway: `CONFIG_MTK_RTC=y`,
  `CONFIG_MTK_PMIC_CHIP_MT6357=y`, RTC class/dev interfaces on, and the
  report's `/dev/rtc0` chmod test had no effect — consistent with mnld
  never opening it.
- The 2026-12-24 capture (`evidence/device-logs/gps_logcat.txt`) shows
  the same build reaching the success branch:
  `MTK_GPS_MSG_FIX_READY, GET_RTC_OK, -0.096, 38677.019` (drift −0.096 s,
  age ≈ 10.7 h, incrementing once per second) while `$GNGGA` streamed.
  RTC info existed but was stale — no recent position fix.
- Aiding is already default-on and needs no tree change:
  mnld_entity `epo.c` defaults `gps_epo_enable = 1` (only overridden by
  `/data/misc/gps/gps.conf`, which stock init creates the directory
  for); EPO downloads from `oepodownload.mediatek.com` when a network is
  present, and AGPS profiles ship in `vendor/etc/agps_profiles_conf2.xml`.
  The report's second test (mobile data on) confirms AGPS requests flow
  (`$PMTK680`, `[vAGPS_Auto_Req]`) yet still no fix indoors in 30 s.
- Data directories and labels are already correct:
  stock init creates `/data/gps_mnl`, `/data/misc/gps`, `/data/mnl_flp`,
  `/data/mnl_gfc`; `sepolicy/vendor/file_contexts` labels the legacy
  paths `mnld_data_file`/`gps_data_file`/`agpsd_data_file`.

## Conclusion

No tree/kernel code change is warranted for `GET_RTC_FAIL`: it is the
expected log line for a cold receiver indoors without ephemeris.
The report's suggested `ro.gps.clock.type` change is not supported by
the mnld source (output-only prop).

## Device verification checklist (outdoors)

1. Outside with clear sky, mobile data or Wi-Fi on (for EPO download),
   location accuracy = High, wait 1–2 minutes for first fix.
2. Confirm `$GNGGA` fix-quality field ≥ 1 and non-empty latitude/longitude,
   and `dumpsys location` Last Known Locations populated.
3. Confirm log transitions `GET_RTC_FAIL` → `GET_RTC_OK, <drift>, <small age>`
   and `ReportLocation` in `GnssLocationProvider`.
4. If still no satellites outdoors, capture `$GPGSV`/`$GNGSV` counts and
   mnld EPO download lines (`epo_file_download_impl`, `curl_easy_download_epo*`)
   to distinguish antenna/LNA problems from aiding-download failures.
