# Real native Linux desktop acceptance

## Scope

This test launches the actual `scenepath` eframe/winit executable on an X11 desktop,
not the egui unit-test harness. The committed driver is
[`scripts/desktop_acceptance.py`](../scripts/desktop_acceptance.py).
It selects tools through actual toolbar buttons/flyouts and injects pointer/keyboard
input through the application's authenticated control interface. Setup/import and
state inspection use engine commands. This is automated desktop interaction, not a
human operating a mouse or an installed Premiere comparison.

GitHub Actions supplies Xvfb, Openbox, Mesa software rendering, a PulseAudio null sink,
and AT-SPI tooling. It cannot establish physical GPU/display, microphone/speaker,
screen-reader usability or cross-platform equivalence.

## Why this was not installed inside the Arena sandbox

The sandbox is Debian 12, but has no Rust/Cargo, FFmpeg/ffprobe, X server or complete
rendering/audio runtime. Direct connection attempts to the Debian package host and
Cargo registry failed with TLS connection errors. Having a Linux kernel alone does
not supply a native application's build/runtime dependencies. The real-window test
therefore runs on a provisioned Linux Actions runner. Do not describe it as a local
sandbox GUI session.

## Generated sample media

No user footage or third-party stock assets are used. The driver generates:

- An eight-second 640×360, 24 fps H.264/AAC MP4 with procedural moving test patterns
  and a 440 Hz sine tone.
- A 32-second stereo WAV with a generated beat-envelope tone for music-remix testing.

The initial timeline contains three adjacent two-second A/V excerpts with source
handles. Each tool case reopens the same baseline project. A separate final example
uses the native Razor and Type tools, saves a project, reopens it in a fresh CLI
process, exports H.264, independently decodes both video and audio, and checks that
the source bytes were unchanged. Fixture generation commands are committed in the
driver; the report records the source SHA-256. Generated media stays in CI artifacts,
not Git.

## Tool-specific acceptance assertions

A pass applies to the named scenario, **not every parameter or modifier combination**.

| Tool | Native interaction and observable assertion |
|---|---|
| Selection | Drag middle timeline clip; its start changes. |
| Track Select Forward | Drag from middle clip; multiple clip starts change. |
| Track Select Backward | Drag from middle clip; multiple clip starts change. |
| Ripple | Drag clip Out inward; clip shortens and following clip moves earlier. |
| Rolling | Drag shared edge; clip shortens without changing the sequence extent. |
| Rate Stretch | Drag Out inward; duration and playback speed change. |
| Remix | Enable remix on generated music; use Remix Out-edge drag to shorten it. This is not a listening-quality assessment. |
| Razor | Click clip interior; a video clip is split; undo and redo restore the corresponding clip counts. |
| Slip | Drag interior; source In changes while timeline start/duration remain unchanged. |
| Slide | Drag interior; start changes, duration and overall sequence extent remain unchanged. |
| Pen | Click audio volume line; a parameter keyframe is added. |
| Rectangle | Drag in Program monitor; a rectangle graphic layer is created. |
| Ellipse | Drag in Program monitor; an ellipse graphic layer is created. |
| Hand | Drag magnified Program monitor; pan changes. |
| Zoom | Click timeline; timeline scale increases. |
| Type | Click Program monitor and type; the text is retained in a graphic layer. |
| Vertical Type | Use Vertical Type, click and type; text is retained. Independent glyph-orientation fidelity is not certified by this basic case. |

Screenshots, automation elements, state, sequence snapshots and attempted AT-SPI tree
reads are retained for each tool. A capture error remains visible in the report and
must not be confused with a complete visual/accessibility verification.

## Running it on an already-provisioned Linux desktop

Use an **empty output directory**; the driver refuses to overwrite existing contents.
Use an isolated test session: it activates the app's window and plays a generated tone.

```sh
cargo build --locked -p scenepath -p scenepath-cli
OUT="$(mktemp -d)"
python3 scripts/desktop_acceptance.py \
  --app target/debug/scenepath \
  --cli target/debug/scenepath-cli \
  --output "$OUT"
```

A graphical session, FFmpeg/ffprobe, Pillow, and the normal native dependencies are
required. AT-SPI Python tooling is used for accessibility evidence when available.
The Actions `desktop-audit` scope provisions the virtual environment. It uploads
`native-linux-desktop-acceptance`, including the sample source, edited output,
projects, screenshots, state and logs. The `desktop-evidence` scope inspects an
existing run's report without repeating the editor test.

## Recorded attempts

- Initial desktop run [46459537077](https://github.com/Tervixa-corp/ScenePath/actions/runs/46459537077)
  built both native executables, then **failed before tool testing**. Startup logs
  identified missing `libxkbcommon-x11.so`. Every tool was correctly recorded as
  blocked, not passed. The virtual desktop and Linux setup documentation were updated
  to install `libxkbcommon-x11-dev`.
- Rerun [46463848400](https://github.com/Tervixa-corp/ScenePath/actions/runs/46463848400)
  targets revision `86e9b639044bb501879b1690e4d6023771c41966` with that runtime dependency,
  independent monitor reset between cases and per-tool evidence capture. Its result
  was pending when this initial log was written.

No native desktop pass is inferred from compilation or from the earlier 866-case
headless suite. Keep actual run outcomes separate from the intended assertions above.

### Rerun outcome and important limitations

Run 46463848400 completed successfully in 13m39s. Its report records all 17
basic tool scenarios passed and the saved/reopened/exported sample workflow passed.
Playback advanced, showing 21 frames with zero reported drops during the short
observation. This is not a sustained performance measurement.

Evidence inspection found three unresolved problems despite the green automation:

1. **Visual presentation is not accepted.** The retrieved `desktop-review.jpg`
   shows a largely grey window with corrupted/compressed UI content near its top.
   State assertions do not establish correct on-screen rendering. Whether this is
   the app/software-renderer presentation or capture/readback path needs diagnosis.
2. **Live audio is not accepted.** The desktop log reports audio output stalled
   after one second and playback continued without sound. `audioClock` was false
   and only one audio callback was recorded. Exported-audio decode is a separate
   check and does not prove live playback audio.
3. **Accessibility is not accepted.** Both AT-SPI snapshots contain only the
   desktop root and zero application children. Automation-element availability
   does not demonstrate an accessible native tree or screen-reader usability.

Thus the accurate outcome is **partial native desktop acceptance**, not a fully
working or visually validated editor. Tool state changes and output checks passed;
visible presentation, live sound and accessibility remain unresolved. The workflow's
exit status currently reflects the committed basic scenario assertions, not those
three broader acceptance conditions. Artifact `native-linux-desktop-acceptance`
(ID 15398824904, approximately 11.7 MB) retains the detailed evidence for 14 days.
