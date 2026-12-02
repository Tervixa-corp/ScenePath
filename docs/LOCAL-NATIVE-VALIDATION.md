# Local native validation with the uploaded dependencies

## Scope and integrity

This pass used the Arena Debian 12 x86-64 sandbox, not a hosted CI result.
The supplied Rust 1.100.0 archive was reassembled and matched its supplied SHA-256.
All 955 locked registry crates were checked against `Cargo.lock` checksums and
restored as a private Cargo directory source. Pinned Git dependencies came from
GitHub; dependency versions and lockfile entries were not changed by this pass.

All twelve supplied Debian/media ZIPs passed CRC checks, safe-path checks and
reassembly-manifest size/SHA-256 checks. The native bundle contained 277 Debian
packages and the desktop bundle contained 405 (overlapping packages were deduplicated).
A local-only APT source installed the selected build/desktop dependencies with
`--no-install-recommends`; it did not enable an external package source or remove
packages. This installed pkg-config, ALSA/udev/Wayland/X11/GL development libraries,
Xvfb/Openbox, Mesa Vulkan, PulseAudio, DBus, AT-SPI and Python inspection libraries.
The uploaded FFmpeg and ffprobe binaries both launched and reported
`N-129410-g7deb6639f9-20261130`. This is integrity verification of supplied artifacts,
not independent vendor-signature verification or software-license selection.

## Build, install and regressions

```sh
export PATH="$PWD/.cache/rust-toolchain/bin:$PWD/.cache/local-install/bin:$PATH"
export CARGO_HOME="$PWD/.cache/drive-crates/cargo-home"
export CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 CARGO_BUILD_JOBS=2
export RUST_MIN_STACK=8388608
CFG=.cache/drive-crates/offline-config.toml
cargo build --locked --offline --config "$CFG" -p scenepath -p scenepath-cli
cargo test --locked --offline --config "$CFG" \
  -p filmcraft-time -p filmcraft-project -p filmcraft-engine \
  -p filmcraft-audio-dsp -p filmcraft-render -p filmcraft-interchange \
  -p filmcraft-color -p filmcraft-captions -p filmcraft-scopes -p filmcraft-edit
python3 -m unittest discover -s tests -v
```

- Both native desktop and CLI built successfully (initial build: 25m21s, three jobs).
- Both executables were installed into `.cache/local-install/bin` and launched.
- The Rust invocation completed: **1,854 passed, zero failed, nine existing ignored**.
  FFmpeg/ffprobe were on PATH for this invocation; this does not independently prove
  every optional oracle branch or codec was exercised.
- Python checks: **11 passed**. `desktop_acceptance.py` also passed `py_compile`.
- `cargo fmt -p scenepath --check` reported preexisting formatting differences in
  `build.rs`, `profile_root.rs` and other existing work. These were not reformatted.
- `git diff --check` passed. Clippy, the full UI suite, Windows and macOS were not
  rerun in this local pass.

Caches, installed packages and build products are sandbox state, not a portable
installer or release; they may need restoration after sandbox recreation.

## Reproduced defects and changes

1. The installed stable desktop printed `filmcraft 0.21.0` for `--version` and
   `filmcraft:` for an invalid argument, despite the executable/help using ScenePath.
   Corrected these two user-facing labels, preserving legacy environment variables,
   command IDs, formats and attribution. Rebuilt both canonical targets; the installed
   binary now prints `ScenePath 0.21.0`. A real invalid-argument subprocess prints
   `scenepath:` and exits 2; the version subprocess exits 0 without stderr.
2. The native acceptance driver queried AT-SPI without enabling it. In a bare virtual
   desktop this returned a successful JSON snapshot with only the desktop root.
   The driver now enables `org.a11y.Status.IsEnabled` over the session bus, and
   requires a populated native ScenePath application node before accepting tools.
   The local enabled-bus probe recorded **194 nodes**, including the application and
   native frame. This is not a screen-reader usability assessment or proof of complete
   control names, roles, states and keyboard navigation.
