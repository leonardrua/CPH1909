#!/usr/bin/env bash
# CPH1909 meta-repo gate: verify submodule pins, configs, patches, docs and evidence.
# Static checks only: no device attached, no ROM build, no flash claim.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT"

FAIL=0
pass() { echo "PASS: $*"; }
fail() { echo "FAIL: $*"; FAIL=1; }

DEV="cph1909-a10/device/oppo/CPH1909"
VEN="vendor/oppo/CPH1909"
KER="cph1909-a10/kernel/oppo/CPH1909"

require_file() {
    if [ -f "$1" ]; then pass "file $1"; else fail "missing file $1"; fi
}

# 1. Submodule pins and clean worktrees
for p in "$DEV" "$VEN" "$KER"; do
    pin=$(git ls-tree HEAD "$p" | awk '{print $3}')
    head=$(git -C "$p" rev-parse HEAD)
    if [ "$pin" = "$head" ]; then pass "pin $p $head"; else fail "pin drift $p: tree=$pin head=$head"; fi
    if [ -z "$(git -C "$p" status --porcelain)" ]; then pass "clean $p"; else fail "dirty submodule $p"; fi
done
if [ -z "$(git status --porcelain --ignore-submodules=all)" ]; then pass "clean meta worktree"; else fail "dirty meta worktree"; fi

# 2. Device configuration
if grep -q '^TARGET_KERNEL_CONFIG := a46_defconfig$' "$DEV/BoardConfig.mk"; then
    pass "device TARGET_KERNEL_CONFIG=a46_defconfig"
else
    fail "device TARGET_KERNEL_CONFIG mismatch"
fi
if grep -q '^TARGET_IGNORES_FTP_PPTP_CONNTRACK_FAILURE := true$' "$DEV/BoardConfig.mk"; then
    pass "device hotspot NAT flag"
else
    fail "device hotspot NAT flag missing"
fi
if grep -q '^ro.audio.ignore_effects=' "$DEV/vendor.prop"; then
    fail "audio effects still ignored"
else
    pass "audio effects enabled"
fi
if grep -qi 'library name="dirac"' "$DEV/configs/audio/audio_effects.xml"; then
    fail "Dirac still present in audio_effects.xml"
else
    pass "Dirac absent from audio_effects.xml"
fi
if [ -f "$VEN/proprietary/vendor/etc/media_profiles.xml" ]; then
    fail "unused vendor media_profiles.xml still present"
else
    pass "vendor media_profiles.xml removed"
fi
if grep -q '^vendor/etc/media_profiles.xml$' "$DEV/proprietary-files.txt"; then
    fail "vendor media_profiles.xml still extracted"
else
    pass "blob extraction list clean"
fi
if grep -q 'Indosat IMS 51001' "$DEV/configs/apns-custom.conf" && \
   grep -q 'mcc="510" mnc="01"' "$DEV/overlay/packages/apps/CarrierConfig/res/xml/vendor.xml"; then
    pass "Indosat 51001 IMS APN + carrier VoLTE config"
else
    fail "Indosat 51001 VoLTE/APN config missing"
fi
if grep -q 's_otg_switch = true' "$KER/drivers/power/supply/mediatek/charger/mtk_chg_type_det.c" && \
   grep -qx 'persist.sys.oppo.otg_support=true' "$DEV/vendor.prop"; then
    pass "OTG enabled (kernel otg_switch default + stock prop)"
else
    fail "OTG gate still disabled"
fi
if python3 - "$DEV/configs/audio/audio_effects.xml" <<'PY' >/dev/null 2>&1
import sys, xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
def ln(tag): return tag.split('}')[-1]
libs = [el.get('path') for el in root.iter() if ln(el.tag) == 'library']
assert libs and all('/' not in p for p in libs), "library paths must be bare names"
PY
then
    pass "audio_effects.xml library paths are bare names"
else
    fail "audio_effects.xml library paths must be bare names"
fi
if python3 - "$DEV/configs/audio/audio_policy_configuration.xml" <<'PY' >/dev/null 2>&1
import sys, xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
def ln(tag): return tag.split('}')[-1]
for el in root.iter():
    if ln(el.tag) == 'devicePort':
        t = el.get('type') or ''
        profiles = [c for c in el if ln(c.tag) == 'profile']
        if 'AUDIO_DEVICE_OUT_BLUETOOTH_SCO' in t:
            assert profiles and all('AUDIO_CHANNEL_OUT_MONO' in (p.get('channelMasks') or '') for p in profiles)
        if t == 'AUDIO_DEVICE_IN_BLUETOOTH_SCO_HEADSET':
            assert profiles and all('AUDIO_CHANNEL_IN_MONO' in (p.get('channelMasks') or '') for p in profiles)
PY
then
    pass "audio_policy_configuration.xml BT SCO masks are valid"
else
    fail "audio_policy_configuration.xml BT SCO masks invalid"
fi
if grep -q '^#define DISABLE_WBS' "$DEV/bluetooth/bdroid_buildcfg.h" && \
   grep -q '^#define BTM_SCO_ENHANCED_SYNC_ENABLED FALSE' "$DEV/bluetooth/bdroid_buildcfg.h"; then
    pass "Bluetooth SCO CVSD/legacy workarounds configured"
