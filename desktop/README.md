# VANTOR Desktop — Desktop component roadmap

VANTOR keeps the console-first Minimal base independent from graphical components. Desktop environments are optional Nyan profiles; do not add their dependency trees to the base ISO.

## Planned selectable profiles

| Profile | Session/display stack | Desktop |
|---|---|---|
| `hyprland-anime` | Wayland, Mesa/DRM, seat integration, Hypr* dependency stack | VANTOR Hyprland session with Nebula Bloom anime theme; x86_64 only, planned |
| `wayland` | Wayland libraries, protocol definitions, seat service, D-Bus, Mesa, compositor | Compositor/test session only; Wayland is not a desktop |
| `desktop` | X.Org/Xinit + Openbox + tint2 | Official lightweight Genesis desktop with VANTOR GTK styling and anime wallpaper |
| `xfce4` | Xorg + Xinit initially; Wayland compatibility is not assumed | Xfce session, panel, settings, XFWM, Thunar, terminal |
| `gnome` | Mutter, GNOME session, Wayland + Xorg fallback where built | GNOME Shell, Control Center, Nautilus, terminal |
| `kde-plasma` | KWin, Plasma workspace, Wayland + Xorg fallback where built | Plasma, Konsole, Dolphin |
| `lxqt` | Xorg initially; optional Wayland via a supported compositor such as labwc | LXQt session, panel, QTerminal, PCManFM-Qt |
| `lxde` | Xorg + Xinit | LXSession, LXPanel, Openbox, LXTerminal, PCManFM |

## Current status

Published configuration archives: `vantor-desktop` 0.2.0 (`x86_64`) and `vantor-hyprland-theme` 0.3.0 (`x86_64`). Both are indexed in the Nyan x86_64 repository. They are configuration bundles, **not complete desktop runtime builds**. `nyan install vantor-desktop` installs settings and artwork only; it does not install X.Org, Openbox, a terminal, a file manager, or the rest of the runtime. The GTK theme and wallpaper-path fix in the current source are unreleased changes intended for `vantor-desktop` 0.3.0.

The intended single-command user install is:

```sh
nyan update
nyan install-profile desktop
```

That command must remain unavailable until `vantor-profile-desktop` and every required x86_64 runtime package and transitive dependency have verified, published archives. The current repository correctly reports this profile as planned; do not present the configuration package as a working desktop install.

The VANTOR X11 configuration archive contains the Openbox session, tint2 panel, VANTOR GTK 3 theme, launchers, GTK/Xresources defaults, anime wallpaper and optional Picom settings. The separate Hyprland theme package contains the Wayland session entry, Hyprland configuration, Waybar panel, Hyprpaper wallpaper settings and Foot terminal palette. Neither package contains the actual X.Org server, Openbox, tint2, Hyprland, Waybar, Hyprpaper, Foot, Mesa, or their runtime libraries. Those binaries and dependency closures remain `planned`, so neither desktop profile is installable as a complete environment yet. The repository package index is the source of truth for binary availability.

The `hyprland-anime` manifest is the first x86_64 target definition, not an installable profile. The VANTOR Hyprland theme and `xorgproto` are published; Hyprland, its Wayland/graphics/runtime dependency closure, and the session components remain planned. `wayland-protocols` 1.49 is the first source-build milestone underway as architecture-independent protocol data; it is not `libwayland` or a runnable graphics component. The repository's package index is the source of truth for availability, and the profile validator confirms catalog entries marked published are present in that index.

Desktop packaging requires reproducible source builds for VANTOR's glibc ABI, a complete runtime dependency closure, safe shared-library packaging, per-architecture validation, archive checksums, license notices, and graphical smoke tests. The first supported graphical target is x86_64 Genesis. i486 Legacy remains console-first; ARM64 graphical packages are a separate target. Do not install binaries from another distribution or musl builders as if they were VANTOR glibc packages.

## Existing VANTOR session

The existing `desktop/bin/vantor-session` and Openbox/tint2 configuration are VANTOR's lightweight desktop integration. Their configuration archive is published; the underlying graphical runtime and dependency closure are still being built.

## Activation target

Once the graphical runtime packages and dependency closure are published and tested, the intended VANTOR-native workflow is:

```sh
nyan update
nyan install-profile desktop
```

Until then, `nyan profiles` must continue to show `desktop` as planned, and `nyan install-profile desktop` must refuse rather than install a partial environment.

The `vantor-session-managers` configuration package supplies VANTOR-branded SDDM, GDM and LightDM greeter settings plus `vantor-display-manager`. The selector registers exactly one installed manager in OpenRC's default runlevel. The manager binaries remain planned until their runtime packages and dependency closures are built.

## Additional system components

The Nyan catalog also tracks optional supporting components (currently marked `planned`):

- **Login/display managers:** SDDM, GDM, LightDM, greetd. Choose one; do not enable several at once.
- **Display and compatibility:** X.Org Server, Xwayland, Xinit, XRandR, XInput, XKB, X.Org input/video drivers.
- **Window managers and utilities:** Openbox, XFWM, tint2, Picom, Rofi, dmenu, Plank, Feh, Nitrogen, LXAppearance.
- **Networking:** NetworkManager, its tray applet, wpa_supplicant, iwd, iproute2, iputils, OpenSSH, Avahi and DHCP clients.
- **Audio:** PipeWire, WirePlumber, PipeWire PulseAudio compatibility, ALSA tools, PulseAudio (legacy), and volume control.
- **Hardware and desktop integration:** libinput, Mesa/DRM/Vulkan, D-Bus, elogind/seat compatibility, Polkit, AccountsService, UDisks, GVfs, portals, fonts, icon themes, GTK and Qt.
- **Bluetooth, printing and scanning:** BlueZ, Blueman, CUPS, printer tools, SANE and Simple Scan.
- **Applications:** Firefox, Chromium, Thunderbird, LibreOffice, PDF/document viewers, image viewers, VLC/mpv, archive managers and editors.
- **System utilities:** GParted, disk usage tools, QEMU and virt-manager.

The package catalog records component names and intent; it does not mean the binaries, dependency closures or Nyan archives have been built. NetworkManager and VANTOR's current network service also need an explicit ownership/transition design before both can manage interfaces simultaneously.


## Platform-specific Nyan profiles

The profile manifests under `desktop/profiles/` define nine separate targets:

- `android-termux`: ARM64 Android userspace with XFCE over a private TigerVNC display.
- `desktop`: canonical native X.Org/Xinit Openbox + tint2 profile; the planned one-command install name is `nyan install-profile desktop`.
- `wayland`: native Hyprland with Waybar, Hyprpaper and Foot.
- `xfce4`, `gnome`, `kde-plasma`, `lxqt` and `lxde`: independent desktop environments with their own dependency manifests.
- `remote`: remote-access tools only; no local desktop session.

These are validated manifests, not installable profile packages yet. Nyan must not offer installation until all required packages and their runtime dependencies have built and been published for the target architecture. Android Termux is an ARM64 target and is separate from the x86_64 PC target.