3. The old playback gate checked only timeline advancement, which could pass on a
   silent wall-clock fallback. The driver now also requires the audio clock and more
   than one actual device callback. No existing assertion was removed or weakened.

No workflow changes, dependency upgrades, test ignores, releases or publication were
made by this pass. The existing ScenePath working name remains legally uncleared.

## Native runtime evidence and remaining failures

The real eframe/winit window launched under Xvfb at 1600x1000 with Mesa llvmpipe.
Readback screenshots inspected locally showed normal panels, text, timeline clips
and the procedural test-pattern preview. The earlier hosted grey/corrupt capture
was **not reproduced** locally; it is not established as fixed on other Mesa/driver
versions. Accessibility snapshots were read alongside screenshots.

A cold virtual PulseAudio null sink reproduced the audio stall: one callback, no
subsequent samples before the application's one-second stall fallback. A standalone
probe using the application's real `CpalOut` also paused after its first 512 frames,
then resumed after roughly two seconds if left open. The app stops that stream at
its stall deadline, so this cold-start interaction remains unresolved.

For diagnosis only, a separate run kept the virtual sink active with a silent
`pacat` stream (48 kHz stereo, 20 ms requested latency, started three seconds before
the app). This did not substitute generated audio for app output or change app
code. It allowed **567 app device callbacks, zero reported underruns/missing frames**
in the recorded playback sample, with the audio clock active. That warm-sink result
is not a cold-start fix, a physical-speaker test or sustained performance acceptance.
The sample reported high frame drops on this software-rendered, resource-constrained
sandbox while compilation was also running.

The stricter native run did **not** pass: all 17 tool scenarios failed with
`ui.elements: no UI pass ran before the control request deadline`, and the final
edit/export workflow could not complete. Screenshots/state could still be captured.
Do not reuse the historical hosted 17-tool pass as the outcome of this local run.
An isolated follow-up without concurrent Rust tests completed successfully:

- **All 17 native tool scenarios passed**, with the stricter audio/native-tree gates.
- Native Razor and Type edits were saved, reopened in a new CLI process, and exported.
- ffprobe found 640x360/24 fps H.264 plus 48 kHz stereo AAC. FFmpeg independently
  decoded both streams with `-xerror`. Source SHA-256 was unchanged:
  `d693703cb72e1a8692e29152d3e2f4d85b7c4593fca057234b47f622d196d39b`.
- The isolated playback sample recorded 531 device callbacks, zero underruns and
  missing frames, and an active audio clock. It still reported 29 dropped frames
  and six shown frames: this is **not real-time playback performance acceptance**.
- The initial native accessibility snapshot had 194 nodes. The edited snapshot
  reached the 250-node capture limit, with application/frame, button, entry, tab,
  slider, menu and other roles. Some nodes had unknown roles; completeness and
  screen-reader usability remain unverified.
- The edited screenshot was inspected alongside that tree and showed the added
  title, graphic clip, split source clip and normal application panels.

This follow-up used the explicitly warmed virtual sink described above. It does
not supersede the cold-start failure. Treat the timeouts during concurrent
compilation as resource-contention evidence, not as fixed application defects.

To reproduce the warm-sink diagnostic within the same isolated Xvfb/DBus/audio
session, start `pacat --playback --raw --rate=48000 --channels=2 --latency-msec=20
/dev/zero` in the background, wait three seconds, run the driver, then stop that
keepalive process. Do not use this diagnostic preparation to claim cold-start
acceptance. Run GUI acceptance separately from CPU-intensive compilation/tests.
The driver itself does not silently warm audio or relax its gates.

Detailed transient evidence is under `.cache/provisioning`, `.cache/native-probe`,
`.cache/native-acceptance`, `.cache/native-acceptance-warm` and
`.cache/native-acceptance-isolated`. These paths are not persistent evidence
storage; this report preserves the observed outcomes. A compact machine-readable
summary is retained at `docs/validation/local-native-results.json`.
