from __future__ import annotations

import os
import fcntl
import pty
import struct
import termios
import shlex
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class InstallerContractTests(unittest.TestCase):
    def test_installer_has_easy_guided_install(self) -> None:
        script = (ROOT / "installer/vantor-install").read_text()
        self.assertIn("Easy guided installation", script)
        self.assertIn("easy_guided_install()", script)
        self.assertIn('target="/mnt/vantor-target"', script)
        self.assertIn("available_root_partitions()", script)
        self.assertIn("mount -t \"$fs\" -o rw \"$device\" \"$target\"", script)

    def test_installer_has_guarded_disk_partition_and_format(self) -> None:
        script = (ROOT / "installer/vantor-install").read_text()
        self.assertIn("partition_disk()", script)
        self.assertIn("whole_disk_for_partition()", script)
        self.assertIn("ERASE-DISK $disk", script)
        self.assertIn("sfdisk --wipe always", script)
        self.assertIn("mkfs.ext4 -F", script)
        self.assertIn("mkfs.fat", script)
        self.assertIn("mount point must not be a symbolic link", script)

    def test_live_busybox_includes_disk_partition_and_format_applets(self) -> None:
        busybox = (ROOT / "build/scripts/build-busybox.sh").read_text()
        legacy = (ROOT / "build/scripts/build-busybox-legacy.sh").read_text()
        for applet in ("CONFIG_FDISK", "CONFIG_MKFS_EXT2", "CONFIG_MKFS_VFAT"):
            self.assertIn(applet, busybox)
        self.assertIn("CONFIG_FDISK", legacy)
        self.assertIn("CONFIG_MKFS_EXT2", legacy)
        self.assertIn("CONFIG_MKFS_VFAT", legacy)

    def test_installer_has_separate_guarded_bios_and_uefi_paths(self) -> None:
        script = (ROOT / "installer/vantor-install").read_text()
        self.assertIn('mode=$(ask "GRUB firmware mode"', script)
        self.assertIn('--target=i386-pc', script)
        self.assertIn('--target=x86_64-efi', script)
        self.assertIn('--efi-directory="$esp"', script)
        self.assertIn('--no-nvram --removable', script)
        self.assertIn('Type the exact whole-disk path to continue:', script)
        self.assertIn('Type INSTALL-UEFI to continue:', script)
        self.assertIn('UEFI ESP must be mounted as FAT', script)
        self.assertIn('refusing to install GRUB to a partition', script)

    def test_installer_refuses_live_root_and_requires_mounted_target(self) -> None:
        script = (ROOT / "installer/vantor-install").read_text()
        self.assertIn('refusing to modify the Live root', script)
        self.assertIn('target is not a mounted filesystem', script)
        self.assertIn('GRUB configuration is missing; prepare boot files first', script)

    def test_live_busybox_builds_include_required_tui_applets(self) -> None:
        for path in ("build/scripts/build-busybox.sh", "build/scripts/build-busybox-legacy.sh"):
            script = (ROOT / path).read_text()
            for applet in ("CONFIG_OD", "CONFIG_STTY", "CONFIG_TR", "CONFIG_TAIL", "CONFIG_MKTEMP"):
                self.assertIn(applet, script, f"{path}: {applet}")
            self.assertIn("od stty tr tail mktemp", script)

    def test_installer_is_a_full_screen_tui_not_a_cli_fallback(self) -> None:
        script = (ROOT / "installer/vantor-install").read_text()
        self.assertIn(r"\033[?1049h", script)
        self.assertIn(r"\033[?1049l", script)
        self.assertIn("ui_read_key()", script)
        self.assertIn("run_action()", script)
        self.assertNotIn("dialog --stdout", script)
        self.assertNotIn("Select: ", script)

    def test_full_screen_menu_enters_and_restores_alternate_screen(self) -> None:
        command = (
            f". {shlex.quote(str(ROOT / 'installer/vantor-install'))}; "
            'action=$(menu); printf "ACTION=%s\\n" "$action"'
        )
        env = {**os.environ, "VANTOR_INSTALLER_LIBRARY": "1"}
        pid, master = pty.fork()
        if pid == 0:
            os.environ.update(env)
            os.execvpe("sh", ["sh", "-c", command], os.environ)
        fcntl.ioctl(master, termios.TIOCSWINSZ, struct.pack("HHHH", 24, 80, 0, 0))
        try:
            os.write(master, b"q\\n")
            _, status = os.waitpid(pid, 0)
            output = bytearray()
            while True:
                try:
                    chunk = os.read(master, 65536)
                except OSError:
                    break
                if not chunk:
                    break
                output.extend(chunk)
            rendered = output.decode("utf-8", errors="replace")
            self.assertTrue(os.WIFEXITED(status), rendered)
            self.assertEqual(os.WEXITSTATUS(status), 0, rendered)
            self.assertIn("ACTION=exit", rendered)
            self.assertIn("\\x1b[?1049h", rendered)
            self.assertIn("\\x1b[?1049l", rendered)
        finally:
            try:
                os.kill(pid, 9)
                os.waitpid(pid, os.WNOHANG)
            except ProcessLookupError:
                pass
            os.close(master)

    def test_installer_shell_syntax(self) -> None:
        shell = shutil.which("sh")
        if not shell:
            self.skipTest("POSIX shell unavailable")
        result = subprocess.run([shell, "-n", str(ROOT / "installer/vantor-install")], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)


