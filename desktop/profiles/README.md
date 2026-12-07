# VANTOR graphical profile definitions

These manifests define selectable desktop targets for the Nyan profile selector. Package names must match `packages/catalog.tsv`. The canonical local desktop target is `desktop`, matching the user-facing command `nyan install-profile desktop`. A manifest is **not** an installable metapackage: Nyan must wait until every required package and its transitive runtime dependencies have verified archives for the target ABI.

## Native x86_64 desktops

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

Run `python3 tools/validate-desktop-profiles.py` to verify profile fields and ensure all referenced packages exist in the Nyan catalog. This validates metadata only; it does not claim the desktop binaries are available.
