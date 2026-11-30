# Tervixa ScenePath — experimental native editor

ScenePath is a work-in-progress Rust desktop editor by Tervixa Forge, based on FilmCraft. This is **not a release**, not a verified editing workflow, and not feature- or reliability-equivalent to Premiere Pro or FilmCraft. Do not use this build for irreplaceable work; back up projects and source media first. “ScenePath” is a working name, not a claim of trademark clearance.

## Current branch update — 2026-11-30

The canonical desktop/CLI build and both installer recipes now target **`scenepath`** /
**`scenepath-cli`**. Legacy `filmcraft` entry points remain for compatibility during
reconciliation; they are not the recommended build. The Windows NSIS workflow is now
**manual-only**, builds without optional online-model features by default, and includes
independent FFmpeg decode tests before artifact upload. It has **not been run for these changes**.
No new `setup.exe` was generated in this session.

The Rust streamed-export finalizer now rejects displaced destinations on Unix, reports
file metadata/writeback failures instead of a fabricated zero-byte success, and syncs
completed streamed output. A regression test is added but cannot be executed here.
Windows file-identity checking is still an inherited limitation. Real-media tests now
also check undo/redo, `.spproj` reopening and unchanged source bytes.

**Local evidence:** 11 Python static tests passed; modified Rust parsed with an external
syntax/format helper; workflow YAML parsed; `git diff --check` passed. This sandbox has
no Cargo/Rust, FFmpeg, PowerShell/NSIS or graphical display, so no native build, media test,
installer lifecycle test or GUI acceptance passed here. See
[the current engineering report](docs/SESSION-2026-11-30.md) for exact scope and commands.

## Build and run

- Rust **1.95 or newer**, Cargo, a working native C toolchain, network access to GitHub and crates.io for dependencies, a desktop session and an appropriate graphics driver are required.
- Linux (development target): install ALSA, X11 and Wayland development packages and `pkg-config`, then run `cargo run --locked -p scenepath -- --empty`. Depending on the distribution the packages include `libasound2-dev libx11-dev libxrandr-dev libxi-dev libxcursor-dev libwayland-dev libxkbcommon-dev`. Linux desktop compilation passed in GitHub CI; a graphical run has not been verified here.
- Windows: install Rust and the Visual Studio C++ build tools; `cargo run --locked -p scenepath -- --empty`. macOS: install Rust and Xcode command-line tools. Windows release compilation and a `--version` smoke test passed in GitHub CI; GUI use and macOS remain untested.
- The legacy `filmcraft` and `filmcraft-cli` binary names are compatibility targets compiling the canonical ScenePath sources; duplicate implementation trees have been removed. Their CLI identity is ScenePath. Builds and installers select `scenepath` explicitly. Project dialogs default to `.spproj` and also accept `.fcproj`; the schema derives from FilmCraft. Comprehensive compatibility and migration have not been verified. ScenePath uses separate default settings/recovery folders.
- A nonfunctional web-package stub retains the upstream manifest for the pinned lockfile; **ScenePath has no browser UI or embedded webview**.

### Experimental Windows setup

Primary workflow: `.github/workflows/windows-installer.yml` (manual dispatch). It builds
`scenepath.exe` and `scenepath-cli.exe`, tests the engine/UI and real generated media,
packages with NSIS, and uploads unsigned `setup.exe`, a portable ZIP and SHA-256 sums
as Actions artifacts. It does not publish a release. Default builds exclude optional
speech/voice model downloads; developers can explicitly request those with
`packaging/windows/package.ps1 -WithOnlineModels` after auditing their terms.
The Windows script now checks that uninstall preserves a user-created project sentinel
and does not hide leftover application files. These changes are **not runtime-verified**.

All Windows workflows now call the same NSIS packaging script and use the same per-user
install location and registry identity. The competing Inno recipe has been retired. If you
installed a historical Inno experimental build, back up projects/settings and uninstall it
before installing the canonical NSIS package; cross-installer migration is not implemented.
The script checks silent install, same-version reinstall and uninstall preservation. These
checks are not interactive GUI or cross-version upgrade acceptance. Artifacts remain unsigned;
Windows may warn. No public release is authorized by these workflows.

