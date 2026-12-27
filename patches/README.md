# Patches

The authoritative source-build patches live inside the device submodule under
`cph1909-a10/device/oppo/CPH1909/patches/` (0015 is the `system/bpf`
BPF_F_RDONLY fallback; 0016 was removed). Kernel patch/fix history lives in the
kernel submodule (`cph1909-a10/kernel/oppo/CPH1909`).

This directory exists for parity with the `vivo1601` layout; do not duplicate
patch files here (submodule copies avoid drift).
