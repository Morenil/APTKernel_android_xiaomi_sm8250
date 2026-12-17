# APTKernel build and root integration notes

Kernel base: Linux 4.19, reported as `4.19.157-perf-g045c5942d886`
Supported devices (12): alioth, apollo, cas, cmi, dagu, elish, enuma, lmi,
munch, pipa, psyche, umi.

## Integrated root stack

- **SukiSU-Nova `builtin`** driver in `drivers/kernelsu/`.
  - Upstream: `shirkneko/SukiSU` branch `builtin`, commit
    `5803ed42d1076c18fd4a9a2f8affa24a5fd0876a`.
  - Kernel-reported KSU version: `35192` (set in
    `drivers/kernelsu/kbuild-config/version.mk`).
  - The version is pinned in-tree so builds do not need network access or git
    metadata.
- **SUSFS v2.4.0** (`include/linux/susfs.h`, `fs/susfs.c`).
- **SukiSU-Nova manual/inline hooks** used by the SUSFS inline-hook mode:
  - `fs/exec.c`: `ksu_handle_execveat`, `ksu_handle_post_execveat_sucompat`
  - `fs/open.c`: `ksu_handle_faccessat`
  - `fs/read_write.c`: `ksu_handle_sys_read`
  - `fs/stat.c`: `ksu_handle_stat`, `ksu_handle_vfs_fstat`
  - `drivers/input/input.c`: `ksu_handle_input_handle_event`
  - `kernel/reboot.c`: `ksu_handle_sys_reboot`
  - `kernel/sys.c`: `ksu_handle_setresuid`
  - `fs/namei.c` exports `filename_lookup()` for the hooks above.
- `arch/arm64/configs/vendor/xiaomi/sukisu.config` enables the root stack.
  It is **not** part of the base configuration, so normal builds remain
  vanilla unless the fragment is merged.

## GitHub Actions

Workflow: `.github/workflows/build.yml` — *Build APTKernel (all devices)*.

- Manual run: **Actions → Build APTKernel (all devices) → Run workflow**.
  - `variant=SukiSU`: SukiSU-Nova + SUSFS 2.4.0 inline hooks.
  - `variant=vanilla`: same kernel without KSU/SUSFS (debug/compare build).
- The matrix builds all 12 device codenames in parallel.
- Toolchain: LineageOS `clang-r416183b` + GNU aarch64 binutils.
- `CONFIG_LTO_CLANG` is disabled for CI builds, and
  `CONFIG_LOCALVERSION_AUTO` is disabled so the version string is exact.
- Artifacts per device: `Kernel_<variant>_<device>_<date>_anykernel3_<CRC>.zip`
  plus `.sha256` and the full `.config`; a separate `buildlog-*` artifact holds
  `build.log` and `out/.config`.

The AnyKernel3 package contains **only `Image`**. It keeps the boot image's
existing `dtb`/`dtbo`; it does not write the `dtbo` partition. `ak3/` holds the
AnyKernel3 template, tool binaries, and the per-device/codename lookup table
(`ak3/devices.json`).

## Build order used

1. `vendor/kona-perf_defconfig`
2. merge `vendor/xiaomi/sm8250-common.config`
3. merge `vendor/xiaomi/<device>.config`
4. for `SukiSU`, merge `vendor/xiaomi/sukisu.config`
5. force `CONFIG_LOCALVERSION="-perf-g045c5942d886"`, disable
   `LOCALVERSION_AUTO` and `LTO_CLANG`
6. `make olddefconfig && make Image`

The full commands are in `.github/workflows/build.yml`; the CI step is the
reference implementation. Version values live in `Makefile` (SUBLEVEL 157) and
`CONFIG_LOCALVERSION` in the per-platform config fragments. The empty
`.scmversion` file (and the CI `LOCALVERSION=` pass-through) stops setlocalversion
from appending `+`/`-dirty` when the source is a git checkout.
