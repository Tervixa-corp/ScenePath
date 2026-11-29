#!/usr/bin/env python3
"""Snapshot declared headless UI integration tests; declarations are not results.

This covers only #[test] functions in crates/ui-egui/tests/it/*.rs. Unit tests,
other integration targets, dynamically generated controls and manual checks are
outside this snapshot. Store actual execution results in a separate test ledger.
"""
import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEST_DIR = ROOT / "crates/ui-egui/tests/it"
ATTR_FN = re.compile(r'((?:^[ \t]*#\[[^\n]*\][ \t]*\n)+)[ \t]*(?:pub\s+)?(?:async\s+)?fn\s+(\w+)\s*\(', re.MULTILINE)


def declarations():
    rows = []
    for path in sorted(TEST_DIR.glob("*.rs")):
        text = path.read_text(encoding="utf-8")
        for match in ATTR_FN.finditer(text):
            attrs, name = match.groups()
            if not re.search(r'#\[test\]', attrs):
                continue
            ignored = bool(re.search(r'#\[ignore(?:\s*=|\s*\])', attrs))
            fn_line = text.count("\n", 0, match.start(2)) + 1
            rows.append((f"{path.stem}::{name}", f"{path.relative_to(ROOT)}:{fn_line}",
                         "yes" if ignored else "no", "not recorded in this static snapshot"))
    return rows


def main():
    rows = declarations()
    path = ROOT / "docs/ui-test-inventory.csv"
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(("test_id", "source", "ignored_by_default", "execution_result"))
        writer.writerows(rows)
    print(f"Wrote {len(rows)} UI integration test declarations ({sum(r[2] == 'yes' for r in rows)} ignored) to {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
