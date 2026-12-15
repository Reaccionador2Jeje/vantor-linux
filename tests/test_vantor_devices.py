from __future__ import annotations
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class VantorDevicesTests(unittest.TestCase):
    def test_device_manager_fixture(self) -> None:
        result = subprocess.run(
            ["sh", str(ROOT / "tests" / "test_vantor_devices.sh")],
            cwd=ROOT, capture_output=True, text=True, check=False,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("fixture test passed", result.stdout)

    def test_rootfs_installs_device_manager_and_exposes_cli(self) -> None:
        source = (ROOT / "tools" / "prepare-rootfs.py").read_text()
        self.assertIn('shutil.copy2(device_tool, output / "usr/sbin/vantor-devices")', source)
        self.assertIn('devices) shift; exec /usr/sbin/vantor-devices "$@" ;;', source)


if __name__ == "__main__":
    unittest.main()
