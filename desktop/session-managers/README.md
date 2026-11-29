# VANTOR graphical login managers

VANTOR supports three selectable OpenRC login-manager services. Install the matching runtime package and one desktop session first, then select exactly one manager:

- **SDDM** — best fit for KDE Plasma and Qt-oriented systems. The VANTOR override uses the Breeze theme with the original Nebula Bloom anime artwork as its background.
- **GDM** — GNOME's login manager. VANTOR provides dconf defaults for the Nebula Bloom background, banner and logo. The actual GDM appearance depends on the GDM/dconf build.
- **LightDM** — lightweight option for Openbox, Xfce, LXQt and other X11 sessions. The GTK greeter uses the same VANTOR artwork and dark palette.

For GDM, run `dconf update` after installing the package so the system database picks up the VANTOR greeter defaults. SDDM uses its Breeze theme override and LightDM reads the GTK greeter configuration directly.\n\nRun `vantor-display-manager list` to see installed managers, `vantor-display-manager show` to inspect the selected manager, and `sudo vantor-display-manager set lightdm` (or `sddm` / `gdm`) to select one.

The selector requires OpenRC and root privileges. It only changes the default runlevel registration; it does not install packages, start a graphical session, or reboot the machine. It removes other installed VANTOR-supported managers from the default runlevel to prevent multiple greeters racing for the same display. Review the result before rebooting.

Do not enable more than one display manager. SDDM, GDM and LightDM are currently catalogued as planned runtime packages; these integration files do not make the managers installable until their package archives and dependency closures are built.
