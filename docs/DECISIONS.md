# Decision record and verification

## FilmCraft evaluation — 2026-11-29

Cloned `https://github.com/storytold/filmcraft` at `99073f6e407140f9da3850a7d376de7d44d14a18`. Reviewed README, Cargo workspace, source entry points, upstream alpha status, open issue titles, MIT and Apache license files, NOTICE, ATTRIBUTION and `docs/brand/LICENSE-brand.txt`. GitHub listed open issues including ripple-delete and Windows compatibility reports; the issue count includes pull requests and is not a quality metric. Upstream advertises extensive features but says it is alpha, with big-footage performance, real-world media and platform coverage, plugins and delivery codecs among its gaps. Those claims were not independently tested.

**Decision:** import a modified native Rust codebase rather than reimplement it or claim the upstream editor is ours. This maximizes genuine engineering foundations and gives the requested familiar editing workflow, but imports a large, fast-moving, insufficiently audited dependency graph and significant unfinished branding. Treat it as an experimental fork, not a release. We kept code license texts and notices; removed restricted ArtCraft wordmark files and the upstream app icon; changed the native window and artwork; retained internal identifiers and compatibility formats. Exact copies of Adobe artwork, icons, proprietary assets and layout were not imported. No ArtCraft endorsement is implied. The UI is inherited and not yet a complete original ScenePath design.

**Backend:** upstream's Rust media stack and native APIs; wgpu/egui/eframe for desktop rendering, no Electron, Tauri or embedded webview. The upstream web frontend was replaced by a nonfunctional stub to preserve workspace resolution; it is not built into the desktop application. Upstream optional online features and third-party license obligations need full review. The inherited stable updater is disabled to prevent fetching or installing upstream releases; no ScenePath update service exists. Data folder defaults were separated to avoid sharing existing FilmCraft preferences and recovery journals. The `FILMCRAFT_DATA_DIR` override and upstream internal filenames remain for now.

## Environment and evidence

Debian 12 x86_64, no graphical display, Rust/Cargo, FFmpeg or ffprobe. `apt-get update` could not reach Debian hosts and `static.rust-lang.org` was unreachable under the network allowlist. Company sites `tervixa.in`, `forge.tervixa.in` and FilmCraft's product page were inaccessible. GitHub clone/API succeeded. Consequently no compilation, tests, interactive checks, media acceptance test or installer build was possible. A workflow is provided, not executed; no code was pushed. See README for prerequisites and acceptance steps.

## Next priorities

1. Build and exercise the full vertical slice with real video/audio on Windows and Linux; add a decoded-output integration fixture and test edge cases.
2. Audit and disable or clearly identify any inherited nonfunctional or online controls; isolate remaining profile/OS identity and rebrand remaining visible strings without claiming upstream features as verified.
3. Run formatting, clippy, tests, license inventory and codec/patent review, validate installer lifecycle and dependencies, and add signing only when authorized.
4. Establish original ScenePath workspace design, accessibility and performance baselines; track supported features with explicit test evidence.

## Commands run in this environment

- `git clone --depth 1 https://github.com/storytold/filmcraft.git /tmp/scenepath-filmcraft`, `git rev-parse HEAD`, and `gh api` repository/issue/commit queries: succeeded; upstream inspected at the revision above.
- `cargo --version` and `rustc --version`: command not found; `command -v ffmpeg` and `command -v ffprobe`: no executable found. `DISPLAY` was unset.
- `sudo -n apt-get update` and `curl -I` to the company, product and Rust distribution sites: network connections failed; no package installation was possible.
- `python3 -m unittest discover -s tests -v`: four **static scaffold checks** passed. They do not exercise Rust, media, UI or the installer.
- Python `tomllib` parsed all workspace Cargo manifests and the lockfile; a scan found no missing literal `include_str!`/`include_bytes!` paths after restoring upstream test-only metadata. This is not a build.
- `@scalar/rust-fmt` from npm, invoked via a temporary Node script with Rust 2024 parsing: parsed the modified Rust files. This is a syntax check, **not** `cargo fmt --check`, a compiler, or a type check.
- ImageMagick `identify` checked the generated PNG/ICO files. `git diff --check` reported no errors in tracked changes (new files are untracked). No native executable or Windows installer exists yet.
