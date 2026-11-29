"""Checks for the UI audit log annotation helper; these are not UI runtime tests."""
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "ci_ui_diagnostics.py"


class UiDiagnosticsTests(unittest.TestCase):
    def run_log(self, text, *args):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "test.log"
            path.write_text(text, encoding="utf-8")
            return subprocess.run([sys.executable, str(SCRIPT), str(path), *args], capture_output=True, text=True)

    def test_annotations_are_batched_and_names_do_not_break_commands(self):
        log = "\n".join(f"---- module::case_{i} stdout ----\nerror {i}%\n" for i in range(15))
        log += "\nfailures:\n\ntest result: FAILED. 0 passed; 15 failed; 0 ignored\n"
        first = self.run_log(log)
        second = self.run_log(log, "10")
        self.assertEqual((first.returncode, second.returncode), (0, 0))
        self.assertEqual(first.stdout.count("::error title="), 10)
        self.assertEqual(second.stdout.count("::error title="), 5)
        self.assertIn("::error title=module / case_0::error 0%25", first.stdout)
        self.assertIn("::error title=module / case_14::error 14%25", second.stdout)
        self.assertIn("test result: FAILED", first.stdout)

    def test_missing_sections_fail_visibly(self):
        result = self.run_log("build failed before tests ran")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("No Rust test failure sections", result.stderr)

    def test_successful_suite_surfaces_summary(self):
        result = self.run_log("test result: ok. 12 passed; 0 failed; 1 ignored")
        self.assertEqual(result.returncode, 0)
        self.assertIn("::notice title=UI audit summary::test result: ok. 12 passed", result.stdout)

    def test_invalid_start_index_is_rejected(self):
        result = self.run_log("irrelevant", "-1")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("must be nonnegative", result.stderr)


if __name__ == "__main__":
    unittest.main()
