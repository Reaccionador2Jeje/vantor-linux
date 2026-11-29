# VANTOR graphical profile definitions

These are profile manifests for the planned Nyan desktop selector. Package names match `packages/catalog.tsv`. They are intentionally **not** Nyan installable metapackages until each listed package and its transitive runtime dependencies has a verified archive in the repository index.

## VANTOR Hyprland anime desktop — `hyprland-anime`

`hyprland-anime/PROFILE` defines the first native Wayland desktop target: VANTOR Genesis x86_64 with Hyprland, the published `vantor-hyprland-theme`, `foot`, `waybar`, and `hyprpaper`. Its current runtime/build foundation includes Wayland and protocols, Mesa/DRM, libinput/seat access, D-Bus, XCB compatibility libraries, and version-matched Hypr* libraries. Xwayland and desktop portals remain optional components in the manifest.

This manifest is a dependency checklist, **not** an installable package or working session. Only the theme and xorgproto are presently published from the listed set; the compositor, dependency closure, OpenRC seat service, and actual login/startup path still need VANTOR-ABI builds and tests. `wayland-protocols` 1.49 is the first source-build milestone in a separate PR workflow: it is protocol XML data only, not `libwayland` or a compositor. Its package remains `building` until the verified archive is published into the architecture indexes. The theme's `.desktop` entry is not a display manager; start from a TTY until a verified session/seat path exists. Follow the official Hyprland build order and build its tightly coupled Hypr* libraries as a versioned set; do not symlink incompatible `.so` versions or reuse foreign distro binaries.

Hyprland's current upstream build documentation lists C++26 and GCC 16 or Clang 19+, then a substantial Wayland/XCB/graphics and Hypr* dependency chain. VANTOR pins GCC 16.2.0, but the target glibc sysroot, all runtime libraries, safe package handling for shared-library links, and ABI smoke tests still need to be proven before a compositor package is claimed as available. Upstream reference: https://wiki.hypr.land/getting-started/installation/.

## Wayland foundation — `wayland`

Required foundation: `wayland`, `wayland-protocols`, `mesa`, `dbus`, `seatd`, `xdg-desktop-portal`, and one compositor. The first minimal compositor target is `weston`; lightweight desktop sessions may use `wlroots` with `labwc`. Do not install both compositors by default.

## Xfce — `xfce4`

`xorg-server`, `xinit`, `dbus`, `mesa`, `xfce4-session`, `xfce4-panel`, `xfwm4`, `xfce4-settings`, `xfce4-terminal`, `thunar`, `xdg-desktop-portal`, `xdg-desktop-portal-gtk`.

## GNOME — `gnome`

`dbus`, `mesa`, `mutter`, `gnome-session`, `gnome-shell`, `gnome-control-center`, `gnome-terminal`, `nautilus`, `xdg-desktop-portal`, `xdg-desktop-portal-gtk`. Include GTK runtime and accessibility services in the dependency closure.

## KDE Plasma — `kde-plasma`

`dbus`, `mesa`, `qt6-base`, `qt6-wayland`, `kwin`, `plasma-workspace`, `plasma-desktop`, `konsole`, `dolphin`, `xdg-desktop-portal`, `xdg-desktop-portal-kde`.

## LXQt — `lxqt`

`xorg-server`, `dbus`, `mesa`, `qt6-base`, `lxqt-session`, `lxqt`, `labwc` (optional Wayland session), `qterminal`, `pcmanfm-qt`, `xdg-desktop-portal`.

## LXDE — `lxde`

`xorg-server`, `xinit`, `dbus`, `mesa`, `lxsession`, `lxpanel`, `openbox`, `lxterminal`, `pcmanfm`.

## Release gates

- Resolve dependencies from packages built for the target ABI; never mix Debian/Ubuntu packages blindly with VANTOR.
- Package symlinks, shared libraries, desktop entries, fonts, icons, D-Bus service files and systemd/OpenRC integration must be audited against VANTOR's init and Nyan archive policy.
- Verify session start, keyboard/mouse, framebuffer/DRM, networking, logout, and fallback to TTY in Limbo/QEMU.
- First release target: x86_64. i486 and aarch64 stay unavailable until their packages are built and tested.


## Runtime-specific profiles

Four machine-readable `PROFILE` manifests define platform boundaries:

- `android-termux/PROFILE`: XFCE over TigerVNC's virtual X server in an ARM64 Android userspace. This is intended for a local VNC viewer connection; it does not claim native Android display integration.
- `pc/PROFILE`: native Xorg/Xinit XFCE on x86_64 Genesis; remote access is optional.
- `remote/PROFILE`: TigerVNC plus optional X11/Wayland sharing and RDP clients, without selecting a local desktop.
- `hyprland-anime/PROFILE`: planned x86_64 Wayland compositor desktop using Hyprland and the VANTOR anime theme; not installable yet.

Run `python3 tools/validate-desktop-profiles.py` to verify manifest fields, ensure every referenced package exists in the Nyan catalog, and cross-check any package marked published against the architecture-specific or universal Nyan index. The validation workflow runs independently. A profile is not installable merely because its manifest validates: every required archive, transitive ABI-compatible runtime dependency, and session smoke test must be published and verified.
