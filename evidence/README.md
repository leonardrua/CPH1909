# Evidence

## `device-logs/`

Captured text logs from earlier bring-up/debug sessions on the OPPO A5s
(CPH1909). All files are hash-pinned in `device-logs/SHA256SUMS`.

These are **historical pre-fix logs**: they record failures that motivated the
kernel/device fixes now pinned in `manifests/pins.json` (BPF map open `EINVAL`,
NULL-key iteration `EFAULT`, `Failed set quota rule`, `Remote I/O error`,
VoLTE/APN failures, hotspot NAT failures). They are not post-fix verification.

Binary captures and generated ROM/boot/system images are intentionally not
committed here (see root `.gitignore`).
