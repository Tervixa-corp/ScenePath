#!/usr/bin/env python3
"""Compare generated phone fixture/export via FFmpeg, without changing test assertions.

This reports whether the test's gray oracle agrees with separately decoded RGB. It is
not a general color-management oracle and cannot establish visual quality or timing.
"""
import math
import subprocess
import sys
from pathlib import Path

W, H = 80, 60


def frame(path, fmt, source):
    filters = ("fps=30," if source else "") + f"scale={W}:{H}:flags=area,format={fmt},select=eq(n\\,20)"
    result = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(path), "-map", "0:v:0", "-vf", filters,
         "-frames:v", "1", "-fps_mode", "passthrough", "-f", "rawvideo", "-"],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True,
    ).stdout
    expected = W * H * (3 if fmt == "rgb24" else 1)
    if len(result) != expected:
        raise ValueError(f"{path}: expected {expected} bytes, got {len(result)}")
    return result


def metrics(a, b):
    if len(a) != len(b) or not a:
        raise ValueError("arrays must be non-empty and equal in length")
    ma = sum(a) / len(a)
    mb = sum(b) / len(b)
    var = sum((x - ma) ** 2 for x in a)
    slope = sum((x - ma) * (y - mb) for x, y in zip(a, b)) / var if var else math.nan
    return f"mean={ma:.3f}/{mb:.3f}, MAE={sum(abs(x-y) for x,y in zip(a,b))/len(a):.3f}, fit={slope:.4f}*source+{mb-slope*ma:.3f}"


def luma(rgb, coeff):
    return [sum(coeff[c] * rgb[i + c] for c in range(3)) for i in range(0, len(rgb), 3)]


def main():
    if len(sys.argv) != 2:
        raise SystemExit("usage: analyze_phone_diagnostics.py <artifact-directory>")
    root = Path(sys.argv[1])
    source, output = root / "phone-source.mp4", root / "phone-export.mp4"
    sg, og = frame(source, "gray", True), frame(output, "gray", False)
    sr, or_ = frame(source, "rgb24", True), frame(output, "rgb24", False)
    lines = [f"gray oracle source vs output: {metrics(sg, og)}",
             f"independent RGB source vs output: {metrics(sr, or_)}"]
    for name, coeff in [("BT.601", (.299, .587, .114)), ("BT.709", (.2126, .7152, .0722))]:
        sl, ol = luma(sr, coeff), luma(or_, coeff)
        lines.append(f"{name} RGB luma source vs output: {metrics(sl, ol)}")
        lines.append(f"{name} source gray vs RGB luma: {metrics(sg, sl)}")
        lines.append(f"{name} output gray vs RGB luma: {metrics(og, ol)}")
    text = "\n".join(lines)
    print(text)
    print("::notice title=Phone frame color comparison::" + text.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A"))


if __name__ == "__main__":
    main()
