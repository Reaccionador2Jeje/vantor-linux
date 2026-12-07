from __future__ import annotations

import os
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DESKTOP = ROOT / "desktop"


class DesktopGenesisTests(unittest.TestCase):
    def test_published_graphical_configuration_packages_are_in_catalog(self) -> None:
        catalog = (ROOT / "packages/catalog.tsv").read_text()
        for package in (
            "xorgproto",
            "vantor-desktop",
            "vantor-desktop-config",
            "vantor-hyprland-theme",
            "vantor-session-managers",
        ):
            self.assertRegex(catalog, rf"(?m)^{package}\tdesktop\t(published|building)")
        x86_index = (ROOT / "packages/repository/x86_64/Packages").read_text()
        for package in ("xorgproto", "vantor-desktop", "vantor-hyprland-theme", "vantor-session-managers"):
            self.assertIn(package, x86_index)
    def test_session_is_valid_shell_and_checks_dependencies(self) -> None:
        session = DESKTOP / "bin/vantor-session"
        self.assertTrue(session.stat().st_mode & 0o111)
        result = subprocess.run(["sh", "-n", str(session)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        source = session.read_text()
        for dependency in ("openbox", "tint2", "xsetroot"):
            self.assertIn(dependency, source)
        self.assertIn('openbox --config-file', source)
        self.assertIn('DISPLAY', source)
        self.assertIn('menu.xml', source)

    def test_session_fails_cleanly_without_x11(self) -> None:
        result = subprocess.run(
            ["sh", str(DESKTOP / "bin/vantor-session")],
            env={"PATH": "/usr/bin:/bin"}, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 1)
        self.assertIn("DISPLAY is empty", result.stderr)

    def test_desktop_helpers_have_valid_shell_syntax(self) -> None:
        for relative in ("bin/vantor-wallpaper", "bin/vantor-startx", "autostart/vantor-autostart"):
            result = subprocess.run(["sh", "-n", str(DESKTOP / relative)], capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, f"{relative}: {result.stderr}")

    def test_wayland_companion_configuration_exists(self) -> None:
        waybar = DESKTOP / "hyprland-vantor/waybar"
        self.assertTrue((waybar / "config.jsonc").is_file())
        self.assertTrue((waybar / "style.css").is_file())
        self.assertTrue((DESKTOP / "hyprland-vantor/hyprpaper.conf").is_file())
        self.assertTrue((DESKTOP / "hyprland-vantor/foot.ini").is_file())
        config = (DESKTOP / "hyprland-vantor/hyprland.conf").read_text()
        self.assertIn("exec-once = waybar", config)
        self.assertIn("exec-once = hyprpaper", config)
        self.assertNotIn("\\n$terminal = foot\\n", config)
        self.assertIn("VANTOR DESKTOP // ANIME EDITION", (DESKTOP / "hyprland-vantor/wallpaper.svg").read_text())
        self.assertIn("Noto Sans", (DESKTOP / "hyprland-vantor/waybar/style.css").read_text())
        session = (DESKTOP / "hyprland-vantor/vantor-hyprland.desktop").read_text()
        self.assertIn("Exec=Hyprland", session)

    def test_display_manager_selector_is_valid_shell(self) -> None:
        script = DESKTOP / "session-managers/bin/vantor-display-manager"
        result = subprocess.run(["sh", "-n", str(script)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        source = script.read_text()
        for manager in ("sddm", "gdm", "lightdm"):
            self.assertIn(manager, source)
        self.assertIn('rc-update add', source)
        self.assertIn('rc-update del', source)

    def test_vantor_login_manager_branding_files_exist(self) -> None:
        base = DESKTOP / "session-managers"
        self.assertIn("background=", (base / "sddm/theme.conf.user").read_text())
        self.assertIn("Current=breeze", (base / "sddm/sddm.conf").read_text())
        self.assertIn("background=", (base / "lightdm/lightdm-gtk-greeter.conf").read_text())
        gdm = (base / "gdm/01-vantor").read_text()
        self.assertIn("NEBULA BLOOM", gdm)
        self.assertTrue((base / "README.md").is_file())

    def test_openbox_configuration_is_well_formed_xml(self) -> None:
        for relative in ("openbox/rc.xml", "openbox/menu.xml"):
            root = ET.parse(DESKTOP / relative).getroot()
            self.assertTrue(root.tag.endswith("openbox_config") or root.tag.endswith("openbox_menu"))

    def test_vantor_gtk_theme_and_wallpaper_are_part_of_desktop_package(self) -> None:
        gtk_settings = (DESKTOP / "config/gtk-3.0/settings.ini").read_text()
        gtk_theme = (DESKTOP / "themes/VANTOR/gtk-3.0/gtk.css").read_text()
        self.assertIn("gtk-theme-name=VANTOR", gtk_settings)
        self.assertIn("#071321", gtk_theme)
        self.assertIn("#00CFFF", gtk_theme)
        self.assertIn("#0877FF", gtk_theme)
        profile = (ROOT / "desktop/profiles/desktop/PROFILE").read_text()
        self.assertIn("name=desktop", profile)
        required = profile.split("required=", 1)[1].splitlines()[0].split(",")
        self.assertIn("feh", required)
        self.assertIn("vantor-desktop", required)
        self.assertTrue((DESKTOP / "themes/VANTOR/openbox-3/themerc").is_file())

        wallpaper_script = (DESKTOP / "bin/vantor-wallpaper").read_text()
        workflow = (ROOT / ".github/workflows/build-desktop-config.yml").read_text()
        self.assertIn("/usr/share/backgrounds/vantor/nebula-bloom.png", wallpaper_script)
        self.assertIn('"$root/usr/share/backgrounds/vantor/nebula-bloom.png"', workflow)
        self.assertIn("desktop/themes/VANTOR/gtk-3.0/gtk.css", workflow)
        self.assertIn("/usr/share/icons/hicolor/scalable/apps/vantor-mark.svg", workflow)
        control_launcher = (DESKTOP / "applications/vantor-control.desktop").read_text()
        self.assertIn("Icon=vantor-mark", control_launcher)

    def test_vantor_palette_and_shortcuts_are_present(self) -> None:
        config = (DESKTOP / "tint2/tint2rc").read_text()
        self.assertIn("#071321", (DESKTOP / "bin/vantor-session").read_text())
        self.assertIn("#0C1D30", config)
        self.assertIn("#00CFFF", config)
        self.assertIn("launcher_item_app = /usr/share/applications/vantor-terminal.desktop", config)
        self.assertIn("launcher_item_app = /usr/share/applications/vantor-files.desktop", config)
        self.assertIn("launcher_item_app = /usr/share/applications/vantor-control.desktop", config)
        self.assertTrue((DESKTOP / "themes/VANTOR/openbox-3/themerc").is_file())
        self.assertIn("<name>VANTOR</name>", (DESKTOP / "openbox/rc.xml").read_text())
        openbox = (DESKTOP / "openbox/rc.xml").read_text()
        for shortcut in ("W-Return", "W-e", "W-d", "C-A-Left", "C-A-Right"):
            self.assertIn(shortcut, openbox)

    def test_official_desktop_profile_command_stays_gated_with_clear_reason(self) -> None:
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            index = root / "var/lib/nyan/Packages"
            index.parent.mkdir(parents=True)
            index.write_text("# VANTOR-PACKAGES 1\n")
            env = dict(os.environ)
            env.update({"NYAN_ROOT": str(root), "NYAN_REPO": "https://example.invalid", "NYAN_ARCH": "x86_64"})

            profiles = subprocess.run(
                ["sh", str(ROOT / "packages/nyan/nyan"), "profiles"],
                env=env, capture_output=True, text=True,
            )
            self.assertEqual(profiles.returncode, 0, profiles.stderr)
            self.assertIn("desktop", profiles.stdout)
            self.assertIn("planned", profiles.stdout)
            self.assertIn("runtime packages not published yet", profiles.stdout)

            install = subprocess.run(
                ["sh", str(ROOT / "packages/nyan/nyan"), "install-profile", "desktop"],
                env=env, capture_output=True, text=True,
            )
            self.assertNotEqual(install.returncode, 0)
            self.assertIn("X.Org, Openbox and panel runtime packages are still required", install.stderr)

    def test_platform_profile_manifests_match_nyan_catalog(self) -> None:
        result = subprocess.run(
            ["python3", str(ROOT / "tools/validate-desktop-profiles.py")],
            capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        for profile in ("android-termux", "desktop", "remote", "wayland", "xfce4", "gnome", "kde-plasma", "lxqt", "lxde", "hyprland-anime"):
            self.assertIn(f"validated {profile}", result.stdout)
        manifest = (ROOT / "desktop/profiles/hyprland-anime/PROFILE").read_text()
        self.assertIn("architecture=x86_64", manifest)
        self.assertIn("vantor-hyprland-theme", manifest)
        self.assertIn("hyprland", manifest)
        self.assertIn("This manifest is a dependency checklist", (ROOT / "desktop/profiles/README.md").read_text())

    def test_desktop_launcher_has_valid_entry(self) -> None:
        launcher = (DESKTOP / "applications/vantor-terminal.desktop").read_text()
        self.assertIn("[Desktop Entry]", launcher)
        self.assertIn("Exec=xterm", launcher)
        self.assertTrue((DESKTOP / "applications/vantor-files.desktop").is_file())
        self.assertTrue((DESKTOP / "applications/vantor-control.desktop").is_file())
        session = (DESKTOP / "xsessions/vantor.desktop").read_text()
        self.assertIn("Exec=/usr/bin/vantor-session", session)


if __name__ == "__main__":
    unittest.main()
