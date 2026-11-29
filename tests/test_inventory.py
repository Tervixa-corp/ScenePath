"""Check the static UI registry snapshot; this does not test UI behavior."""
import csv
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCES = ("crates/ui-egui/src/menus.rs", "crates/ui-egui/src/panels/keyboard.rs")


class UiInventoryChecks(unittest.TestCase):
    def test_snapshot_tracks_literal_ui_declarations(self):
        declared = set()
        pattern = re.compile(r'uic!\(\s*"([^"\n]+)"\s*,\s*"([^"\n]+)"\s*,\s*\[')
        for source in SOURCES:
            text = (ROOT / source).read_text(encoding="utf-8").split("#[cfg(test)]", 1)[0]
            declared.update(pattern.findall(text))
        with (ROOT / "docs/ui-command-inventory.csv").open(encoding="utf-8", newline="") as file:
            rows = list(csv.DictReader(file))
        self.assertTrue(declared)
        self.assertEqual(declared, {(row["command_id"], row["label"]) for row in rows})
        self.assertEqual(len(rows), len(declared), "duplicate command declarations in snapshot")
        self.assertTrue(all(row["runtime_test"] == "not run" for row in rows))


if __name__ == "__main__":
    unittest.main()
