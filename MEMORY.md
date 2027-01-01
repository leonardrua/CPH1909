# MEMORY — CPH1909 persistent technical memory

## Target identity

| Item | Value |
| --- | --- |
| Device | OPPO A5s / CPH1909 (MT6765 / Helio P35), `a46` board |
| RAM | 3/4 GB (not low-RAM) |
| OS | LineageOS 17.1 / Android 10 (`QQ3A.200805.001`) |
| Stock | ColorOS 5.2 / Android 8.1 blobs, FCM 2, sepolicy 27.0 |
| Kernel | 4.9.80, branch `lineageos-no-bakasu-susfs`, `a46_defconfig` |
| Toolchain | Linaro GCC 6.3.1 aarch64-linux-gnu (CI) |

## Pinned content repos (2026-12-27)

- `android_device_oppo_CPH1909`: `8df2ac9` — audio effects enabled, Dirac
  removed from XML, 0016 patch and stock `media_profiles.xml` entry removed;
  Indosat 51001 IMS APN + carrier config added (see
  device-logs status report actions below); BT SCO policy/codec fix;
  donor RIL manifest (mtkradioex) + Jio IMS APNs.
- `android_vendor_oppo_CPH1909`: `5e99c8b` — unused
  `vendor/etc/media_profiles.xml` blob removed; donor Android 10 fusion
  RIL replacing the stock 8.1 RIL; donor system VT natives replacing
  the stock 8.1 leftovers.
- `A5S-8.1-kernel-source`: `b24f6d4` — `xt_bpf` v1 pinned-path support,
  `CONFIG_NETFILTER_XT_MATCH_BPF=y`, `xt_quota2` uevent alerts + lock fix,
  NULL-key `map_get_next_key` (`90b7988`), FFS AIO `USER_DS` fix (`4fc291340`),
  OTG `otg_switch` default-on (`b24f6d4`).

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
  `audio.primary.mt6765.so`. AudioFX initially failed to create the
  Equalizer (`status: -2`, `logcat_audiofx_20261227.txt`) because the XML
  used absolute `.conf`-style library paths; the XML loader prefixes paths
  with `LD_EFFECT_LIBRARY_PATH`, so only bare file names resolve (fixed in
  device `8247f9e`).
- **Media profiles**: device copy `configs/media/media_profiles_V1_0.xml`
  installed as `/vendor/etc/media_profiles_V1_0.xml` (Android 10 search path,
  `media.settings.xml` override); stock vendor `media_profiles.xml` removed.
- **Hotspot NAT**: `TARGET_IGNORES_FTP_PPTP_CONNTRACK_FAILURE := true`
  omits the two CT helper rules this kernel lacks.

## On-device status report (2026-12-27)

`evidence/status-report-2026-12-27.md` (redacted import of the deviceowner's
feature-status report for build `20261227`) found 23 features working,
5 limited (FM, GPS, SMS, fingerprint, deep sleep) and 4 broken (encryption,
VoLTE, flashlight, SELinux enforcing).

Applied from that report (device `50acf46`):

- **VoLTE on Indosat 51001**: added `Indosat IMS 51001` APN and
  `carrier_volte/vt_available=true` for 510/01 (previously Airtel-only);
  the report showed `mVopsSupport=1` but an empty IMS capability request and
  no IMS PDN on Indosat.
- **FM**: HAL + MT6631 driver present but no FM app ships; the LineageOS
  `FMRadio` app does not compile for this tree (tried in `50acf46`, removed
  in `96e8c67`), so FM remains without UI until that is resolved.
- **Flashlight**: actually working in the 20261227 build — QS panel photo
  (`evidence/flashlight-qs-tile-2026-12-27.jpg`) shows the "Lampu Senter"
  tile in its active state. The status report's ❌ was based on the missing
  legacy `dumpsys torch` service (not present on Android 10, where torch goes
  through `CameraManager.setTorchMode`) and the disabled Camera2-app flash
  toggle. The `android.hardware.flashlight` feature declaration briefly
  added in `50acf46` was removed again in `eb2d243` — the tile works
  without it in the 20261227 build.

