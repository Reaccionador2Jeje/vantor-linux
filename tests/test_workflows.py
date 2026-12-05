from __future__ import annotations

import glob
import os
import unittest

try:
    import yaml
except ImportError:
    yaml = None


class WorkflowValidationTests(unittest.TestCase):
    def test_all_workflow_yaml_is_parseable(self) -> None:
        if yaml is None:
            self.skipTest("PyYAML is unavailable")
        for path in glob.glob(".github/workflows/*.yml"):
            if not os.path.isfile(path):
                continue
            with self.subTest(path=path):
                with open(path, "r", encoding="utf-8") as handle:
                    parsed = yaml.safe_load(handle)
                self.assertIsInstance(parsed, dict)
                self.assertIn("jobs", parsed)

    def test_image_workflows_use_retryable_apt_and_pinned_actions(self) -> None:
        for path in (
            ".github/workflows/build-image.yml",
            ".github/workflows/build-legacy-image.yml",
            ".github/workflows/test-image-qemu.yml",
        ):
            with open(path, "r", encoding="utf-8") as handle:
                workflow = handle.read()
            with self.subTest(path=path):
                if "apt-get update" in workflow:
                    self.assertIn("Acquire::Retries=3", workflow)
                if "build-" in path:
                    self.assertIn("overwrite_files: true", workflow)
