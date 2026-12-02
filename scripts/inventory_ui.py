#!/usr/bin/env python3
"""Snapshot literal UI command declarations. This is an inventory, not a test.

Dynamic panel commands, engine registry commands, conditional controls and widget instances are
not covered; generate the runtime inventory once a desktop build is available.
"""
import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCES = ("crates/ui-egui/src/menus.rs", "crates/ui-egui/src/panels/keyboard.rs")
PATTERN = re.compile(r'uic!\(\s*"([^"\n]+)"\s*,\s*"([^"\n]+)"\s*,\s*\[([^\]]*)\]')


def main():
    rows = []
    for source in SOURCES:
        text = (ROOT / source).read_text(encoding="utf-8")
        # Declarations appear before test modules; don't count examples in tests.
        text = text.split("#[cfg(test)]", 1)[0]
        for match in PATTERN.finditer(text):
            line = text.count("\n", 0, match.start()) + 1
            menu = " > ".join(re.findall(r'"([^"\n]+)"', match.group(3)))
            rows.append((match.group(1), match.group(2), menu, f"{source}:{line}", "not run"))
    destination = ROOT / "docs/ui-command-inventory.csv"
    with destination.open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(("command_id", "label", "menu_path", "source", "runtime_test"))
        writer.writerows(sorted(rows))
    print(f"Wrote {len(rows)} literal UI command declarations to {destination.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
