#!/usr/bin/env python3
"""Drive the real native desktop, not egui_kittest. Uses only generated test media.

Each tool gets a specific behavioral assertion; a pass is not exhaustive certification.
Run under an X11 desktop (CI uses Xvfb + Mesa and a virtual audio sink).
"""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import secrets
import socket
import subprocess
import sys
import time
import traceback

TOOLS = ["Selection", "TrackSelectForward", "TrackSelectBackward", "Ripple", "Rolling",
         "RateStretch", "Remix", "Razor", "Slip", "Slide", "Pen", "Rectangle", "Ellipse",
         "Hand", "Zoom", "Type", "VerticalType"]
GROUPS = [["Selection"], ["TrackSelectForward", "TrackSelectBackward"],
          ["Ripple", "Rolling", "RateStretch", "Remix"], ["Razor"], ["Slip", "Slide"],
          ["Pen", "Rectangle", "Ellipse"], ["Hand", "Zoom"], ["Type", "VerticalType"]]


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def enable_accessibility():
    # A bare virtual desktop has no screen reader to enable AT-SPI. Merely reading
    # the registry otherwise succeeds with an empty desktop and never activates AccessKit.
    from gi.repository import Gio, GLib
    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    bus.call_sync("org.a11y.Bus", "/org/a11y/bus", "org.freedesktop.DBus.Properties", "Set",
                  GLib.Variant("(ssv)", ("org.a11y.Status", "IsEnabled", GLib.Variant("b", True))),
                  None, Gio.DBusCallFlags.NONE, 5000, None)


def a11y_tree():
    import pyatspi
    root = pyatspi.Registry.getDesktop(0)
    rows = []

    def walk(node, depth):
        if len(rows) >= 250 or depth > 12:
            return
        rows.append({"depth": depth, "role": node.getRoleName(), "name": node.name,
                     "children": node.childCount})
        for child in node:
            if child is not None:
                walk(child, depth + 1)
    walk(root, 0)
    print(json.dumps({"nodes": rows, "limit": 250}))


class Desktop:
    def __init__(self, port, token, output):
        self.port, self.token, self.output = port, token, output
        self.serial = 0

    def call(self, method, params=None):
        self.serial += 1
        req = {"id": self.serial, "token": self.token, "method": method, "params": params or {}}
        with socket.create_connection(("127.0.0.1", self.port), timeout=40) as sock:
            sock.settimeout(60)
            stream = sock.makefile("rwb")
            stream.write((json.dumps(req) + "\n").encode())
            stream.flush()
            response = json.loads(stream.readline())
        # Deliberately never log the authenticated request or token.
        if not response.get("ok"):
            raise RuntimeError(f"{method}: {response.get('error', response)}")
        return response.get("result")

    def cmd(self, command, **params):
        return self.call("engine.execute", {"command": command, "params": params})

    def state(self):
        return self.call("ui.inspect")

    def settle(self):
        # Real presented frames, not a harness step. Give delayed menus/geometry a bounded interval.
        time.sleep(0.25)
        return self.state()

    def rect(self, element):
        deadline = time.monotonic() + 8
        while True:
            rows = self.call("ui.elements", {"prefix": element})
            for row in rows:
                if row["id"] == element:
                    return row["rect"]
            if time.monotonic() > deadline:
                raise AssertionError(f"visible element missing: {element}")
            self.settle()

    def click(self, element=None, x=None, y=None, **params):
        params.update({"id": element} if element else {"x": x, "y": y})
        self.call("ui.click", params)
        self.settle()

    def drag(self, x, y, dx, dy=0):
        self.call("ui.drag", {"from": {"x": x, "y": y},
                              "to": {"x": x + dx, "y": y + dy}, "steps": 16})
        self.settle()

    def select_tool(self, tool):
        # Choose the actual toolbar button/flyout; ui.set(tool=...) is not a tool test.
        ids = {r["id"] for r in self.call("ui.elements", {"prefix": "tools."})}
        if f"tools.{tool}" not in ids:
            self.click("tools.more")
            self.click(f"tools.overflow.{tool}")
        else:
            group = next(g for g in GROUPS if tool in g)
            if len(group) == 1:
                self.click(f"tools.{tool}")
            else:
                self.click(f"tools.{tool}", button="right")
                self.click(f"tools.select.{tool}")
        require(self.state()["ui"]["tool"] == tool, f"toolbar did not select {tool}")

    def sequence(self):
        return self.cmd("sequence.inspect")

    def clips(self, kind="video"):
        return [c for t in self.sequence()[kind] for c in t["items"]]

    def reset(self):
        self.call("ui.key", {"key": "Escape"})
        self.cmd("file.open", path=str(self.output / "baseline.spproj"))
        self.call("ui.set", {"workspace": "Editing", "mode": "Edit",
                             "timeline": {"pps": 115, "scroll": 0},
                             "program": {"zoom": None, "pan": [0, 0]}})
        self.cmd("playhead.set", seconds=2.5)
        self.settle()

    def center(self, clip):
        x, y, w, h = self.rect(f"timeline.clip.{clip}")
        return x + w / 2, y + h / 2

    def edge(self, clip):
        point = self.call("ui.timeline.locate", {"clip": clip, "edge": "out"})
        r = self.rect(f"timeline.clip.{clip}")
        return point["x"], r[1] + 8

    def capture(self, name):
        self.call("ui.screenshot", {"path": str(self.output / f"{name}.png")})
        (self.output / f"{name}-elements.json").write_text(json.dumps(
            self.call("ui.elements"), indent=2))
        (self.output / f"{name}-state.json").write_text(json.dumps(self.state(), indent=2))
        try:
            tree = subprocess.run([sys.executable, __file__, "--a11y"], capture_output=True,
                                  text=True, timeout=15)
            (self.output / f"{name}-accessibility.json").write_text(
                tree.stdout if tree.returncode == 0 else json.dumps({"error": tree.stderr}))
        except Exception as error:
            (self.output / f"{name}-accessibility.json").write_text(json.dumps({"error": str(error)}))


