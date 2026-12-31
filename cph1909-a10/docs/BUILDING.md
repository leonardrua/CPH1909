# BUILDING.md — CPH1909 build and verification gates

## Prerequisites

- External LineageOS 17.1 / AOSP source tree, repo tool, JDK 8 (for Android 10 builds)
- Linaro GCC 6.3.1 aarch64 toolchain at
  `prebuilts/gcc/linux-x86/aarch64/gcc-linaro-6.3.1-2017.05` (CI)
- Python 3 (JSON/XML checks), coreutils (`sha256sum`)
- No device required for static gates

## Checkout

```bash
git -c protocol.file.allow=always clone --recursive ../CPH1909
cd CPH1909
git submodule status
```

Expected pins (see `manifests/pins.json`):

- `cph1909-a10/device/oppo/CPH1909`: `7487537531372707b1e0de849f3003da0ee22701`
- `vendor/oppo/CPH1909`: `d4258ed30d065018c4f659b3758dcd77e431578d`
- `cph1909-a10/kernel/oppo/CPH1909`: `b24f6d41060b918cd58bca25d9839f24618e746d`

For a `repo` sync into a LOS 17.1 tree, copy `manifests/repos.xml` to
`.repo/local_manifests/cph1909.xml`.

## Static gates

```bash
bash cph1909-a10/tools/build/kernel_precheck.sh
bash cph1909-a10/tools/build/verify_meta.sh
```

`verify_meta.sh` exits 0 only when all of these pass:

1. Submodule gitlinks match HEADs and all worktrees are clean.
2. Device `BoardConfig.mk` selects `a46_defconfig` and the hotspot NAT flag.
3. Audio effects are enabled (`ro.audio.ignore_effects` unset) and Dirac is
   absent from `configs/audio/audio_effects.xml`.
4. Unused stock `media_profiles.xml` is absent from blob extraction and vendor.
5. `a46_defconfig` has `CONFIG_NETFILTER_XT_MATCH_BPF=y`,
   `CONFIG_NETFILTER_XT_MATCH_QUOTA2=y`, `CONFIG_NETFILTER_XT_MATCH_QTAGUID=y`,
   `CONFIG_BPF_SYSCALL=y`, and owner match disabled.
6. Kernel branch contains fixes `90b7988b7`, `4fc291340`, `39b0fe5a5`, `cd90e2f0c`, `b24f6d410`.
7. Required docs/manifests exist; JSON/XML parses; `evidence/device-logs/SHA256SUMS` verifies.

## ROM build (external tree)

```bash
source build/envsetup.sh
lunch lineage_CPH1909-userdebug
export LC_ALL=C LANG=C
make -j"$(nproc)" bacon
```

CI uses `KERNEL_BRANCH=lineageos-no-bakasu-susfs` and
`TARGET_KERNEL_CONFIG := a46_defconfig`. Do not edit
`android_device_oppo_CPH1909/.github/workflows/*` from this meta repo.

## Evidence

Historical pre-fix captures are under `evidence/device-logs/` with SHA256SUMS.
They document the old failures (BPF map `Invalid argument`, iteration `Bad
address`, `Failed set quota rule`, `Remote I/O error`, VoLTE APN issues) but do
not verify the current pinned HEADs on hardware.
