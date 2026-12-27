#!/usr/bin/env bash
# Quick kernel/device config precheck (no build, no device required).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT"
KER="cph1909-a10/kernel/oppo/CPH1909"
DEV="cph1909-a10/device/oppo/CPH1909"
CFG="$KER/arch/arm64/configs/a46_defconfig"

[ -f "$CFG" ] || { echo "FAIL: missing $CFG"; exit 1; }
[ -f "$DEV/BoardConfig.mk" ] || { echo "FAIL: missing $DEV/BoardConfig.mk"; exit 1; }

echo "kernel branch: $(git -C "$KER" rev-parse --abbrev-ref HEAD)"
echo "kernel HEAD:   $(git -C "$KER" rev-parse --short HEAD)"
echo "device HEAD:   $(git -C "$DEV" rev-parse --short HEAD)"
echo "defconfig:     $(grep '^CONFIG_NETFILTER_XT_MATCH_BPF=' "$CFG")"
echo "qtaguid:       $(grep '^CONFIG_NETFILTER_XT_MATCH_QTAGUID=' "$CFG")"
echo "kernel version:$(head -3 "$KER/Makefile" | tr '\n' ' ')"
echo "target config: $(grep '^TARGET_KERNEL_CONFIG' "$DEV/BoardConfig.mk")"
echo "PRECHECK: PASS"
