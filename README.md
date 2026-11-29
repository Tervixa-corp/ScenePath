# Tervixa ScenePath — experimental native editor

ScenePath is a work-in-progress Rust desktop editor by Tervixa Forge, based on FilmCraft. This is **not a release**, not a verified interactive editing workflow, and not feature- or reliability-equivalent to Premiere Pro or FilmCraft. Do not use this build for irreplaceable work; back up projects and source media first. “ScenePath” is a working name, not a claim of trademark clearance. The interface follows common non-linear editing workflow conventions; no Adobe artwork, icons or layout assets are copied, and no Adobe endorsement is implied.

## Build and run

- Rust **1.95 or newer**, Cargo, a working native C toolchain, network access to GitHub and crates.io for dependencies, a desktop session and an appropriate graphics driver are required.
- Linux (development target): install ALSA, X11 and Wayland development packages and `pkg-config`, then run `cargo run --locked -p scenepath -- --empty`. Depending on the distribution the packages include `libasound2-dev libx11-dev libxrandr-dev libxi-dev libxcursor-dev libwayland-dev libxkbcommon-dev`. Linux desktop compilation passes in GitHub CI; the windowed graphical run has not been verified here (no display).
- Windows: install Rust and the Visual Studio C++ build tools; `cargo run --locked -p scenepath`. macOS: install Rust and Xcode command-line tools (untested). Windows release compilation, a `--version` smoke test and an end-to-end headless export check passed in GitHub CI for `bdd83f3`; GUI use and macOS remain untested.
- The integration contains both `scenepath` (Tervixa ScenePath) and legacy `filmcraft` native app/CLI packages; they are not yet unified. Project dialogs default to `.spproj` and also accept `.fcproj`; the schema derives from FilmCraft. Comprehensive compatibility and migration have not been verified. ScenePath uses separate default settings/recovery folders.
- A nonfunctional web-package stub retains the upstream manifest for the pinned lockfile; **ScenePath has no browser UI or embedded webview**.

### Experimental Windows setup

`.github/workflows/windows-installer.yml` builds the native app on every push to an `arena/**` branch: it verifies layering and asset attribution, compiles `scenepath.exe`/`scenepath-cli.exe` for `x86_64-pc-windows-msvc`, runs foundation/UI-catalog tests and an end-to-end `.spproj` → H.264 MP4 + WAV export check, builds the NSIS-based unsigned `Tervixa-ScenePath-Setup.exe` (plus a portable ZIP and `SHA256SUMS.txt`), silently installs it, checks the installed files and CLI, silently uninstalls it, and uploads the result as an Actions artifact. It does not publish a release and the binaries are unsigned (Windows may warn). Run 46271769965 passed on `bdd83f3`; artifacts expire after 90 days. The separate manual workflow `windows-experimental.yml` produces an Inno Setup `setup.exe` and has not been changed here. Installation on a clean machine, upgrades and dependency/codec licensing still need testing and an audit before redistribution. No signing or release has been performed.

## Comparison and implementation plan

See [the source audit, reference comparison and ordered plan](docs/COMPARISON-AND-PLAN.md), the [screen/tool test plan](docs/SCREEN-AND-TOOL-TEST-PLAN.md), the [literal UI command inventory](docs/ui-command-inventory.csv) and the [UI integration-test declaration inventory](docs/ui-test-inventory.csv). The inventory is not a functional test or an exhaustive list of controls.

## Current status

