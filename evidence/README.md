# Evidence

- `status-report-2026-12-27.md` — redacted on-device feature status report
  for build `20261227` (see correction note at the end of the file).
- `flashlight-qs-tile-2026-12-27.jpg` — device-owner photo showing the QS
  flashlight ("Lampu Senter") tile active, proving torch works in that build.

## `device-logs/`

Captured text logs from earlier bring-up/debug sessions on the OPPO A5s
(CPH1909). All files are hash-pinned in `device-logs/SHA256SUMS`.

These are **historical pre-fix logs**: they record failures that motivated the
kernel/device fixes now pinned in `manifests/pins.json` (BPF map open `EINVAL`,
NULL-key iteration `EFAULT`, `Failed set quota rule`, `Remote I/O error`,
VoLTE/APN failures, hotspot NAT failures). They are not post-fix verification.

Binary captures and generated ROM/boot/system images are intentionally not
committed here (see root `.gitignore`).
