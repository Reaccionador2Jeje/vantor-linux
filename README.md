# VANTOR Linux

<p align="center">
  <img src="https://raw.githubusercontent.com/Reaccionador2Jeje/vantor-linux/main/assets/branding/vantor-mark.svg" alt="VANTOR Linux official emblem" width="180" />
</p>

**ONE SYSTEM. EVERY GENERATION.**

VANTOR is an independent Linux distribution project built from source rather than derived from an existing distribution.

> **Status: experimental — Genesis 0.1.0.** An earlier x86_64 CI build produced an ISO that reached the Live shell in QEMU. This is not proof that the latest build, physical hardware, or an installed system boots. Do not use VANTOR on a production system or valuable data.

## Try VANTOR first

1. Open the [x86_64 ISO build workflow](../../actions/workflows/build-image.yml) and select a successful run. Its ISO is an Actions artifact, subject to expiration and GitHub's download requirements.
2. Check that the corresponding [QEMU boot test](../../actions/workflows/test-image-qemu.yml) also succeeded for that build. A successful build alone does not prove it boots.
3. Download the artifact and try the ISO in an isolated virtual machine. For Android, see the [Limbo guide](docs/testing-limbo.md). Back up data and avoid attaching important disks.
4. The [installer guide](docs/installer.md) describes the experimental full-screen installer and its limits. It can prepare an explicitly selected disk only after an exact destructive confirmation; review the warning and protect existing data before any disk operation. Current Live images still do not bundle the GRUB tools needed to finish bootloader installation. A complete installed-system boot has not been validated.

The i486 Legacy image has a separate [build workflow](../../actions/workflows/build-legacy-image.yml); its boot and real-hardware compatibility are not yet confirmed. The earlier successful [x86_64 build](../../actions/runs/46091676515) and [QEMU test](../../actions/runs/46092967766) are historical results, not a guarantee for subsequent commits.

## Official identity

The official identity uses a metallic V emblem and cyan orbital ring, with a deep-space navy interface palette. The source of truth is [assets/branding/theme.json](assets/branding/theme.json), with reusable CSS tokens in [assets/branding/theme.css](assets/branding/theme.css). Read the [visual identity guide](docs/branding.md).

The primary edition is **VANTOR Minimal**. Its build pipeline combines VANTOR identity, root and Live accounts, static sudo, Nyan, diagnostics and a native text-mode installer with BusyBox and OpenRC. The installer is early-stage and requires a mounted target; see its guide for the actual capabilities and limitations.

## Project goals

- Build an independent x86_64 Linux system from source, with clear and reproducible inputs.
- Make testing, installation and administration approachable without sacrificing control.
- Automate validation and builds with GitHub Actions.
- Develop a minimal bootable image before adding a desktop environment.
- Maintain separate x86_64 and low-resource i486 Legacy kernel profiles; expand to AArch64 only after these are reproducible.

## Hardware generations

VANTOR Minimal targets modern x86_64 computers and a separate 32-bit i486 Legacy profile. Linux 6.1.193 is pinned for the legacy kernel because the 6.18 line no longer supports 486 CPUs. 386/286/8086 systems are not supported by this Linux build. The i486 path has a separate static BusyBox build and Nyan package publication workflow. Build with `make rootfs-legacy`, `make busybox-legacy` and `make image-legacy`; the complete pipeline creates `output/vantor-minimal-0.1.0-i486.iso`. Boot validation is still pending. See [hardware compatibility](docs/hardware-compatibility.md).

## Initial technical direction

| Area | Initial choice |
|---|---|
| Target | x86_64 |
| Kernel | Upstream Linux |
| C library | glibc |
| Toolchain | GNU Binutils + GCC |
| Minimal userspace | BusyBox |
| Init and service manager | OpenRC is mandatory for all editions; BusyBox remains for bootstrap and recovery |
| Privilege delegation | Upstream sudo 1.9.17p2, statically linked for x86_64 and i486 |
| Build environment | GitHub Actions |
| Android VM test app | Limbo PC Emulator (QEMU engine) |

These project choices do not imply every component has been validated on every target.

## Repository layout

- `assets/branding/` — official logo and shared visual design tokens
- `boot/branding/` — boot identity integration contract
- `build/config/` — versioned build configuration
- `build/scripts/` — build and validation scripts
- `docs/` — architecture, branding, and development notes
- `docs/device-manager.md` — VANTOR Device Manager commands and safety boundaries
- `kernel/` — kernel configuration and integration
- `packages/` — package metadata and recipes
- `rootfs/` — root filesystem skeleton documentation
- `tests/` — automated tests
- `tools/` — developer utilities

