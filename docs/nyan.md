# Nyan — VANTOR package manager

Nyan is VANTOR's native package manager. It currently supports repository refresh, package discovery, SHA-256-verified archive installation, dependency-first installation, and removal.

## Commands

- `nyan update` — fetch the architecture-specific index.
- `nyan list` — list available packages.
- `nyan search TERM` — search package names and descriptions.
- `nyan show NAME` — inspect version, architecture, description and dependencies.
- `nyan languages` — list programming-language packages.
- `nyan catalog` — show bundled, published and planned core packages.
- `nyan install NAME` — resolve and install declared dependencies before the requested package.
- `nyan graphics` — list every graphical component in the catalog and show whether its package is actually published for the selected architecture.
- `nyan components` — list the complete bundled, planned and published system component catalog.
- `nyan profiles` — list planned system profiles and their publication status.
- `nyan install-profile NAME` — reserved for profiles whose full package sets have been published.
- `nyan installed` — list packages recorded as installed in the selected root.
- `nyan verify [NAME]` — check the installed package records and report missing files; without a name, verify every recorded package.
- `nyan remove NAME` — remove files recorded for a package. Dependencies are retained until manually removed.

Configuration: `NYAN_REPO`, `NYAN_ARCH`, and `NYAN_ROOT`.

## Repository format

The tab-separated `Packages` index starts with `# VANTOR-PACKAGES 1`. Each row has six required fields and one optional dependency field:

`name<TAB>version<TAB>architecture<TAB>sha256<TAB>archive<TAB>description<TAB>dependency1,dependency2`

The optional seventh field is a comma-separated list of package names. Nyan installs dependencies first and detects dependency cycles. Published installation profiles are represented by meta-packages named `vantor-profile-PROFILE`; `nyan install-profile development` installs the profile package and its dependencies. Existing six-field rows remain valid. Dependency installation is not yet transactional: if a later package fails, already installed dependencies remain installed.

Packages marked `all` are downloaded from `packages/all/`; architecture-specific packages continue to use `packages/<architecture>/`. This allows terminal utilities and configuration packages to share one verified archive across supported architectures.

Nyan exposes the following profile names:

- `minimal` — the primary VANTOR edition. Its meta-package depends on `vantor-base-files`, which contains the VANTOR bootstrap userspace and static BusyBox.
- `base` — reserved for a future split of the Minimal base into smaller independently maintained packages.
- `desktop` — lightweight VANTOR Openbox session; not yet published as a complete installable profile.
- `wayland` — Wayland foundation and compositor packages; planned.
- `wayland`, `xfce4`, `gnome`, `kde-plasma`, `lxqt`, `lxde` — optional desktop profiles; planned and not installable yet. `kde-plasma` is recognized by the Nyan profile selector, but its Qt 6/KDE runtime closure is not published yet. See [desktop profile definitions](../desktop/profiles/README.md).
- `development` — Lua 5.4.9 starter language environment.
- `remote-desktop` — optional remote graphical access tools: TigerVNC, x11vnc, wayvnc, FreeRDP and Remmina. These are catalog entries only; none is installable until its build and repository publication are complete.
- `network` — DHCP, DNS, TLS and network diagnostic tools; not yet published.

`nyan graphics` deliberately distinguishes catalog entries from published archives: a component marked `planned` or `building` is not installable merely because it appears in the catalog. The command reports `available` only when the selected architecture's live repository index contains that package. This keeps Nyan from promising a desktop whose server, libraries or session dependencies are still missing.

`nyan graphics` includes desktop stacks, drivers, audio, fonts, printing and hardware integration families. `nyan components` shows the complete catalog, and `nyan profiles` lists all native, Wayland and remote profile targets. Configuration packages such as `vantor-desktop`, `vantor-hyprland-theme`, `vantor-session-managers`, `vantor-desktop-config` and `xorgproto` are installable because their verified archives are published. Runtime server/compositor binaries remain separate and must have real verified package archives before they are marked published.

