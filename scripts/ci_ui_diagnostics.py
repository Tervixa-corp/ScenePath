#!/usr/bin/env python3
"""Surface individual Rust UI-test failures as GitHub annotations.

The complete log remains the Actions artifact. This helper reports excerpts,
not a substitute for that log, and it does not change the test outcome.
"""
import re
import sys
from pathlib import Path


def escape(text):
    return text.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def main():
    if len(sys.argv) not in (2, 3):
        raise SystemExit("usage: ci_ui_diagnostics.py <log> [start-index]")
    start = int(sys.argv[2]) if len(sys.argv) == 3 else 0
    if start < 0:
        raise SystemExit("start-index must be nonnegative")
    text = Path(sys.argv[1]).read_text(encoding="utf-8", errors="replace")
    parts = re.split(r"(?m)^---- (.+?) stdout ----\s*$", text)
    sections = list(zip(parts[1::2], parts[2::2]))
    if not sections:
        summary = next((line for line in reversed(text.splitlines()) if line.startswith("test result: ok.")), None)
        if summary:
            print(f"::notice title=UI audit summary::{escape(summary)}")
            return
        raise SystemExit("No Rust test failure sections or passing summary found in the log")
    # GitHub limits each step to ten error annotations; process one batch per step.
    for name, body in sections[start:start + 10]:
        body = body.split("\nfailures:\n", 1)[0].strip()
        if len(body) > 1400:
            body = body[:1000] + "\n... excerpt truncated ...\n" + body[-350:]
        print(f"::error title={escape(name.replace('::', ' / '))}::{escape(body)}")
    lines = [line for line in text.splitlines() if line.startswith("test result:")]
    if lines:
        print(f"::notice title=UI audit summary::{escape(lines[-1])}")


if __name__ == "__main__":
    main()
