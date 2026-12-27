# CPH1909 — OPPO A5s (MT6765) LineageOS 17.1 meta repository

XDA-style, GitLab/GitHub-ready orchestration repo for the **OPPO A5s / CPH1909**
(MediaTek MT6765 / Helio P35, 3/4 GB RAM) running **LineageOS 17.1 / Android 10**,
with the ported 4.9.80 kernel branch `lineageos-no-bakasu-susfs`.

This meta repo pins the three content repositories as submodules, tracks
build/verification scripts, manifests, project docs and historical device
evidence. Everything here is static/source work: no device is attached, no ROM
is built or flashed by this export, and no runtime-boot claim is made by the
meta repo itself.

- Device tree: <https://github.com/leonardrua/android_device_oppo_CPH1909>
- Vendor blobs: <https://github.com/leonardrua/android_vendor_oppo_CPH1909>
- Kernel source: <https://github.com/leonardrua/A5S-8.1-kernel-source>

## Repository layout

| Repository | Mounted here at | Contents |
| --- | --- | --- |
| `CPH1909` (this repo) | root | build/verification gates, manifests, docs, evidence |
| `android_device_oppo_CPH1909` | `cph1909-a10/device/oppo/CPH1909` (submodule) | LineageOS 17.1 device tree, overlays, patches, proprietary-files.txt, README |
| `android_vendor_oppo_CPH1909` | `vendor/oppo/CPH1909` (submodule) | stock ColorOS 5.2 (Android 8.1) proprietary blobs and generated vendor makefiles |
| `A5S-8.1-kernel-source` | `cph1909-a10/kernel/oppo/CPH1909` (submodule) | 4.9.80 kernel source, `a46_defconfig`, backported fixes |

`cph1909-a10/vendor/oppo/CPH1909` is a compatibility symlink to the root
`vendor/oppo/CPH1909` submodule.

`.gitmodules` uses relative URLs (`../android_device_oppo_CPH1909`, etc.), so
keeping all four repositories in the same GitLab/GitHub group/namespace lets
submodules resolve both locally and remotely. Submodule gitlinks pin exact
commits recorded in `manifests/pins.json`.

## Clone

```bash
git -c protocol.file.allow=always clone --recursive ../CPH1909
cd CPH1909
git submodule status
```

For a GitHub checkout of all four repos in one namespace:

```bash
git clone --recursive https://github.com/leonardrua/CPH1909.git
```

Optional `repo` local manifest for syncing into a LineageOS 17.1 tree:
`manifests/repos.xml` → `.repo/local_manifests/cph1909.xml`.

## Verification gates (static, no device)

```bash
bash cph1909-a10/tools/build/kernel_precheck.sh
bash cph1909-a10/tools/build/verify_meta.sh
```

`verify_meta.sh` checks submodule pins and cleanliness, device/kernel defconfig
requirements, required kernel fix ancestry, audio-effects and media-profile
cleanups, documentation/manifest presence, JSON/XML syntax and evidence hashes.
It exits 0 on PASS, 1 on FAIL. See `cph1909-a10/docs/BUILDING.md` for details.

## Build (external LineageOS 17.1 tree)

The LineageOS 17.1 / AOSP source tree and Linaro GCC 6.3.1 aarch64 toolchain
are external (CI uses `TOOLCHAIN_DIR=prebuilts/gcc/linux-x86/aarch64/gcc-linaro-6.3.1-2017.05`).
CI builds from `KERNEL_BRANCH=lineageos-no-bakasu-susfs` and
`TARGET_KERNEL_CONFIG := a46_defconfig` (see `BoardConfig.mk:64`):

```bash
source build/envsetup.sh
lunch lineage_CPH1909-userdebug
export LC_ALL=C LANG=C
make -j"$(nproc)" bacon
```

`.github/workflows/*` in the device repo drive CI; do not edit them here.

## Main-repo contents

- `AGENTS.md`, `MEMORY.md`, `PRD.md` — project rules, persistent technical memory, requirements/status.
- `manifests/` — `pins.json`, `repos.xml`.
- `cph1909-a10/docs/BUILDING.md` — gate details, build prerequisites, evidence notes.
- `cph1909-a10/tools/build/` — `verify_meta.sh`, `kernel_precheck.sh`.
- `cph1909-a10/reconstruction/build/` — placeholder for kernel config/flag ledgers.
- `evidence/device-logs/` — captured logcat/dmesg/kmsg text evidence with `SHA256SUMS`.
- `patches/README.md` — index of device patches (actual files live in the device submodule).

## Not included (external / large assets)

- LineageOS 17.1 / AOSP build tree, Linaro GCC toolchain, stock ColorOS firmware
  archives, generated ROM zips, `boot.img`, `system.img` and other multi-hundred-MB
  images. `*.img`/`*.zip` are ignored; host generated images as Release assets or
  use Git LFS, never normal git blobs above GitLab's 100 MB limit.
- No signing keys, tokens, or `.github/workflows/*` copies.

## Status (2026-12-27)

Static checks pass against the pinned HEADs: BPF stats/quota fixes and
`xt_bpf` v1 pinned-program support are in the kernel branch; adbd nonblocking
FFS workaround props are removed (kernel `4fc291340` fixes `USER_DS` in
`ffs_user_copy_worker`); audio effects are enabled with Dirac removed from the
XML; the unused stock `media_profiles.xml` and 0016 TelephonyProvider patch are
removed. The 2026-12-27 on-device status report
(`evidence/status-report-2026-12-27.md`, redacted) led to Indosat 51001
VoLTE/APN + carrier-config fixes in device `50acf46`
(flashlight feature declaration from that commit removed again in `eb2d243`,
FMRadio app removed in `96e8c67` as it does not compile for this tree);
GPS/fingerprint/SMS/deep-sleep items there
still need outdoor/device retests (see `MEMORY.md`). Encryption and SELinux
enforcing remain out of scope.

## Publishing (same namespace as the content repos)

No token is stored in any repo. Create `CPH1909` in the same GitHub/GitLab
namespace as the three content repos so the relative `.gitmodules` URLs resolve,
then push content repos first and the meta repo last:

```bash
for r in android_device_oppo_CPH1909 android_vendor_oppo_CPH1909 A5S-8.1-kernel-source; do
  ( cd "$r" && git push origin HEAD )
done
git push --recurse-submodules=check -u origin main
```

Never commit tokens or signing keys; use a credential helper or CI variable.

## License / disclaimer

Device/vendor code and documentation are provided as-is for personal
non-commercial development. Proprietary blobs under `android_vendor_oppo_CPH1909`
remain the property of their copyright holders (OPPO, MediaTek and others).
No warranty; flash at your own risk.
