# AGENTS.md — CPH1909 meta-repo instructions

## Read order

1. `README.md` (this repo's layout, clone and build commands)
2. `AGENTS.md` (this file)
3. `MEMORY.md` (persistent device facts, known fixes and caveats)
4. `PRD.md` (scope, milestones, status)
5. `cph1909-a10/docs/BUILDING.md` and the pinned submodule READMEs

## Documentation discipline

- Every substantial change must update `MEMORY.md`, `PRD.md` and the relevant
  report/doc in the same commit.
- Record whether a result is static or runtime-verified, with date, hashes and
  evidence paths. Do not claim runtime verification without device evidence.
- Update `manifests/pins.json` whenever submodule pins move, and run
  `cph1909-a10/tools/build/verify_meta.sh` before committing.

## Hard rules

- Do not modify `.github/workflows/*` in the device submodule from this repo;
  CI is owned by `android_device_oppo_CPH1909`.
- Keep `CONFIG_NETFILTER_XT_MATCH_QTAGUID=y` and
  `CONFIG_NETFILTER_XT_MATCH_OWNER` disabled (Kconfig mutually exclusive).
- `a46_defconfig` is authoritative for this device; `oppo6765_18511_defconfig`
  is kept in sync for the common MT6765 options.
- Do not commit `.github` tokens, signing keys, stock firmware archives, or
  multi-MB generated images. Use Release assets / Git LFS for images.
- Static evidence (logs, hashes) is not a claim that a build was flashed or
  that a feature works on hardware.
