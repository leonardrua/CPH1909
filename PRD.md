# PRD — CPH1909 meta repository

## Document control

| Item | Value |
| --- | --- |
| Project | CPH1909 (OPPO A5s / MT6765) |
| Target OS | LineageOS 17.1 / Android 10 |
| Repository role | Meta/orchestration repo pinning device, vendor and kernel |
| Status | Meta repo created with submodule pins, docs, manifests, tools and evidence |

## 1. Goal

Provide a single, auditable meta repository for the CPH1909 LineageOS 17.1
port: pinned submodules, reproducible local/remote checkout, static
verification gates, persistent project memory and tracked device evidence,
mirroring the multi-repo layout of `mustahil/vivo1601`.

## 2. Scope

In scope:

- Three git submodules (`device`, `vendor`, `kernel`) with relative URLs and
  exact commit pins.
- Compatibility symlink for the reconstruction vendor path.
- `repo` local manifest and `pins.json`.
- `AGENTS.md`, `MEMORY.md`, `PRD.md`, `README.md`, `BUILDING.md`.
- Static verification scripts (`verify_meta.sh`, `kernel_precheck.sh`).
- Tracked text evidence with SHA256SUMS.

Out of scope:

- LineageOS/AOSP source tree, GCC toolchain, stock firmware archives.
- Generated boot/system/ROM images (Release assets / Git LFS only).
- CI workflow files (owned by the device repo).
- Runtime flashing or verification claims without device logs.

## 3. Acceptance criteria

- `git clone --recursive` resolves all three submodules at pinned commits.
- `cph1909-a10/tools/build/verify_meta.sh` exits 0 on the pinned HEADs.
- Every submodule worktree and the meta worktree are clean after commit.
- Documentation matches the actual current config and fix state.

## 4. Status

- [x] Meta repo initialized at `../CPH1909` with three submodules + symlink
- [x] Manifests, docs, verification scripts and evidence imported
- [x] `verify_meta.sh` PASS on pinned HEADs
- [ ] Fresh post-fix device logs to verify BPF quota/data-limit alerts
- [ ] Publish to GitHub/GitLab namespace with sibling repos (relative URLs)