## Comparison and implementation plan

See [the source audit, reference comparison and ordered plan](docs/COMPARISON-AND-PLAN.md), the [screen/tool test plan](docs/SCREEN-AND-TOOL-TEST-PLAN.md), the [literal UI command inventory](docs/ui-command-inventory.csv) and the [UI integration-test declaration inventory](docs/ui-test-inventory.csv). The inventory is not a functional test or an exhaustive list of controls.

## Current status

- **Implemented in imported upstream code, not verified in this fork:** native egui/eframe desktop, media import and native codecs, timeline operations, undo/redo, project save and recovery, playback and export, numerous effects, color and audio panels. Upstream calls its own editor alpha; upstream feature descriptions are not proof that these paths work in this fork.
- **Modified but not runtime-verified:** original geometric app icon and text wordmark, window name, separate default data folder, upstream auto-updater disabled, default demo disabled, experimental Windows packaging. Internal IDs, translation strings, file formats, some UI text and legacy helpers still say FilmCraft; rebranding and privacy review are incomplete.
- **Not verified:** format/lint, native GUI launch, interactive import/edit/save/reopen/playback/export, installation/uninstall, accessibility, performance, network behavior, and macOS. A synthetic camera/ProRes workflow passed, while a phone VFR/H.264 export comparison failed (see verification notes). Some upstream menus may expose partial functionality or refer to upstream help; do not assume every button works. No claim of frame-exact export or synchronized playback is made here.
- **Not implemented:** ScenePath-specific complete visual identity, validated production-grade workflows, a complete third-party dependency/codec redistribution audit, and full professional parity. No public distribution is authorized by this work.

## Architecture and privacy

The imported layered Rust workspace separates exact-time and project data (`crates/time`, `project`, `format`), commands and undo (`edit`, `engine`), media/codecs, rendering/GPU/export, and the native egui UI. The selected upstream backend implements media codecs in Rust with platform APIs for some hardware paths, not FFmpeg; FFmpeg is an external test oracle in upstream tests. The desktop updater is disabled rather than pointed at FilmCraft releases. Optional speech/voice model features are not enabled by the default desktop build; upstream code includes optional downloads. Other inherited networking and links still require a thorough audit before promising no network access. Editing and saving are intended to be local, but have not been independently verified here.

## Provenance and terms

This is a modified source copy of [FilmCraft](https://github.com/storytold/filmcraft), revision `99073f6e407140f9da3850a7d376de7d44d14a18` (2026-11-29). Its code is MIT OR Apache-2.0, at the recipient's choice; see `LICENSE-MIT`, `LICENSE-APACHE`, `NOTICE` and `ATTRIBUTION.md`. The ScenePath product's own license has not been selected. ArtCraft's restricted brand artwork and upstream app icon are not included; ScenePath's icon is newly drawn. The unchanged upstream notice mentions files that were intentionally not copied. Attribution lists upstream assets, including some not present in this fork. Bundled Inter, Noto Serif, Noto Sans CJK JP and JetBrains Mono fonts retain their OFL notices. Pinned Git and Cargo dependencies have their own terms: inspect `Cargo.lock`, upstream notices and dependency source, including fonts and codec/patent obligations, before redistribution. This is not legal clearance. See `docs/DECISIONS.md`.

## Reproducible acceptance test to run next

Generate an original short test video with changing frames and audible tone using a locally installed FFmpeg; checksum the source. Open ScenePath, create a project, import the clip, add it to the timeline, split/trim/move, undo/redo, save, close and reopen, then export. Independently use `ffprobe` and FFmpeg to inspect streams, duration, frame order and audio, and compare the source checksum. Test missing media, malformed input and output conflicts. Record actual results and tolerances; none of this has yet been run here.

Follow-up edits and verification results: [verification notes](docs/VERIFICATION-2026-11-29.md).

## Integration in progress

The merged source also contains the independently developed `scenepath` and `scenepath-cli` packages, vendored craft-libs and a separate Windows packaging workflow from main. The two sets of application entry points and installer recipes have not yet been unified. Their combined builds, output files, licenses and runtime behavior require verification before redistribution. See [the reconciliation checklist](docs/MERGE-RECONCILIATION.md).
