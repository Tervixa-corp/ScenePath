"""Validate the source snapshot; does not run or certify UI tests."""
import csv
import importlib.util
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("inventory_ui_tests", ROOT / "scripts/inventory_ui_tests.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class UiTestInventoryChecks(unittest.TestCase):
    def test_snapshot_tracks_declarations_and_ignored_attributes(self):
        with (ROOT / "docs/ui-test-inventory.csv").open(encoding="utf-8", newline="") as f:
            rows = list(csv.reader(f))
        self.assertEqual(rows[0], ["test_id", "source", "ignored_by_default", "execution_result"])
        self.assertEqual(rows[1:], [list(row) for row in module.declarations()])
        self.assertGreater(len(rows), 1)
        self.assertEqual(len(rows) - 1, len({row[0] for row in rows[1:]}))
        test_attributes = sum(p.read_text(encoding="utf-8").count("#[test]") for p in module.TEST_DIR.glob("*.rs"))
        self.assertEqual(len(rows) - 1, test_attributes, "snapshot missed a test attribute")


if __name__ == "__main__":
    unittest.main()
