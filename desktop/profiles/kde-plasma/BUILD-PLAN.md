# KDE Plasma 6 — VANTOR native build plan

**Target:** VANTOR Genesis x86_64, Wayland session, SDDM login manager.  
**Policy:** build from pinned upstream source into VANTOR's own package format. Do not install Debian/Ubuntu/Arch binaries into VANTOR.

## Package layers and order

1. **System foundations:** glib2, dbus/dbus-broker, elogind, polkit, libdrm, libinput, Mesa + DRI, Wayland + wayland-protocols, seatd.
2. **Qt 6 runtime:** qt6-base, qt6-declarative, qt6-wayland, qt6-svg, qt6-tools, qt6-multimedia. Build a consistent Qt 6 series and record every source digest.
3. **KWin:** kwin + required KDE Frameworks libraries, Xwayland compatibility, input and compositor plugins.
4. **Plasma shell:** plasma-workspace, plasma-desktop, plasma-activities, plasma-integration, systemsettings, kscreen, kglobalaccel, plasma-pa (optional audio integration).
5. **Core applications:** konsole, dolphin, ark, kate (optional), spectacle.
6. **Login and portals:** sddm, xdg-desktop-portal, xdg-desktop-portal-kde; install one display manager only.
7. **Integration:** fonts, Breeze icons/style, desktop entries, MIME database, D-Bus service activation, polkit agent, user dirs and OpenRC service/session hooks.

## Required package metadata

The PROFILE manifest records the minimum desktop/session closure. The catalog may list additional build components as they are split into independently verifiable packages. A package is not installable until its archive is in the x86_64 repository index with a verified digest.

## Build gates

- Pin upstream versions and SHA-256 digests; preserve upstream licenses/notices.
- Build dependencies before dependents; no host-library leakage through the target sysroot/staging prefix.
- Audit ELF interpreter, DT_NEEDED, RPATH/RUNPATH, symlinks, file ownership and package collisions.
- Run kwin_wayland --version, plasmashell --version, sddm --version in the staged root where possible.
- Boot the graphical ISO in QEMU with virtio GPU, keyboard and pointer; test SDDM -> Plasma Wayland -> logout -> TTY recovery.
- Only then publish the KDE meta-package and change the profile from planned to installable.

## Current status

This is an implementation contract, not a claim that Plasma binaries are already available. The current VANTOR base image is Minimal/TTY; the graphical runtime, Qt 6 and KDE Frameworks source build chain still need to be implemented and tested.