The local package catalog is maintained in `packages/catalog.tsv` and is installed at `/usr/share/nyan/catalog.tsv`. It distinguishes bundled tools from packages that are still building or planned; only packages present in the architecture-specific repository index can be installed with Nyan. Core VANTOR commands (`vantorctl`, `vantor-hw`, `vantor-network`, `vantor-storage`, `vantor-service`, `vantor-modules`, `vantor-install`) and BusyBox `vi` belong to the base system and must be present before the first normal login. They are not optional add-ons. The `sudoers` wheel policy is already generated in the rootfs, but the actual `sudo` executable is still being integrated; do not treat the policy file as a working sudo installation. `nano` and full `vim` remain optional editor packages, while BusyBox `vi` is available immediately.

The Minimal package workflow is `.github/workflows/build-nyan-minimal.yml`. It builds the base payload from the rootfs generator and BusyBox, then publishes the base package and Minimal meta-package. The base payload is the source of truth for essential VANTOR commands. `sudo` must be built into the base payload before it is described as preinstalled; `nano`, full Vim and Fastfetch remain optional package targets. The i486 package workflow builds a separate 32-bit BusyBox and publishes to `packages/repository/i486/Packages`.


## VANTOR Community Mirror

The initial mirror uses GitHub Releases, not Cloudflare R2:
- Indexes live under `packages/repository/<arch>/Packages`.
- Package assets are stored in the GitHub Release tagged `nyan-repository`.
- The website Worker proxies index requests and redirects archive requests to GitHub Releases.
- `tools/publish-package.sh` and package workflows automate publishing and SHA-256 index updates.

See [the repository format and publishing guide](../packages/repository/README.md).

## Security and limitations

This is experimental, not production-ready. It lacks signed repository metadata, transactional rollback, upgrade support, maintainer scripts, automatic dependency cleanup and shared-file ownership. The client rejects archive traversal, links and special files, refuses to overwrite existing system paths, and tracks installed file lists. SHA-256 alone does not authenticate repository publishers. Do not use this version to modify a real system.

## Lua 5.4.9

Lua is the first language package, built statically with musl. After its archive is published:

```sh
nyan update
nyan languages
nyan install lua
lua -v
```

The initial package does not yet provide LuaRocks.


## Universal utility collection

The isolated workflow `.github/workflows/build-nyan-extras.yml` also builds six architecture-independent POSIX-shell packages (architecture `all`), so the same verified archive can be installed on x86_64 and i486:

- `vantor-about` — release, kernel, architecture, hostname and uptime summary.
- `vantor-doctor` — read-only checks of core VANTOR filesystems and commands.
- `vantor-netdiag` — interface, route, DNS and default-gateway report.
- `vantor-logview` — simple log viewer with pager fallback.
- `vantor-config-backup` — creates a configuration archive and refuses to overwrite an existing output.
- `vantor-mountinfo` — readable mounted-filesystem report.

The commands are installed under `/usr/local/bin`. They use POSIX shell and the base system's BusyBox utilities; no compiler, libc or desktop stack is required. The doctor, network and mount reports are diagnostic-only. Configuration backup reads selected system configuration and writes a new archive in the current directory. The same architecture-independent archive is indexed separately for x86_64 and i486 so Nyan can discover it through each architecture's normal index.

These packages are marked `building` in `packages/catalog.tsv` until the isolated workflow successfully publishes their archives and updates the `all` repository index. They do not change kernel, ISO, legacy or general CI workflows.

## More terminal and file utilities

The Nyan extras workflow also builds six additional architecture-independent tools and publishes each into both the x86_64 and i486 indexes:

- `fastfetch` — a compact VANTOR-branded system summary (a lightweight shell implementation, not the upstream Fastfetch binary).
- `tree` — recursive directory listing.
- `watch` — repeat a command at a configurable interval.
- `which` — locate executable commands through `PATH`.
- `filetype` — identify common file formats using file signatures.
- `vtop` — compact process overview using `ps` or `/proc`.

All six are POSIX-shell tools installed under `/usr/local/bin`; they do not require a second C runtime. Their package status remains `building` until the isolated publisher succeeds. Native Nano, Dialog, htop and curl binaries are not falsely represented by these scripts: they require a separately validated build/runtime strategy for both CPU baselines and TLS support.

## Native terminal tools

Native packages are built in a separate workflow so their compiler and library dependencies do not affect kernel, ISO, Legacy, or general build workflows.

