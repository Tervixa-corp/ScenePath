# Local validation using the supplied Rust and crate archives

## Environment and preparation

This pass ran in the Arena Debian 12 x86-64 sandbox, not GitHub Actions.
Rust 1.100.0 and Cargo 1.100.0 were installed into `.cache/rust-toolchain` from
the user's three Drive archive parts. The reconstructed archive matched the
supplied SHA-256 file. That is an integrity check against the supplied checksum,
not an independent vendor-signature verification.

All 955 registry package archives were SHA-256 verified against the existing
`Cargo.lock`. They were unpacked into a private Cargo directory source with
per-file checksum manifests. The pinned Git dependencies were fetched from
GitHub. `cargo metadata --locked` succeeded. No dependency versions or project
lockfile entries were changed by this pass.

## Commands

```sh
export PATH="$PWD/.cache/rust-toolchain/bin:$PATH"
export CARGO_HOME="$PWD/.cache/drive-crates/cargo-home"
export CARGO_INCREMENTAL=0
CFG=.cache/drive-crates/offline-config.toml
cargo test --locked --offline --config "$CFG" -p filmcraft-time -p filmcraft-project
cargo test --locked --offline --config "$CFG" \
  -p filmcraft-color -p filmcraft-captions -p filmcraft-scopes -p filmcraft-edit
cargo build --locked --offline --config "$CFG" -p scenepath-cli
cargo test --locked --offline --config "$CFG" \
  -p filmcraft-engine -p filmcraft-audio-dsp -p filmcraft-render -p filmcraft-interchange
python3 -m unittest discover -s tests -v
git diff --check
```

The private config replaces crates.io with `.cache/drive-crates/vendor`. It does
not replace pinned Git dependencies or alter repository Cargo configuration.
Caches/toolchains/build outputs are not committed and may need restoration if
the sandbox is recreated.

## Results

| Check | Outcome |
|---|---|
| Time/project invocation | 94 passed, 0 failed |
| Captions/color/edit/scopes invocation | 156 passed, 0 failed, 1 existing ignored |
| Engine/audio DSP/render/interchange invocation, including their integration binaries | 1,604 passed, 0 failed, 8 existing ignored |
| Total Rust test-runner results | **1,854 passed, 0 failed, 9 ignored** |
| Python checks | 11 passed |
| Working-tree whitespace check | Passed |
| Canonical `scenepath-cli` build | Passed; version/help launched |
| Canonical desktop build | Blocked by missing native build dependencies |

Important: these are test-runner counts, not proof that every optional
external-oracle branch executed. FFmpeg/ffprobe were not available locally;
existing tests that return early without those programs are not independent
media-oracle acceptance. Tests were not edited, weakened or newly ignored.

The initial broad-test compilation filled the 21 GB filesystem with incremental
compiler output and failed while writing pre-LTO bitcode. After the process
stopped, only `target/debug/incremental` was removed. Retrying with
`CARGO_INCREMENTAL=0` completed successfully. This was a build-storage failure,
not a reproduced application defect.

## Direct local CLI exercise

The built executable was copied to `.cache/local-install/bin/scenepath-cli`.
Using that installed copy:

- Created/saved a 320x180 project and reopened it in another process.
- Rendered a blank sequence frame to a 320x180 PNG (not video-content fidelity).
- Generated an original one-second 48 kHz stereo PCM sine-wave WAV using Python.
- Imported it, placed it on A1, saved/reopened the project, and exported WAV.
- Independently parsed the exported file with Python's `wave` module: one second,
  stereo, 16-bit PCM, nonzero samples. This basic check is not spectral fidelity.
- Confirmed the generated source file's SHA-256 was unchanged.

Detailed local logs and scratch outputs are under `.cache/local-validation`,
including `audio-smoke-report.json`. No user media was used or uploaded.

## Still blocked or unresolved

The desktop build stopped in `alsa-sys` because `pkg-config` is absent; the ALSA
development/runtime environment is also not installed. Xvfb and a complete
native rendering/audio environment remain absent. `apt-get update` could not
reach Debian's package server. The pinned FFmpeg GitHub release download failed
when redirected to `release-assets.githubusercontent.com`.

Thus this pass installed and exercised the **CLI**, not the desktop GUI. The
previous real-window evidence's visual corruption, stalled live audio and empty
AT-SPI application tree remain unresolved. They are documented separately in
`NATIVE-DESKTOP-ACCEPTANCE.md`. No app source fix is claimed in this pass: the
completed local tests did not reproduce a failing application assertion, and
changing application code to work around missing OS dependencies would conceal
rather than solve the environment problem. Full GUI installation, native UI
regressions, external media oracles, physical-device acceptance and Windows/macOS
local acceptance are not certified by these results.