def exercise(d, tool, music):
    d.reset()
    before = d.clips()
    target = before[1]
    cid = target["clip"]
    if tool == "Remix":
        d.cmd("file.newSequence", name="Music remix acceptance", width=640, height=360,
              fps=24, video=1, audio=1)
        d.cmd("timeline.place", item=music, audioTrack="A1", video=False, seconds=0)
        target = d.clips("audio")[0]
        cid = target["clip"]
        d.cmd("timeline.select", clips=[cid])
        d.cmd("clip.remix.enable", clip=cid)
        d.call("ui.set", {"timeline": {"pps": 18, "scroll": 0}})
        d.settle()
    d.select_tool(tool)
    if tool in {"Selection", "TrackSelectForward", "TrackSelectBackward", "Slip", "Slide"}:
        x, y = d.center(cid)
        d.drag(x, y, 35)
        after = d.clips()
        changed = next(c for c in after if c["clip"] == cid)
        if tool == "Slip":
            require(changed["sourceIn"] != target["sourceIn"], "slip did not change source in")
            require((changed["start"], changed["duration"]) == (target["start"], target["duration"]),
                    "slip changed timeline span")
        elif tool == "Slide":
            require(changed["start"] != target["start"], "slide did not move clip")
            require(changed["duration"] == target["duration"], "slide changed clip duration")
            require(max(c["end"] for c in after) == max(c["end"] for c in before), "slide changed sequence extent")
        else:
            require(changed["start"] != target["start"], "drag did not move target")
            if tool.startswith("TrackSelect"):
                original = {c["clip"]: c["start"] for c in before}
                require(sum(c["start"] != original.get(c["clip"], c["start"]) for c in after) >= 2,
                        "track-select drag did not move multiple clips")
    elif tool in {"Ripple", "Rolling", "RateStretch", "Remix"}:
        x, y = d.edge(cid)
        d.drag(x, y, -32 if tool != "Remix" else -140)
        after = d.clips("audio" if tool == "Remix" else "video")
        changed = next(c for c in after if c["clip"] == cid)
        require(changed["duration"] < target["duration"], f"{tool} did not shorten clip")
        if tool == "Rolling":
            require(max(c["end"] for c in after) == max(c["end"] for c in before), "roll changed sequence extent")
        elif tool == "RateStretch":
            require(changed["speed"] != target["speed"], "rate stretch did not change speed")
        elif tool == "Ripple":
            require(after[2]["start"] < before[2]["start"], "ripple did not close later span")
    elif tool == "Razor":
        x, y = d.center(cid)
        d.click(x=x, y=y)
        require(len(d.clips()) == len(before) + 1, "razor did not split video clip")
        d.cmd("edit.undo")
        require(len(d.clips()) == len(before), "undo did not restore razor edit")
        d.cmd("edit.redo")
        require(len(d.clips()) == len(before) + 1, "redo did not restore razor cut")
    elif tool == "Pen":
        audio = d.clips("audio")[1]
        x, y, w, h = d.rect(f"timeline.clip.{audio['clip']}")
        volume = d.rect(f"timeline.clip.{audio['clip']}.volume")
        d.click(x=x + w * .35, y=volume[1] + volume[3] / 2)
        after = next(c for c in d.clips("audio") if c["clip"] == audio["clip"])
        count = lambda c: sum(p["keyframes"] for e in c["effects"] for p in e["params"].values())
        require(count(after) > count(audio), "pen did not add an audio keyframe")
    elif tool in {"Rectangle", "Ellipse", "Type", "VerticalType"}:
        x, y, w, h = d.rect("program.picture")
        if tool in {"Rectangle", "Ellipse"}:
            d.drag(x + w * .2, y + h * .25, w * .3, h * .3)
        else:
            d.click(x=x + w * .25, y=y + h * .3)
            d.call("ui.type", {"text": f"ScenePath {tool}"})
            d.call("ui.key", {"key": "Escape"})
            d.settle()
        layers = d.cmd("graphics.list")["layers"]
        kind = tool if tool in {"Rectangle", "Ellipse"} else "text"
        require(any(l["kind"] == kind for l in layers), f"{tool} did not create expected graphic")
        if kind == "text":
            require(any(f"ScenePath {tool}" in (l.get("text") or "") for l in layers), "typed text was not retained")
    elif tool == "Hand":
        d.call("ui.set", {"program": {"zoom": 2.0, "pan": [0, 0]}})
        d.settle()
        x, y, w, h = d.rect("program.picture")
        d.drag(x + w / 2, y + h / 2, 50, 25)
        require(d.state()["ui"]["program"]["pan"] != [0, 0], "hand did not pan monitor")
    elif tool == "Zoom":
        previous = d.state()["ui"]["timeline"]["pps"]
        x, y = d.center(cid)
        d.click(x=x, y=y)
        require(d.state()["ui"]["timeline"]["pps"] > previous, "zoom did not increase timeline scale")
    return {"scenario": "native toolbar selection and pointer/keyboard behavior", "result": "passed"}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--a11y", action="store_true")
    parser.add_argument("--app", type=Path)
    parser.add_argument("--cli", type=Path)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    if args.a11y:
        a11y_tree()
        return 0
    require(args.app and args.cli and args.output, "--app, --cli and --output are required")
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    require(not any(out.iterdir()), "--output must be an empty directory; existing files will not be overwritten")
    report = {"environment": "real eframe/winit desktop on Linux virtual X11/Mesa/audio",
              "not_verified": ["physical GPU/display/speakers", "screen-reader usability", "exhaustive tool edge cases"],
              "tools": {t: {"result": "blocked", "reason": "setup not complete"} for t in TOOLS}}
    app = None
    source, music_file = out / "sample.mp4", out / "music.wav"
    try:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", "testsrc2=size=640x360:rate=24:duration=8",
                        "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=48000:duration=8",
                        "-c:v", "libx264", "-pix_fmt", "yuv420p", "-c:a", "aac", "-shortest", str(source)], check=True)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i",
                        "aevalsrc=sin(2*PI*220*t)*(0.2+0.8*exp(-30*mod(t\\,0.5))):s=48000:d=32",
                        "-ac", "2", "-c:a", "pcm_s16le", str(music_file)], check=True)
        source_hash = digest(source)
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            port = sock.getsockname()[1]
        token = secrets.token_hex(32)
        env = dict(os.environ, FILMCRAFT_CONTROL_TOKEN=token)
        log = (out / "desktop.log").open("w")
        app = subprocess.Popen([str(args.app.resolve()), "--empty", "--no-recover", "--graphics", "software",
                                "--control", str(port), "--control-input-only", "--data-dir", str(out / "profile")],
                               stdout=log, stderr=subprocess.STDOUT, env=env)
        d = Desktop(port, token, out)
        deadline = time.monotonic() + 120
        while True:
            try:
                d.state()
                break
            except (OSError, ValueError):
                require(app.poll() is None, f"native app exited during startup ({app.returncode}); see desktop.log")
                require(time.monotonic() < deadline, "native app control startup timed out")
                time.sleep(.5)
        enable_accessibility()
        d.call("ui.resize", {"width": 1600, "height": 1000})
        d.call("ui.focus")
        imported = d.cmd("file.import", paths=[str(source), str(music_file)])
        (out / "import.json").write_text(json.dumps(imported, indent=2))
        items = imported["items"]
        require(len(items) == 2 and not imported.get("errors"), f"media import incomplete: {imported}")
        d.cmd("file.newSequence", name="Native tool acceptance", width=640, height=360, fps=24, video=2, audio=2)
        for frame in [0, 48, 96]:
            d.cmd("timeline.place", item=items[0], track="V1", audioTrack="A1", frame=frame,
                  sourceIn={"frame": 24}, duration={"frame": 48}, insert=False)
        d.cmd("file.saveAs", path=str(out / "baseline.spproj"))
        d.reset()
        d.capture("before")
        # Real playback must advance the timeline; virtual audio metrics are retained separately.
        d.cmd("playhead.set", seconds=0)
        d.call("ui.playback", {"action": "play"})
        time.sleep(2)
        playing = d.state()
        report["playback"] = {"advanced": playing["playhead"] > 0, "state": playing["playback"],
                              "stats": d.call("perf.stats")}
        d.call("ui.playback", {"action": "stop"})
        require(report["playback"]["advanced"], "native playback did not advance")
        require(playing["playback"]["audioClock"]
                and report["playback"]["stats"]["playback"]["audio"]["callbacks"] > 1,
                "native audio did not sustain callbacks on its device clock")
        tree = json.loads((out / "before-accessibility.json").read_text())
        nodes = tree.get("nodes", [])
        native_app = any(n.get("role") == "application" and n.get("name") == "scenepath"
                         and n.get("children", 0) > 0 for n in nodes)
        report["accessibility"] = {"native_application_found": native_app, "recorded_nodes": len(nodes)}
        require(native_app, "AT-SPI did not expose the native ScenePath application")
        for tool in TOOLS:
            try:
                report["tools"][tool] = exercise(d, tool, items[1])
            except Exception as error:
                report["tools"][tool] = {"result": "failed", "reason": str(error)}
                (out / f"{tool}-trace.txt").write_text(traceback.format_exc())
            try:
                d.capture(tool)
                (out / f"{tool}-sequence.json").write_text(json.dumps(d.sequence(), indent=2))
            except Exception as error:
                report["tools"][tool]["capture_error"] = str(error)
            print(f"::notice title=Native desktop tool {tool}::{json.dumps(report['tools'][tool])}", flush=True)
            (out / "report.json").write_text(json.dumps(report, indent=2))
        # A concrete sample edit, save/reopen in a new process, export and independent decode.
        d.reset()
        d.select_tool("Razor")
        x, y = d.center(d.clips()[1]["clip"])
        d.click(x=x, y=y)
        d.select_tool("Type")
        x, y, w, h = d.rect("program.picture")
        d.click(x=x + w * .2, y=y + h * .25)
        d.call("ui.type", {"text": "ScenePath native desktop edit"})
        d.call("ui.key", {"key": "Escape"})
        project = out / "edited.spproj"
        d.cmd("file.saveAs", path=str(project))
        edited = d.sequence()
        d.capture("edited")
        d.cmd("file.exportMedia", path=str(out / "edited.mp4"), format="h264", wait=True)
        reopened = subprocess.run([str(args.cli.resolve()), "--data-dir", str(out / "cli-profile"),
                                   "--project", str(project), "inspect", "sequence"], capture_output=True, text=True, check=True)
        reopened = json.loads(reopened.stdout)
        require(reopened["video"] == edited["video"] and reopened["audio"] == edited["audio"],
                "saved/reopened timeline differs")
        probe = subprocess.run(["ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json",
                                str(out / "edited.mp4")], capture_output=True, text=True, check=True)
        probe = json.loads(probe.stdout)
        require({"video", "audio"} <= {s["codec_type"] for s in probe["streams"]}, "export is missing video/audio")
        subprocess.run(["ffmpeg", "-v", "error", "-xerror", "-i", str(out / "edited.mp4"),
                        "-map", "0:v:0", "-map", "0:a:0", "-f", "null", "-"], check=True)
        require(digest(source) == source_hash, "source media was modified")
        report["workflow"] = {"result": "passed", "source_sha256": source_hash, "probe": probe,
                              "actions": ["native razor gesture", "native typed title", "save", "fresh-process reopen",
                                          "export", "independent video/audio decode", "source preservation"]}
        d.call("app.quit")
        app.wait(timeout=20)
    except Exception as error:
        report["fatal"] = str(error)
        (out / "fatal-trace.txt").write_text(traceback.format_exc())
    finally:
        if app and app.poll() is None:
            app.terminate()
            try:
                app.wait(timeout=10)
            except subprocess.TimeoutExpired:
                app.kill()
                app.wait()
        (out / "report.json").write_text(json.dumps(report, indent=2))
        print("::notice title=Native desktop summary::" + json.dumps({
            "tools": {k: v["result"] for k, v in report["tools"].items()},
            "fatal": report.get("fatal"), "workflow": report.get("workflow", {}).get("result")}), flush=True)
        # Small visual diagnostic carried by check annotations; full PNG/state/tree stay in artifacts.
        shot = out / "edited.png"
        if not shot.exists():
            shot = out / "before.png"
        if shot.exists():
            from PIL import Image
            thumb = out / "desktop-review.jpg"
            image = Image.open(shot).convert("RGB")
            image.thumbnail((1280, 800))
            image.save(thumb, quality=65)
            encoded = base64.b64encode(thumb.read_bytes()).decode()
            chunks = [encoded[i:i+30000] for i in range(0, len(encoded), 30000)]
            for i, chunk in enumerate(chunks):
                print(f"::notice title=Desktop screenshot {i+1} of {len(chunks)}::{chunk}")
    return int("fatal" in report or any(v["result"] != "passed" for v in report["tools"].values()))


if __name__ == "__main__":
    sys.exit(main())