class InteractiveTargetSafetyTests(unittest.TestCase):
    FLOWS = ("network", "mirror", "packages", "preferences")

    def setUp(self) -> None:
        self.tempdir = tempfile.TemporaryDirectory(prefix="vantor-installer-test-")
        self.addCleanup(self.tempdir.cleanup)
        self.base = Path(self.tempdir.name)
        self.target = self.base / "mounted-root"
        self.target.mkdir()
        self.mounts = self.base / "mounts"
        self.mountpoint_stub = self.base / "mountpoint"
        self.mountpoint_stub.write_text(
            "#!/bin/sh\n"
            "[ \"$1\" = -q ] || exit 2\n"
            "awk -v path=\"$2\" '$2 == path { found=1 } END { exit !found }' \"$VANTOR_PROC_MOUNTS\"\n"
        )
        self.mountpoint_stub.chmod(0o755)
        self.nyan_stub = self.base / "nyan"
        self.nyan_stub.write_text(
            "#!/bin/sh\nprintf '%s|%s\\n' \"${NYAN_ROOT:-}\" \"$*\" >> \"$NYAN_LOG\"\n"
        )
        self.nyan_stub.chmod(0o755)
        self.harness = self.base / "run-flow.sh"
        self.harness.write_text(
            "#!/bin/sh\n"
            f". {shlex.quote(str(ROOT / 'installer/vantor-install'))}\n"
            "ask() {\n"
            "  case \"$2\" in\n"
            "    'Installed system root:') printf '%s' \"$TEST_TARGET\";;\n"
            "    'Interface (e.g. eth0):') printf eth0;;\n"
            "    'Mode: dhcp or static:') printf dhcp;;\n"
            "    'HTTPS repository base URL:') printf https://repo.example.test;;\n"
            "    'Enter package names separated by spaces, or search:TERM. Blank skips:') printf '';;\n"
            "    'Computer name:') printf testhost;;\n"
            "    'Timezone (e.g. America/Santiago):') printf UTC;;\n"
            "    'Locale (e.g. es_CL.UTF-8):') printf en_US.UTF-8;;\n"
            "    *) printf 'unexpected prompt: %s\\n' \"$2\" >&2; return 1;;\n"
            "  esac\n"
            "}\n"
            "message() { :; }\n"
            "NYAN_BIN=$NYAN_STUB\nexport NYAN_BIN\n"
            "case \"$FLOW\" in\n"
            "  network) network_setup;;\n"
            "  mirror) mirror_setup;;\n"
            "  packages) packages_setup;;\n"
            "  preferences) preferences_setup;;\n"
            "  *) exit 2;;\n"
            "esac\n"
        )
        self.harness.chmod(0o755)
        self.refresh_mounts()

    def refresh_mounts(self, *paths: Path) -> None:
        mounted = paths or (self.target,)
        self.mounts.write_text("".join(f"fixture {p.resolve()} ext4 rw 0 0\n" for p in mounted))

    def run_flow(self, flow: str, target: str | Path | None = None) -> subprocess.CompletedProcess[str]:
        env = {
            **__import__("os").environ,
            "PATH": f"{self.base}:{shutil.which('sh').rsplit('/', 1)[0]}:/usr/bin:/bin",
            "VANTOR_INSTALLER_LIBRARY": "1",
            "VANTOR_PROC_MOUNTS": str(self.mounts),
            "TEST_TARGET": str(target if target is not None else self.target),
            "FLOW": flow,
            "NYAN_STUB": str(self.nyan_stub),
            "NYAN_LOG": str(self.base / "nyan.log"),
        }
        return subprocess.run(["sh", str(self.harness)], env=env, capture_output=True, text=True)

    def test_interactive_flows_reject_root_symlink_missing_and_unmounted_targets(self) -> None:
        unmounted = self.base / "not-mounted"
        unmounted.mkdir()
        link = self.base / "target-link"
        link.symlink_to(self.target, target_is_directory=True)
        bad_targets = ("/", link, self.base / "does-not-exist", unmounted)
        for flow in self.FLOWS:
            for bad_target in bad_targets:
                with self.subTest(flow=flow, target=str(bad_target)):
                    result = self.run_flow(flow, bad_target)
                    self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
                    self.assertIn("require", result.stderr)
                    self.assertFalse((self.target / "etc").exists())
                    self.assertFalse((self.base / "nyan.log").exists())

    def test_interactive_flows_modify_only_the_valid_mounted_fixture(self) -> None:
        for flow in self.FLOWS:
            with self.subTest(flow=flow):
                result = self.run_flow(flow)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

        etc = self.target / "etc"
        self.assertEqual(
            (etc / "vantor/network.conf").read_text(),
            "MODE=dhcp\nINTERFACE=eth0\n",
        )
        self.assertIn("NYAN_REPO=https://repo.example.test", (etc / "nyan.conf").read_text())
        self.assertEqual((etc / "hostname").read_text(), "testhost\n")
        self.assertEqual((etc / "locale.conf").read_text(), "LANG=en_US.UTF-8\n")
        self.assertEqual((etc / "timezone").read_text(), "UTC\n")
        nyan_calls = (self.base / "nyan.log").read_text().splitlines()
        self.assertEqual(nyan_calls, [f"{self.target}|update", f"{self.target}|browse"])

    def test_mount_guard_returns_canonical_path_and_does_not_clobber_caller_globals(self) -> None:
        self.refresh_mounts(self.target)
        script = (
            f". {shlex.quote(str(ROOT / 'installer/vantor-install'))}\n"
            "target=caller-value\n"
            f"canonical=$(require_mounted_target {shlex.quote(str(self.target))}) || exit 1\n"
            "[ \"$target\" = caller-value ] || exit 3\n"
            "printf '%s\\n' \"$canonical\"\n"
        )
        result = subprocess.run(
            ["sh", "-c", script],
            env={
                **os.environ,
                "PATH": f"{self.base}:{shutil.which('sh').rsplit('/', 1)[0]}:/usr/bin:/bin",
                "VANTOR_INSTALLER_LIBRARY": "1",
                "VANTOR_PROC_MOUNTS": str(self.mounts),
            },
            capture_output=True,
            text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), str(self.target.resolve()))


if __name__ == "__main__":
    unittest.main()
