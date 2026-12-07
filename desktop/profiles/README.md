# VANTOR graphical profile definitions

These manifests define selectable desktop targets for the Nyan profile selector. Package names must match `packages/catalog.tsv`. The canonical local desktop target is `desktop`, matching the user-facing command `nyan install-profile desktop`. A manifest is **not** an installable metapackage: Nyan must wait until every required package and its transitive runtime dependencies have verified archives for the target ABI.

## Native x86_64 desktops

## VANTOR Hyprland anime desktop — `hyprland-anime`

`hyprland-anime/PROFILE` defines the first native Wayland desktop target: VANTOR Genesis x86_64 with Hyprland, the published `vantor-hyprland-theme`, `foot`, `waybar`, and `hyprpaper`. Its current runtime/build foundation includes Wayland and protocols, Mesa/DRM, libinput/seat access, D-Bus, XCB compatibility libraries, and version-matched Hypr* libraries. Xwayland and desktop portals remain optional components in the manifest.

This manifest is a dependency checklist, **not** an installable package or working session. Only the theme and xorgproto are presently published from the listed set; the compositor, dependency closure, OpenRC seat service, and actual login/startup path still need VANTOR-ABI builds and tests. `wayland-protocols` 1.49 is the first source-build milestone in a separate PR workflow: it is protocol XML data only, not `libwayland` or a compositor. Its package remains `building` until the verified archive is published into the architecture indexes. The theme's `.desktop` entry is not a display manager; start from a TTY until a verified session/seat path exists. Follow the official Hyprland build order and build its tightly coupled Hypr* libraries as a versioned set; do not symlink incompatible `.so` versions or reuse foreign distro binaries.

Hyprland's current upstream build documentation lists C++26 and GCC 16 or Clang 19+, then a substantial Wayland/XCB/graphics and Hypr* dependency chain. VANTOR pins GCC 16.2.0, but the target glibc sysroot, all runtime libraries, safe package handling for shared-library links, and ABI smoke tests still need to be proven before a compositor package is claimed as available. Upstream reference: https://wiki.hypr.land/getting-started/installation/.

## Wayland foundation — `wayland`

| Profile | Session | Display stack | Desktop components |
|---|---|---|---|
| `desktop` | Openbox | X.Org/Xinit | VANTOR GTK theme, anime wallpaper, Openbox, tint2, PCManFM |
| `wayland` | Hyprland | Wayland | Hyprland, Waybar, Hyprpaper, Foot |
| `xfce4` | Xfce | X.Org/Xinit | XFCE session, panel, XFWM, settings, terminal, Thunar |
| `gnome` | GNOME | Wayland | Mutter, GNOME Shell, Control Center, Terminal, Nautilus |
| `kde-plasma` | KDE Plasma 6 | Wayland | Qt 6, KDE Frameworks 6, KWin, Plasma Workspace, SDDM, Konsole, Dolphin |
| `lxqt` | LXQt | X.Org | LXQt session, QTerminal, PCManFM-Qt; labwc optional |
| `lxde` | LXDE | X.Org/Xinit | LXSession, LXPanel, Openbox, LXTerminal, PCManFM |

## Special-purpose profiles

- `android-termux`: XFCE over TigerVNC's private Xvnc display in an ARM64 Android userspace. No Android-wide display manager or DRM seat is assumed.
- `remote`: TigerVNC server and optional X11/Wayland sharing or RDP clients; it does not select or install a local desktop.

## Shared graphical foundations

The desktop package families include X.Org Server and drivers, Xinit, Wayland protocols, Mesa/DRM, D-Bus, seat/session integration, GTK and Qt runtimes, portals, fonts, icon themes, input support, audio, networking, Bluetooth, printing, scanning and removable-media integration.

Display managers (LightDM, GDM, SDDM or greetd) are optional choices. Do not install several by default. Likewise, choose one network manager and one audio/session stack; do not let multiple daemons manage the same device.

## Release gates

- Resolve dependencies only from packages built for the target ABI; never mix Debian/Ubuntu binaries blindly with VANTOR.
- Audit shared libraries, symlinks, desktop entries, fonts, icons, D-Bus service files and init integration.
- Verify graphical login, keyboard/mouse, display modes, GPU acceleration/fallback, audio, network, logout and TTY recovery in Limbo/QEMU.
- Initial native release target is x86_64. i486 and aarch64 graphical environments remain unavailable until their packages are built and tested.


## Runtime-specific profiles

Four machine-readable `PROFILE` manifests define platform boundaries:

- `android-termux/PROFILE`: XFCE over TigerVNC's virtual X server in an ARM64 Android userspace. This is intended for a local VNC viewer connection; it does not claim native Android display integration.
- `pc/PROFILE`: native Xorg/Xinit XFCE on x86_64 Genesis; remote access is optional.
- `remote/PROFILE`: TigerVNC plus optional X11/Wayland sharing and RDP clients, without selecting a local desktop.
- `hyprland-anime/PROFILE`: planned x86_64 Wayland compositor desktop using Hyprland and the VANTOR anime theme; not installable yet.

Run `python3 tools/validate-desktop-profiles.py` to verify manifest fields, ensure every referenced package exists in the Nyan catalog, and cross-check any package marked published against the architecture-specific or universal Nyan index. The validation workflow runs independently. A profile is not installable merely because its manifest validates: every required archive, transitive ABI-compatible runtime dependency, and session smoke test must be published and verified.