- **Built and verified on GitHub CI (commit `bdd83f3`):** Windows x64 native build (`scenepath`/`scenepath-cli`, whisper/neural-voice features enabled), layering and asset-attribution gates, release unit tests for app/UI/format/captions crates, end-to-end headless `.spproj` save + H.264 MP4/WAV export with CLI probe, silent install/uninstall smoke test, unsigned NSIS `Tervixa-ScenePath-Setup.exe` artifact upload, and a green headless UI integration audit on Linux (run 46271815752).
- **Implemented in imported upstream code:** native egui/eframe desktop, media import and native codecs, timeline operations, undo/redo, project save and recovery, playback and export, numerous effects, color and audio panels. Upstream calls its own editor alpha; upstream feature descriptions are not proof of correctness in this fork.
- **Modified but not runtime-verified:** original geometric app icon and text wordmark, window name, separate default data folder, upstream auto-updater disabled, default demo disabled, Windows packaging. Internal IDs, translation strings, file formats, some UI text and legacy helpers still say FilmCraft; rebranding and privacy review are incomplete.
- **Not verified:** interactive GUI launch, interactive import/edit/save/reopen/playback/export, macOS, installation on a clean machine, accessibility, performance, WCAG/contrast tooling, and a complete network audit. Synthetic media workflows pass (camera/ProRes; phone VFR/H.264 with a common-luma oracle); real-world media corpora remain untested. Some upstream menus may expose partial functionality; do not assume every button works. No claim of frame-exact export or synchronized playback is made here.
- **Not implemented:** ScenePath-specific complete visual identity, validated production-grade workflows, a complete third-party dependency/codec redistribution audit, and full Premiere Pro parity. No public distribution is authorized by this work.

## Architecture and privacy

The imported layered Rust workspace separates exact-time and project data (`crates/time`, `project`, `format`), commands and undo (`edit`, `engine`), media/codecs, rendering/GPU/export, and the native egui UI. The selected upstream backend implements media codecs in Rust with platform APIs for some hardware paths, not FFmpeg; FFmpeg is an external test oracle in upstream tests. The desktop updater is disabled rather than pointed at FilmCraft releases. Optional speech/voice model features are not enabled by the default desktop build; upstream code includes optional downloads. Other inherited networking and links still require a thorough audit before promising no network access. Editing and saving are intended to be local, but have not been independently verified here.

## Provenance and terms

This is a modified source copy of [FilmCraft](https://github.com/storytold/filmcraft), revision `99073f6e407140f9da3850a7d376de7d44d14a18` (2026-11-29). Its code is MIT OR Apache-2.0, at the recipient's choice; see `LICENSE-MIT`, `LICENSE-APACHE`, `NOTICE` and `ATTRIBUTION.md`. The ScenePath product's own license has not been selected. ArtCraft's restricted brand artwork and upstream app icon are not included; ScenePath's icon is newly drawn. The unchanged upstream notice mentions files that were intentionally not copied. Attribution lists upstream assets, including some not present in this fork. Bundled Inter, Noto Serif, Noto Sans CJK JP and JetBrains Mono fonts retain their OFL notices. Pinned Git and Cargo dependencies have their own terms: inspect `Cargo.lock`, upstream notices and dependency source, including fonts and codec/patent obligations, before redistribution. This is not legal clearance. See `docs/DECISIONS.md`.

## Reproducible acceptance test (partially executed)

On Windows CI (run 46271769965) a headless equivalent was executed: `scenepath-cli` created and saved a `.spproj` project with a new bin, exported a real H.264 MP4 and WAV from it, and probed the MP4 stream info; sizes were sanity-checked. The interactive scenario — open ScenePath, create a project, import an original FFmpeg-generated test clip with visibly distinct frames and an audible tone, place it on the timeline, split/trim/move, undo/redo, save, close and reopen, export, and independently verify streams/duration/frame order/audio with `ffprobe` while checksumming the source — has **not** been run; no display is available in this environment. Test missing media, malformed input and output conflicts the same way. Record actual results and tolerances; none of the interactive steps have yet been run here.

Follow-up edits and verification results: [verification notes](docs/VERIFICATION-2026-11-29.md).

## Integration in progress

The merged source also contains the independently developed `scenepath` and `scenepath-cli` packages, vendored craft-libs and a separate Windows packaging workflow from main. The two sets of application entry points and installer recipes have not yet been unified. Their combined builds, output files, licenses and runtime behavior require verification before redistribution. See [the reconciliation checklist](docs/MERGE-RECONCILIATION.md).
