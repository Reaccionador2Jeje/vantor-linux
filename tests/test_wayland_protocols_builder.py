from __future__ import annotations

import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class WaylandProtocolsBuilderTests(unittest.TestCase):
    def test_builder_is_pinned_and_data_only(self) -> None:
        path = ROOT / "tools/build-nyan-wayland-protocols.sh"
        text = path.read_text()
        self.assertIn("VERSION=1.49", text)
        self.assertIn("wayland-protocols-$VERSION.tar.xz", text)
        self.assertRegex(text, r"SHA256=[0-9a-f]{64}")
        self.assertIn("tools/extract-source.py", text)
        self.assertIn("-Dtests=false", text)
        self.assertIn("XML", text)
        self.assertIn("architecture-independent", text)
        self.assertIn("symlink in package payload", text)
        self.assertIn("unsupported package archive entry", text)

    def test_publisher_workflow_is_read_only_on_pr_and_main_only_on_publish(self) -> None:
        workflow = (ROOT / ".github/workflows/build-nyan-wayland-protocols.yml").read_text()
        self.assertIn('pull_request:\n    branches: [main]', workflow)
        self.assertIn('push:\n    branches: [main]', workflow)
        self.assertIn("if: github.event_name == 'push' && github.ref == 'refs/heads/main'", workflow)
        self.assertIn("permissions:\n      contents: write", workflow)
        self.assertIn("for arch in x86_64 i486 aarch64", workflow)
        self.assertIn("actions/upload-artifact@v4", workflow)

    def test_building_protocols_are_not_reported_available(self) -> None:
        catalog = (ROOT / "packages/catalog.tsv").read_text()
        row = next(line.split("\t") for line in catalog.splitlines() if line.startswith("wayland-protocols\t"))
        self.assertEqual(row[2], "building")
        self.assertIn("not yet in Nyan indexes", row[3])
        result = subprocess.run(
            ["python3", str(ROOT / "tools/validate-desktop-profiles.py")],
            capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("wayland-protocols: building (not yet installable)", result.stdout)

    def test_builder_shell_syntax(self) -> None:
        result = subprocess.run(["bash", "-n", str(ROOT / "tools/build-nyan-wayland-protocols.sh")], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