Not code-fixed here (documented, need device retest):

- **GPS `GET_RTC_FAIL`**: analyzed 2026-12-27
  (`evidence/gps-get-rtc-fail-analysis.md`, sources searched via `gh` +
  web). The log line is mnld's else-branch when libmnl has no receiver
  RTC drift/age yet — a symptom of cold-start/no-fix (indoor tests),
  not a kernel RTC bug: mnld never opens `/dev/rtc*`, the Dec 24 log
  shows `GET_RTC_OK` when the receiver had time info, EPO aiding is
  default-on, and `gps.clock.type` is an output-only prop mnld sets
  itself. No code change; verify outdoors (`$GNGGA` quality ≥ 1).
- **Fingerprint enrolment**: correctly redirects to lockscreen setup first;
  needs PIN/pattern + physical finger to verify the Egis HAL end-to-end.
- **SMS default app**: `sms_default_application=null` was restored by the
  tester after verification; check RoleManager default on a clean first boot.
- **Deep sleep**: USB-connected tests cannot reach `suspend_stats success>0`;
  needs a disconnected ping/suspend-stats retest.
- **Encryption / SELinux enforcing**: deliberately out of scope for now.

## USB OTG

Host mode was dead because the OPPO kernel gates IDDIG interrupts behind
the power_supply `otg_switch` property (default false; only ColorOS's
Settings toggle flipped it via `persist.sys.oppo.otg_support`).
`mt_usb_ext_iddig_int()` swallowed interrupts while the gate was off.
Fixed by defaulting `s_otg_switch=true` in the kernel (`b24f6d4`) and
setting `persist.sys.oppo.otg_support=true` in `vendor.prop` (`8224b4a`)
for stock parity. Kernel HDRC host driver, DTS `otg_iddig`, and the
`android.hardware.usb.host` feature were already present.

## Bluetooth call audio

User report (2026-12-29): with a Bluetooth headphone connected, calls showed
Bluetooth connected but sound stayed on the phone.