else
    fail "Bluetooth SCO build config missing"
fi
if grep -q '@1.3::IMtkRadioEx/imsSlot1' "$DEV/manifest.xml" && \
   grep -q '@1.4::IRadio/imsAospSlot1' "$DEV/manifest.xml" && \
   [ -f "$VEN/proprietary/vendor/lib64/vendor.mediatek.hardware.mtkradioex@1.3.so" ] && \
   [ -f "$VEN/proprietary/vendor/lib64/librilfusion.so" ] && \
   [ ! -e "$VEN/proprietary/vendor/lib64/vendor.mediatek.hardware.radio@2.7_vendor.so" ]; then
    pass "donor Android 10 RIL (mtkradioex/imsSlot) declared and shipped"
else
    fail "donor RIL mtkradioex manifest/vendor mismatch"
fi
if grep -q '^persist.vendor.radio.msimmode=dsds' "$DEV/vendor.prop" && \
   grep -q '^ro.vendor.mtk_md1_support=9' "$DEV/vendor.prop" && \
   grep -q '^persist.vendor.mtk_ct_volte_support=3' "$DEV/vendor.prop"; then
    pass "donor RIL vendor-namespace props present"
else
    fail "donor RIL vendor-namespace props missing"
fi
if ! grep -q 'libims_abi_v28' "$DEV/device.mk" && [ ! -d "$DEV/compat/ims_abi" ]; then
    pass "libims_abi shim dropped (donor socketwrapper)"
else
    fail "libims_abi shim still present"
fi
if grep -q 'Jio IMS 405840' "$DEV/configs/apns-custom.conf"; then
    pass "Jio IMS APNs present"
else
    fail "Jio IMS APNs missing"
fi
if grep -q 'FMRadio' "$DEV/device.mk"; then
    fail "FMRadio app packaged (does not compile for this tree)"
else
    pass "FMRadio app absent"
fi
if [ ! -f "$DEV/configs/permissions/android.hardware.flashlight.xml" ] && \
   ! grep -q 'android.hardware.flashlight.xml' "$DEV/device.mk"; then
    pass "flashlight feature declaration removed (torch works without it)"
else
    fail "flashlight feature declaration still present"
fi
if [ -f evidence/status-report-2026-12-27.md ] && \
   ! grep -qE 'JVMRQWPNAQNRCIWK|89620160002888223295' evidence/status-report-2026-12-27.md; then
    pass "status report imported (redacted)"
else
    fail "status report missing or unredacted"
fi

# 3. Kernel configs and required fixes
for cfg in CONFIG_NETFILTER_XT_MATCH_BPF=y CONFIG_NETFILTER_XT_MATCH_QUOTA2=y \
           CONFIG_NETFILTER_XT_MATCH_QTAGUID=y CONFIG_BPF_SYSCALL=y; do
    if grep -qx "$cfg" "$KER/arch/arm64/configs/a46_defconfig"; then
        pass "a46_defconfig $cfg"
    else
        fail "a46_defconfig missing $cfg"
    fi
done
if grep -qx '# CONFIG_NETFILTER_XT_MATCH_OWNER is not set' "$KER/arch/arm64/configs/a46_defconfig"; then
    pass "a46_defconfig owner match disabled (qtaguid compatible)"
else
    fail "a46_defconfig owner/qtaguid conflict"
fi
for sha in 90b7988b7 4fc291340 39b0fe5a5 cd90e2f0c b24f6d410; do
    if git -C "$KER" merge-base --is-ancestor "$sha" HEAD 2>/dev/null; then
        pass "kernel fix $sha"
    else
        fail "kernel fix $sha missing"
    fi
done

# 4. Documentation, manifests and evidence
for f in README.md AGENTS.md MEMORY.md PRD.md .gitmodules \
         manifests/pins.json manifests/repos.xml \
         cph1909-a10/docs/BUILDING.md evidence/README.md \
         evidence/gps-get-rtc-fail-analysis.md \
         "$DEV/README.md" "$KER/Makefile"; do
    require_file "$f"
done
if (cd evidence/device-logs && sha256sum -c --status SHA256SUMS); then
    pass "evidence/device-logs SHA256SUMS"
else
    fail "evidence/device-logs SHA256SUMS mismatch"
fi
if python3 - <<'PY' >/dev/null 2>&1
import json, xml.etree.ElementTree as ET
json.load(open('manifests/pins.json'))
ET.parse('manifests/repos.xml')
ET.parse('cph1909-a10/device/oppo/CPH1909/configs/audio/audio_effects.xml')
ET.parse('cph1909-a10/device/oppo/CPH1909/configs/media/media_profiles_V1_0.xml')
PY
then
    pass "JSON/XML syntax"
else
    fail "JSON/XML syntax"
fi

echo "---"
if [ "$FAIL" -eq 0 ]; then echo "VERIFY_META: PASS"; else echo "VERIFY_META: FAIL"; fi
exit "$FAIL"