The native package workflow builds all selected tools in parallel across x86_64 and i486. Successful build artifacts are collected by one publishing job; failed architecture/package builds are skipped without blocking publication of the other successful artifacts. The publisher serializes index updates to avoid concurrent package-index pushes. GNU nano 9.2 is published for both x86_64 and i486. Its builder:
- Uses pinned musl cross-toolchains for x86_64 and i486, each checked against a SHA-256 digest.
- Builds ncurses 6.6 and nano from pinned source archives with verified SHA-256 digests.
- Produces statically linked binaries, avoiding a second runtime C library on the target system.
- Smoke-tests the x86_64 binary directly and the i486 binary under a 486 CPU emulator.
- Publishes only after the build and binary checks succeed.

GNU nano is available in both architecture indexes. The htop 3.4.1 builder targets a static process monitor against pinned ncurses with optional hwloc support disabled. Dialog uses the maintainer-signed `t20260721` upstream snapshot and static ncurses. curl 8.23.0 is built with static OpenSSL 3.5.9 LTS; the package also carries the Mozilla CA bundle at `/etc/ssl/certs/ca-certificates.crt`, with the bundle checked against curl.se's published SHA-256 file. Dialog, curl and htop remain `building` until their respective architecture archives are successfully built, smoke-tested and published. Full Vim remains planned.

## Installed package inspection

Use `nyan installed` to inspect the package database for the current root. Use `nyan verify` after an installation or system repair to confirm that every file recorded for each package still exists. A named check (`nyan verify busybox`) limits verification to one package. This checks file presence and ownership records; it does not yet validate installed file contents against per-file hashes or repair packages automatically.


## Catalog, batch installs and progress animation

- `nyan browse` lists all packages published in the current architecture index.
- `nyan search TERM` searches package names and descriptions.
- `nyan install PACKAGE [PACKAGE ...]` installs several requested packages in one invocation and resolves each package's declared dependencies.
- Every package (including dependencies) gets its own progress bar. A small `=^.^=` Nyan Cat marker moves along the bar as the package advances through resolving, downloading, verification, unpacking and installation. Each package's bar stays on one updating terminal line and finishes with a green `done` status.
- Progress bars are shown only on an interactive terminal. When stdout is redirected or captured, the animation is suppressed so scripts, tests and build logs stay clean.
- The percentage represents progress through the package installation stages, not a byte-exact download meter.

The catalog is architecture-specific. Only packages present in the selected repository index are installable; planned packages are not treated as published packages.


## Extra package set (0.1.0)

The isolated workflow `.github/workflows/build-nyan-extras.yml` builds and publishes four additional packages for both x86_64 and i486:

- `vantor-hardware` — optional standalone copy of the read-only hardware inventory command at `/usr/local/bin/vantor-hw`.
- `vantor-installer` — optional standalone installer copy at `/usr/local/sbin/vantor-install`; depends on `vantor-base-files`.
- `vantor-branding` — optional copy of official SVG marks and theme assets under `/usr/local/share/vantor/branding`.
- `vantor-docs` — system overview, license and Nyan documentation under `/usr/local/share/doc/vantor`.

Run the workflow manually from GitHub Actions, or let its path-filtered push trigger it. It publishes eight architecture-specific archives and updates only the corresponding Nyan repository indexes. The ISO, kernel, legacy-image and general CI workflows are not edited by this package expansion.


## JSON processing: jq

The native Nyan workflow builds jq 1.8.1 for x86_64 and i486 using pinned musl cross-toolchains and the verified upstream source archive. The bundled Oniguruma engine is built into the static executable. Each target binary is checked for a dynamic interpreter and smoke-tested on its own CPU target (i486 through QEMU user-mode) before publication. jq remains marked `building` in the local catalog until both architecture artifacts are published successfully. The package is not advertised for aarch64 yet; that architecture needs a separately validated toolchain and build.


## Remote desktop roadmap

The local catalog includes these planned packages:

- `tigervnc` — VNC server (`Xvnc`) and viewer (`vncviewer`); first implementation target.
- `x11vnc` — share an already-running X11 desktop session.
- `wayvnc` — VNC server for compatible wlroots-based Wayland sessions.
- `freerdp` — RDP client utilities.
- `remmina` — graphical VNC/RDP client frontend.

They are intentionally absent from published repository indexes until builds, runtime dependencies, archive contents and supported architectures have been verified. Remote access should be protected with SSH tunneling or a VPN rather than exposing plain VNC to the public internet.