Root-cause analysis (static):
- Android 10 `AudioPolicyManager` builds BT SCO ports from the vendor policy
  XML. Stock `/vendor/etc/audio_policy_configuration.xml` declared
  `AUDIO_CHANNEL_OUT_STEREO` for the BT SCO output ports and even for the
  BT SCO Headset Mic input port; AOSP reference uses `AUDIO_CHANNEL_OUT_MONO`
  and `AUDIO_CHANNEL_IN_MONO` (the output mask on an input port is a known
  LineageOS bug pattern, see LineageOS issues #10388/#10389).
- The MTK audio HAL routes BT SCO through software CVSD/BTCVSD (kernel
  `CONFIG_SND_SOC_MTK_BTCVSD=y`, `BTCVSD_Playback`/`BTCVSD_Capture` DAI links
  present; `libbluetooth_mtk_pure.so` `audio_conf_map` maps 0x6765 to
  `CVSD_REMOVAL`). The AOSP 10 HFP AG stack defaults to mSBC + enhanced
  Setup Synchronous Connection, which MTK combo firmware can reject; on SCO
  failure AudioService leaves the call on the phone route.

Fix (device `949e57f`):
- Ship `configs/audio/audio_policy_configuration.xml` (stock copy) with BT SCO
  output masks MONO and BT SCO headset mic IN_MONO, installed before the
  vendor copy in `device.mk`.
- `bluetooth/bdroid_buildcfg.h`: use Android 10 macro names
  (`DISABLE_WBS TRUE`, `BTIF_HF_WBS_PREFERRED FALSE`) and
  `BTM_SCO_ENHANCED_SYNC_ENABLED FALSE` (the stock `BTIF_HF_WBS_PREFERRED`
  alone only affects HFP client, not AG).

Needs device verification: place a call with BT headset and check
`AudioALSA*` logs show `bt_device_on = 1` and SCO output; audio should be in
headset. If hardware rejects even legacy SCO, next step is capturing
`adb logcat -b all | grep -E 'HeadsetStateMachine|BluetoothAudio|bta_ag|AudioPol|Audioalsa|AudioALSA'`
during a call.

## IMS never registers (NoSuchElementException / RADIO_NOT_AVAILABLE)

User report (2026-12-30, Jio SIM): IMS Registration "Not Registered", VoLTE
Unavailable, calls fail (Jio is VoLTE-only). Logcat: `IMS_RILA:
getMtkRadioProxy getService/setResponseFunctions:
java.util.NoSuchElementException`, `ImsConfig getProvisionedValue(25)` →
`RADIO_NOT_AVAILABLE`; IMS PDN state shows APN type `ims` with null APN.
`com.mediatek.ims` and all volte daemons were running, props correct.

Root cause: the donor Android 10 `com.mediatek.ims` queries
`vendor.mediatek.hardware.mtkradioex@1.0::IMtkRadioEx` on instance
`imsSlot1`, but the shipped stock **8.1** RIL (`librilfusion` +
`vendor.mediatek.hardware.radio@2.x`) registers no mtkradioex service and
the manifest declared only radio@1.1 / imsa / radio_tc1. Earlier ports
swapped in the donor IMS APK + volte daemons but kept the 8.1 RIL, so IMS
provisioning could never reach the modem.

Fix (device `8f1b659`/`e4376e9`, vendor `66b8765`/`d4258ed`): kang the matching donor Android
10 RIL set from the same RMX1941 dump — `mtkfusionrild`, `libmtk-ril`
(AT+EAIC=3 patched; Android 10-native Parcel, old ABI patches retired),
`librilfusion`, `libmtk*` closure, `mtkradioex@1.0`–`1.3`,
`radio_op@1.1`–`2.0` (64-bit only) — with donor `mtkrild.rc` as
`vendor.ril-daemon-mtk` (plus legacy `ril.mtk` trigger and
`vendor.ril.mtk=1` prop). Manifest now declares radio@1.2/1.4
(`imsAospSlot1`…), `radio.config@1.1`, mtkradioex@1.3 (`imsSlot1`…) and
radio_op@2.0; stock radio@2.x/imsa/tc1 entries removed. `libsysenv.so` kept
stock (donor drops `sysenv_set_in_user` used by `sysenv_daemon`; donor RIL
needs no new-only libsysenv symbols — ABI/symbol audit 2026-12-30: all
imported blobs are ELF64 AArch64 API-29, version needs only
LIBC/LIBLOG, system-lib deltas vs old set are VNDK-Q libs LOS 17.1 ships;
`libratconfig` donor is a strict symbol superset). Jio IMS APNs
(MCC 405) added to `apns-custom.conf` (were missing).

Update 2026-12-31 (user log `ALL_in_one_log_(VoLTE & Incoming Call).txt`,
Airtel 40551 SIM): IMS still not registered — `ImsPhone.isVolteEnabled()=
false`, IMS service state OUT_OF_SERVICE/UNKNOWN, IMS APN `ims` never
enabled (Airtel IMS 40551 APN exists in DB), no `RADIO_NOT_AVAILABLE` /
`NoSuchElementException` anymore. Capture buffers rotated: main retained
only from 12:53:50, radio from 12:36:55 — boot-time IMS app/ImsConfig
logs are lost, so the failing link is not visible in this log.

Static audit (baksmali of donor `ImsService.apk` + objdump):
- Provision path: framework `ImsConfigImpl` → `MtkImsService` →
  `ImsConfigController.getProvisionedValue` (10 s wait) →
  `ImsRILAdapter.getImsCfgProvisionValue` → `IMtkRadioEx` on `imsSlotN`
  (`MtkImsManagerEx`/`ImsCommonUtil.supportMdAutoSetupIms()` =
  `ro.vendor.md_auto_setup_ims==1` ✓ set) → librilfusion
  `mtkRadioEx::getProvisionValueResponse` → `libmtk-ril`
  `RtcImsConfigController::getProvisionValue` → modem `AT+EIMS*`.
  All handlers present in donor blobs.
- `RilOpProxy: dlopen failed in libmtk-rilop.so: (null)` spam is the
  `isOMSupport()` path (`persist.vendor.operator.optr` unset → returns
  true → misleading log), not a dlopen failure: `initOpLibrary`/
  `registerOpService` are unconditional in `RIL_startEventLoop`/
  `RIL_register`, `libmtk-rilop.so` exports plain `registerOpService`,
  deps/symbols all resolve. APK contains no `radio_op`/`OpImsRILd`
  strings at all — IMS app does not call IRadioOp directly.
- IImsa HIDL: no binary registers it (donor manifest lacks imsa too;
  ImsaProxy failure is expected, socket fallback `VaSocketIO` used).
- Carrier overlay correct for 40551 (`carrier_volte_available_bool`,
  APN, `config_carrier_volte_available`).

Update 2026-12-31 later: user supplied `ims_check.txt` +
`volte_only.txt` — both are logcat-only (no dumpsys/lshal/getprop
sections), same rotated buffers (main from 12:53:50). IMS app emits
zero logs because its logging is gated: `ImsConfigAdapter` DEBUG =
(eng build) || `persist.vendor.log.tel_dbg==1`; userdebug + unset prop
= silent. Still `isVolteEnabled()=false` at 13:17/13:25, IMS APN found
but never enabled.

Awaiting decisive runtime evidence: set
`persist.vendor.log.tel_dbg=1`, reboot, then capture
`dumpsys ims` (provisioned values + feature states),
`lshal | grep -i radio`, `getprop persist.vendor.operator.optr`,
and a fresh boot `logcat -b main,radio,system` before rotation.

System-side VT stack completed 2026-12-31 (device `11123f3`, vendor
`32fedbf`): the remaining stock API-27 system libs (`libcomutils`,
`libimsma_{adapt,rtp,socketwrapper}`, `libsignal`,
`libvt_avsync`, system `videotelephony@1.0` client libs) are now donor
QP1A builds — symbol-audited chain `vtservice` → `libmtk_vt_service`
→ `libimsma` → `{sink,source,rtp,comutils,signal}` (remaining UNDs are
system/`libvcodec_cap` only); `vtservice`/`vt_wrapper` were already
donor-identical. Donor `libimsma_socketwrapper` links `libnetd_client`
directly (no HTTPBase UNDs), so `libims_abi_v28{,_system}` dropped:
packages, `compat/ims_abi/`, extract fixup and docs removed; final
tree scan shows zero `libims_abi` DT_NEEDED references.
`libvtservice_abi_v28` kept (stock `libstagefright_wfd_mtk`/
`libmtkavenhancements` still consume it). Graphics closure libs stay
stock (serve stock vendor graphics; not DT_NEEDED by donor VT libs).
`libsysenv_system` was briefly swapped with the rest, then restored to
stock (vendor `f4aa007`, device `9ca5c91`): its only consumer
`libshowlogo` takes zero symbols from it (presence-only DT_NEEDED,
disasm-verified; it defines its own fs_mgr copy), so either build is
behavior-identical and stock deps (`libshim_showlogo`, `libbase-v28`)
are all present. The P-Salik "QP1A" dump's system partition turned out
to be SDK33/coral-derived (hence API30 notes on the VT libs kang'd
from it); the 8 API30 libs were replaced with Mediatek-leaks C.55
(SDK29) builds (vendor `5e99c8b`, device `8df2ac9`), symbol-audited
(tree `libmtk_vt_service` UNDs ⊆ C.55 `libimsma`; C.55
`libsource`/`libsink` no longer NEED `libvtservice_abi_v28`).

## Framework patches 0008/0010/0011 vs donor Android 10 RIL (objdump audit)

- **0008 (empty logical modem ID) — removed in device `cad201c`.** Old
  `libmtk-ril` has no `RfxRilUtils::getLogicalModemId` and zero-fills the
  capability struct UUID. Donor adds it (`0x1cb1b8`: major-SIM-aware index
  + `__vsprintf_chk` format `modem_sys%d_ps%d`), called from
  `requestGetRadioCapability`, `sendRadioCapabilityURC` and
  `getHardwareConfig` — distinct non-empty IDs, so ProxyController's
  duplicate check passes unaided. `librilfusion`
  `convertRilRadioCapabilityToHal` is byte-identical old vs donor.
  Framework chain verified: `mNewLogicalModemIds` comes from
  `Phone.getModemUuId()` (GET response). Patch deleted (CI glob-applies
  `patches/*.patch`, no workflow change needed).
- **0010 (skip no-op capability revert) — keep as guard.** Donor
  `sendRadioCapabilityURC` (`0x264268`) → `obtainUrc(0xcd1f)` →
  `responseToRilj`; `librilfusion` `radioCapabilityIndicationInd`
  (`0x98988`, registered, vtable `+0x1a0` call) delivers
  `radioCapabilityChanged` on the @1.4 service the framework now
  registers functions on. With START fixed at source (0008 root cause),
  transactions should complete via notification (session check in
  `onNotificationRadioCapabilityChanged`) and never reach the timeout
  revert. Patch only activates on that timeout path — zero cost on the
  success path, insurance against an AT+EFUN reset loop if any stall
  remains. Not removed.
- **0011 (ecclist `;` parsing + drop `08`) — still needed, keep.** Donor
  `parseSimEcc` (`0x281c48`) still writes `ril.ecclist1` as
  `number,mcc;` (`%s,%s;` format strings, unchanged from old). Donor
  adds the HAL 1.4 path (`updateEmergencyNumber` → `responseToRilj`;
  `librilfusion` `emergencyNumberListInd` `0x9a298`, registered), but Q
  `EmergencyNumberTracker` falls back to the ecclist property whenever
  the radio list is empty (boot window, no-SIM slot), and the hardcoded
  `08` no-SIM list is framework-only code no RIL can fix. Note
  `ecc_list.xml` itself contains `Ecc="08" Condition="0"` (no-SIM only);
  donor `XmlEccNumberSource` parses Condition, verify on device that
  08-prefixed dialing works with SIM inserted.

## RIL properties: stock vs donor namespace

Strings audit of old (8.1) vs donor (A10) `librilfusion`/`libmtk-ril`
reads (159 vs 196 prop names, 9 common): donor moved everything to the
vendor namespace — `ril.*`→`vendor.ril.*`,
`persist.radio.*`→`persist.vendor.radio.*`, `ro.mtk_*`→`ro.vendor.mtk_*`,
`persist.mtk_*`→`persist.vendor.mtk.*`. Stock-name settings in
`vendor.prop` are ignored by the donor blobs (framework may still read
some, e.g. `persist.radio.multisim.config`).

Fixed in device `2692615`: added the 18 boot props the donor
`build.prop` sets and the donor RIL reads (fd counters, `msimmode=dsds`,
`mtk_dsbp_support`, ps2/ps3 RAT, `ro.vendor.mtk_data_config/embms/
external_sim*/fd/md1_support=9/sim_card_onoff/hot_swap/world_phone`,
`ro.vendor.radio.max.multisim`) plus vendor mirrors of
`ril_mode/rild_read_imsi/md_world_mode/modem_monitor/smart.data.switch`.
Value alignments: `persist.vendor.mtk_ct_volte_support` 1→3 (enum per
disasm: `isCtVolteSupport` cmp `'1'`, `isCtMixVolteSupport` `'2'`,
`isHvolteSupport` `'3'` — donor value enables HVoLTE RAT-switch path);
RAT strings `Lf/Lt/W/T/G`→`Lf/Lt/W/G` (donor, no TD-SCDMA; `Lt` retained
so `MtkImsManager.isLteSupported` still passes).

## Evidence

`evidence/device-logs/` holds captured logcat/dmesg/kmsg text from the
pre-fix bring-up sessions (`all_logcat.txt`, `hotspot_logcat.txt`,
`volte_logcat.txt`, `volte_test.txt`, `dmesg.txt`, `kmsg.txt`, etc.) with
`SHA256SUMS`. They are historical evidence, not post-fix verification.