## Developer getting started

Check host tools and run repository checks:

```bash
bash tools/check-host.sh
make check
```

Create the root filesystem skeleton with `make rootfs`. It is written to `build/work/rootfs`; this step alone does not build a bootable image. The complete x86_64 pipeline is `make image`, which builds the kernel and userspace, assembles the initramfs and creates the ISO. See the build scripts and [QEMU workflow](.github/workflows/test-image-qemu.yml) for dependencies and validation; a successful local build still needs a boot test.

## Android / Termux testing

VANTOR has an ARM64 userspace target for Termux + PRoot. Android supplies the kernel; this target packages VANTOR identity and static BusyBox for shell and userspace testing. It does not boot the VANTOR kernel or replace Limbo for ISO/GRUB/initramfs validation. See [VANTOR on Termux](docs/termux.md). The ARM64 rootfs is built by `.github/workflows/build-termux.yml`; Docker Hub publishing is optional and requires repository secrets.

## VANTOR Desktop

The first VANTOR Desktop Genesis shell is under `desktop/`. It uses an intentionally light X11 stack (Openbox, tint2 and xterm) with VANTOR's own session launcher, keyboard shortcuts, menu and navy/cyan panel configuration. The graphical packages are tracked as planned Nyan packages and are not yet included in the Minimal ISO. See [VANTOR Desktop](desktop/README.md).

## Toolchain and emulator development

The first x86_64 cross-toolchain plan is documented in [docs/toolchain.md](docs/toolchain.md). The initial Linux kernel baseline is 6.18.65, with its build contract and QEMU driver profile documented in [docs/kernel.md](docs/kernel.md). Android VM testing is documented in [docs/testing-limbo.md](docs/testing-limbo.md); Limbo PC Emulator is the selected manual test target. Initial build scripts exist for Binutils pass 1 and GCC pass 1, with a manual [GitHub Actions toolchain workflow](.github/workflows/toolchain.yml).

Upstream candidates are recorded in `build/sources/sources.json`; selected sources must have verified digests before download/build automation can use them. `make sources-ready` checks pinned sources; `make fetch-sources` verifies digests before saving archives.

## Community package contributions

Anyone can propose packages through a fork and Pull Request; repository write access is not required. Add a validated `.tar.gz` archive and matching JSON metadata under `incoming/<architecture>/`. GitHub Actions validates submissions, and accepted changes are published to the Nyan GitHub Releases mirror. See [CONTRIBUTING.md](CONTRIBUTING.md) for the complete process and safety rules.

## Build status

CI validates repository structure, configuration, source metadata, safe extraction, rootfs generation and identity files. The x86_64 and i486 image pipelines build OpenRC 0.64.1 as the intended PID 1 and service manager. Check the individual workflow and boot-test results for each commit; build success does not imply real-hardware or installed-system compatibility. See [OpenRC integration](docs/openrc.md).

## Nyan package management

VANTOR's native package manager is **Nyan**. The POSIX shell client is included in the generated rootfs. Its GitHub Releases mirror does not depend on Cloudflare R2. The Minimal profile is built from VANTOR Base Files and static BusyBox; the architecture-specific repository index determines which packages are actually available. The first published language package is Lua 5.4.9 for x86_64. When network and TLS tools are available, the intended workflow is:

```sh
nyan update
nyan languages
nyan install lua
lua -v
```

Nyan supports dependency-first installation, Minimal and Development profile meta-packages, SHA-256 checks and archive safety tests. It remains experimental: signed repository metadata, transactional upgrades, automatic dependency cleanup and shared-file ownership are not implemented. See [docs/nyan.md](docs/nyan.md) and the [installer guide](docs/installer.md).

## Licensing

The repository's top-level license applies to original project files where applicable. Third-party components retain their own licenses and notices. Linux kernel licensing is governed by the kernel's own COPYING file and source headers.

## Contributing

See [docs/hardware-compatibility.md](docs/hardware-compatibility.md), [docs/architecture.md](docs/architecture.md), [docs/toolchain.md](docs/toolchain.md), [docs/rootfs-genesis.md](docs/rootfs-genesis.md), [docs/testing-limbo.md](docs/testing-limbo.md), and [docs/branding.md](docs/branding.md).
