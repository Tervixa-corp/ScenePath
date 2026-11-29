# ScenePath comparison, audit and implementation plan

**Audit date:** 2026-11-29  
**ScenePath baseline:** working tree on `arena/5fa1611f-scenepath`, based on FilmCraft revision `99073f6e407140f9da3850a7d376de7d44d14a18` (upstream `main` was still at this revision when checked).  
**Reference:** FilmCraft's README and gap list at that revision; Adobe's current desktop documentation, including Premiere 27.0 (November 2026). This is not a claim of endorsement, compatibility, or legal clearance.

**Follow-up:** See [verification notes](VERIFICATION-2026-11-29.md) for subsequent edits and the isolated Rust toolchain check. This document preserves the original source-audit baseline and its findings.

## Read this first: what was and was not checked

- This is a **source-level inventory and comparison**, not a functional certification. The environment has no Rust compiler/Cargo, FFmpeg, ffprobe, graphical display, or Windows installer. No ScenePath binary was built, no window was opened, and no screen, button, workflow, output video, audio, or installer was interactively tested. **Zero UI controls are marked verified working.**
- `C` = code/UI is present but unverified; `P` = explicitly partial or restricted in source; `M` = confirmed absent or deliberately removed for this build; `U` = unknown, insufficient evidence; `N/A` = not a product goal. These grades describe the inspected baseline, not FilmCraft's or Premiere's overall quality.
- A panel dispatch, command, test file or label is evidence of a code path only. It does not prove the feature works, is complete, is visible in every workspace, or produces correct output. Conversely, a search that finds no name does not prove an equivalent feature is absent.
- The inventory covers all 29 declared `PanelKind` values and all 17 declared tools below. The accompanying [UI command inventory](ui-command-inventory.csv) lists 230 literal declarations from two UI registries, each marked `not run`. It is **not** an exhaustive list of controls: engine-registered commands, generated panel/menu entries, conditional widgets, toolbar buttons, dynamic flyouts and context menus are not all captured. Generate a runtime UI/accessibility tree and engine command inventory before claiming complete coverage. The CSV is regenerated as an untested source snapshot; keep future execution results in a separate versioned test ledger so regeneration cannot erase evidence.
- FilmCraft's own [gap list at the pinned revision](https://github.com/storytold/filmcraft/blob/99073f6e407140f9da3850a7d376de7d44d14a18/docs/gaps.md) targets an earlier Premiere 26.5.2 baseline and may lag its source. Its reports and readiness estimates are **upstream claims**, not measured ScenePath results. For example its older UI notes say transform handles are missing, while this checkout has `panels/transform_handles.rs`; their actual availability and correctness remain **U**, not automatically missing or complete.
- Adobe documentation describes its product and may change; this audit did not operate Premiere or use proprietary artwork, fonts, code, or assets. Similar professional workflows should be recreated with original ScenePath design, not copied branding or pixel-perfect protected artwork.

## Executive comparison

| Area | Premiere reference | Pinned FilmCraft reference | ScenePath finding / required action |
|---|---|---|---|
| Native desktop | Professional native editor with customizable workspaces and panels [1](https://helpx.adobe.com/premiere-pro/using/workspaces.html) | Native Rust/egui editor; upstream calls it alpha [1](https://github.com/storytold/filmcraft) | **C/U** Imported source and native app entry point, but no verified build, launch, UI or platform runtime. First establish a build and media journey. |
| Layout and sidebars | Source/Program, Project, Timeline, context-sensitive Properties, reusable and dockable workspaces [1](https://helpx.adobe.com/premiere-pro/using/workspaces.html) [8](https://helpx.adobe.com/uk/premiere-pro/using/about-properties-panel.html) | Similar panels, workspace layouts, dock/floating code; upstream notes UI and platform problems | **C/P** 29 panel kinds and 11 named workspace presets; Libraries is a placeholder; desktop resizing, layout saving, multi-monitor and accessibility are untested. |
| Editing | Selection, track selection, ripple/roll, stretch, razor, slip/slide, drawing and text tools [1](https://helpx.adobe.com/premiere/desktop/get-started/tour-the-workspace/tools-panel-and-options-panel.html) | Broad NLE editing described in README | **C/U** 17 tool variants exist in source; behavior, linking, limits, undo and audio sync unverified for every tool. Small tool panel can omit trailing tools. |
| Color, audio, graphics | Color workspace, contextual properties, audio workflows, effects and text/captions [3](https://helpx.adobe.com/premiere/desktop/whats-new/whats-new.html) [2](https://helpx.adobe.com/premiere-pro/using/working-with-captions.html) | Upstream describes color, scopes, graphics, effects and mixing; reports depth/performance gaps | **C/P/U** Code paths and panels exist; disabled sequence settings, supported effect fidelity and render parity need separate tests. Do not assume output matches either reference. |
| Media and delivery | Camera-format support, RAW and color management; plugins and interchange [1](https://helpx.adobe.com/premiere/desktop/whats-new/release-notes.html) [5](https://helpx.adobe.com/premiere-pro/plug-ins.html) | Native codecs; upstream reports camera, plugin, performance and interoperability gaps | **P/U** Listed formats are not verified. No built-in HEVC/AV1 encoder is declared; hardware availability must be probed. `.prproj` and plugin hosting are reported absent upstream. |
| AI, cloud and collaboration | Current Premiere documents assistant, generation, transcript workflows and collaboration [3](https://helpx.adobe.com/premiere/desktop/whats-new/whats-new.html) [2](https://helpx.adobe.com/premiere/desktop/collaborate-with-others/collaboration-in-premiere.html) | Optional speech/voice features and a non-desktop web frontend exist upstream | **P/M** Speech/voice features default off in this build; upstream web frontend intentionally removed. Cloud/AI parity not established and must not be mandatory for local editing. |
| Windows installer | Reference apps offer desktop installers | Upstream maintains platform packaging | **C/U** A manual Action and unsigned Inno Setup script exist; no workflow run, `setup.exe`, install/uninstall or upgrade verification. |

## Concrete findings from this checkout

| ID | Status | Finding and evidence | Edit required / acceptance criterion |
|---|---|---|---|
| F01 | **M** | `PanelKind::Libraries` is declared in `crates/ui-egui/src/dock.rs`, but `crates/ui-egui/src/panels.rs:140-174` has no Libraries arm: it hits the “coming in a later milestone” placeholder. | Hide/disable with a clear explanation until a real, local asset library exists; add create/import/search/delete and persistence tests if prioritized. Do not connect to an Adobe account. |
| F02 | **P** | `crates/ui-egui/src/panels/sequence_settings.rs:13-17` explicitly marks Editing Mode, editable pixel aspect, fields, number of channels, audio display, preview format/codec/size, maximum bit depth and VR properties unsupported/read-only. Linear compositing is fixed, not an editable setting. | Implement each supported item end-to-end or retain disabled labels; test persistence and rendered effects. Do not promise HDR/VR accuracy without fixtures. |
| F03 | **P** | `apps/filmcraft/Cargo.toml:13-18` has no default features; speech-to-text and natural voices require optional features. `crates/engine/src/transcript.rs` rejects downloads without its feature. | Explain disabled state in UI; if added, opt-in local model, consent and license/size disclosure; validate transcription timing and offline behavior. |
| F04 | **P** | `crates/engine/src/project_tools.rs:339-342` explicitly rejects reading embedded CEA-608/708 caption streams. Other caption tracks and sidecars have source paths but are untested. | Add supported extraction with real fixtures or keep the explicit error; verify caption round trips and burned-in frames separately. |
| F05 | **P** | `crates/export/src/format.rs:14-24` documents HEVC and AV1 as requiring a registered hardware encoder, not built-in encoders. Other formats' enum entries are not proof of successful encoding. | Probe actual encoders per platform, gray out unavailable paths, preserve output on failure and verify decoded streams. Add software paths only after backend, licensing and quality review. |
| F06 | **M/P** | The native upstream updater and its menu were disabled in this fork; no ScenePath feed exists (`apps/filmcraft/src/main.rs`, `crates/ui-egui/src/menus.rs`). The upstream `craft_update::self_update::finish` entry point still exists near startup. | Keep updates disabled, audit/remove inherited finish/helper paths and test offline/no-silent-network behavior. Do not point it at upstream binaries. |
| F07 | **P** | F1 and Quit still say FilmCraft in `crates/ui-egui/src/panels/keyboard.rs:136-141`; F1 opens the upstream docs. Sequence Settings still displays FilmCraft strings. Other internal IDs, format names and translation catalogs also retain upstream identity. | Inventory **user-visible** labels and links, replace with ScenePath-owned offline help or clearly labeled upstream attribution. Preserve upstream copyright/NOTICE; do not blindly rewrite compatibility IDs or license notices. |
| F08 | **P** | `apps/filmcraft/src/dev_icon.rs:80-105` looks for `in.tervixa.scenepath` 256/512 icons while the checkout contains `ai.storyteller.filmcraft` names at 128/256 only; its opt-in desktop entry also uses `FilmCraft` as the display name. | Add correctly named and sized original icons and a ScenePath desktop entry; verify X11/Wayland taskbar identity with the opt-in dev entry, without touching an existing FilmCraft installation. |
| F09 | **P** | `crates/ui-egui/src/panels/tools.rs:17-29,63-66` returns no position when the panel has insufficient room and stops drawing remaining groups; there is no overflow in this path. | Add scroll or an accessible overflow menu; verify all eight groups and flyouts at narrow/short sizes, with keyboard focus. |
| F10 | **P** | `crates/ui-egui/src/state.rs:86` assigns no shortcut command to Rectangle/Ellipse. They can still be selected from a tool flyout; do not infer they are absent. | Decide and expose discoverable shortcut bindings where appropriate; test shape creation and focus/undo. |
| F11 | **P** | Eight generated icon PNG/ICO files have no `.attribution` sidecar. `scenepath.png` is absent from `ATTRIBUTION.md`; seven reused filenames appear there with upstream attribution that must be reviewed for the replacement artwork. `xtask/src/main.rs:193-222` requires sidecars and inventory entries. | Record true provenance and terms for each derivative, correct the inventory and run the asset checker. Do not invent a license for ScenePath's own code/assets. |
| F12 | **P** | Workspace version is `0.21.0` (`Cargo.toml`); installer declares `0.1.0` (`packaging/windows/scenepath.iss`). Neither has been run. | Define a single ScenePath version source and verify installed version, upgrade/downgrade and uninstall behavior. |
| F13 | **M/N/A** | The upstream browser frontend is replaced by a stub; the Windows Action tests only three foundation crates and does not test the desktop, UI, media oracle or installer. | Browser support is intentionally out of scope. Expand native CI; require real media oracles and platform UI/installer jobs before a release. |
| F14 | **U** | The app contains `craft_update`, optional model-download, browser-link, control-server and native integration code. Disabling the startup check is not a complete network/privacy audit. | Trace all network/process entry points and external links; verify default startup/edit/export offline and no outbound connections. Opt-in services require clear consent. |
| F15 | **U** | FilmCraft's pinned gap list reports `.prproj` import, plugin hosting, real camera corpus, decoding breadth, external I/O, hardware acceleration, playback and interoperability gaps. Its older report can be stale. | Reproduce each with versioned fixtures and linked issues before labeling absent or fixed; implement only lawful, licensed, product-relevant paths. |

## Screen, panel and sidebar inventory

All entries below are **C = source present, runtime not tested**, except the Libraries placeholder and default-off voice features as marked. `crates/ui-egui/src/panels.rs` is the central panel dispatcher; `dock.rs` declares all panel types and 11 presets: Editing, Assembly, Color, Effects, Audio, Captions and Graphics, Vertical, Script, Learning, Review and All Panels. Premiere documents 16 default workspaces in the referenced workspace guide, but names/counts are not equivalence: design ScenePath presets around user tasks, not cloned layouts [1](https://helpx.adobe.com/premiere-pro/using/workspaces.html).

| Surface | ScenePath source | Required runtime checks and edits |
|---|---|---|
| Welcome / Import mode | **C** `panels/import_mode.rs`; new/open paths in desktop `main.rs` | Launch cleanly; new/open/recent, empty state, cancel and missing project; verify no accidental demo project; responsive small screens. |
| Header / menu / status | **C** `header.rs`, `menus.rs`, `panels.rs` | Home, Import/Edit/Export, workspace chooser, Quick Export, menus, shortcuts, error/status text, job progress, resize, focus and remaining FilmCraft strings. |
| Project | **C** `panels/project.rs`, `project_views.rs` | Bin create/rename/move/delete, import, search, sort, metadata, thumbnails, drag/drop, relink and undo; offline/corrupt/Unicode assets. |
| Media Browser | **C** `panels/media_browser.rs` | Local tree, drives, favorites, search/filter, thumbnail/list view, image-sequence flag and import; permission and device-removal errors. |
| Libraries | **M** `panels.rs` fallback | Implement local asset library or keep explicitly unavailable (F01). |
| Info | **C** `panels/misc.rs` | Selection changes and accurate media/time metadata; empty and missing selections. |
| Effects browser | **C** `panels/effects.rs` | Search/folders, supported effect application and disabled/unsupported items; verify render, not names only. |
| Markers | **C** `panels/misc.rs`, `markers_panel.rs` | Create/edit/delete, color, time, navigation and export; undo/reopen. |
| History | **C** `panels/misc.rs` | Action labels, undo/redo boundaries, compound edit as one step and recovery after branching history. |
| Source monitor | **C** `panels/monitor.rs`, `source_playback.rs` | Actual source pixels/audio, seek/step, in/out, playback and source patch/insert/overwrite; offline and boundary cases. |
| Effect Controls | **C** `panels/effect_controls.rs` | Parameters, keyframe interpolation, graph/zoom/selection, eyedropper, undo and preview/export equivalence. |
| Audio Clip Mixer | **C** `panels/mixer.rs` | Clip gain/pan, meter, automation and reset; compare output samples and UI state. |
| Metadata | **C** `panels/metadata.rs` | Correct file and project metadata, writable vs read-only behavior, round-trip. |
| Program monitor | **C** `panels/monitor.rs`, `transform_handles.rs` | Actual composed frame/audio, scrub, safe areas, overlays, transforms/handles, color and playback clock; prove parity on export. |
| Timeline | **C** `panels/timeline/` | Multi-track display, clip boundaries, playhead, linked A/V, tracks, snapping, scrolling/zoom and all tools below; verify render and undo. |
| Tools sidebar | **C/P** `panels/tools.rs`, `state.rs` | Eight groups, 17 tools, flyouts, shortcuts, tooltip, selected/focus state, keyboard access and overflow (F09/F10). |
| Audio Meters | **C** `panels/meters.rs` | Playback vs silence, peak/clipping indication, channel layout and calibration with known signal. |
| Audio Track Mixer | **C** `panels/mixer.rs` | Track mute/solo/pan/fader, sends/inserts and automation; clipping, channels and cross-platform devices. |
| Color Grading | **C** `panels/lumetri.rs` | Basic controls, curves/wheels/secondary, LUTs, reset and keyframes; reference gradients, color management and output comparison. |
| Video Scopes | **C** `panels/scopes.rs` | Waveform/vectorscope correctness on known ramps, resize, frame source and update timing. |
| Essential Graphics / template browser | **C** `panels/graphics_templates.rs` | Import/create/edit/preview local templates, source and font licensing; missing assets and text round-trip. |
| Essential Sound | **C** `panels/essential_sound.rs` | Category, gain, dynamics/ducking and reset on real audio; detect unsupported options. |
| Text to Speech | **C/P** `panels/tts.rs` | Default-off natural model, consent/download state and cancellation if opted in; test available voice modes independently. |
| Properties | **C** `effect_controls.rs`, `graphics/`, `text.rs` | Context-switch between media, graphic, caption and multi-selection; no stale values; keyframe/export parity. |
| Text | **C/P** `panels/text.rs` | Caption creation, selection, edit/timing/style, SRT/WebVTT import/export and default-off transcription; embedded caption limitation F04. |
| Script | **C** `panels/script/` | Script import, linking clips/takes, navigation, changes and save/reopen; test at screen-reader and small size. |
| Events | **C** `panels/events.rs` | Job/error messages with accurate state; clear/copy and failure handling. |
| Progress | **C** `panels/events.rs` | Actual background jobs, progress, cancellation and cleanup; no fabricated completion. |
| Reference Monitor | **C** `panels/reference.rs` | Different sequence/position, sync/independent mode, empty/offline state. |
| Timecode | **C** `panels/timecode.rs` | Fractional and drop-frame boundaries, edit/seek and invalid entry; cross-check rational-time tests. |
| Project Notes | **C** `panels/notes.rs` | Edit, save, reopen, focus/keyboard and text bounds. |

**Additional screens/dialogs to audit:** Preferences and all categories, keyboard-shortcut editor, workspace manager, new/open/save/recovery/relink, sequence settings, clip/speed/audio dialogs, import/proxy/cache, markers, color picker, graphic templates, captions, error notices, About/credits, export mode/queue/settings, interchange and installer. Relevant modules live under `crates/ui-egui/src/panels/`, `native_dialogs.rs`, and `apps/filmcraft/src/`. Record actual button coverage, conditional disabled states and platform dialogs in a runtime ledger; none were visually inspected here.

## Tool-by-tool check list

All are **C/U**: declared in `crates/ui-egui/src/state.rs:10-29`, grouped by `groups()`; each requires interaction, undo and export checks. The current Premiere tools guide is a conceptual reference [1](https://helpx.adobe.com/premiere/desktop/get-started/tour-the-workspace/tools-panel-and-options-panel.html).

| Tool | Required acceptance check |
|---|---|
| Selection | Select single/multiple clips, drag/move, edge trim, overlap, locked track and undo. |
| Track Select Forward | Select later clips on one/all eligible tracks; modifiers, locks and undo movement. |
| Track Select Backward | Select earlier clips on one/all eligible tracks; modifiers and locks. |
| Ripple | Trim both edges, close/open gap, linked A/V and sync-locked tracks. |
| Rolling | Move shared edit point without changing total duration; boundaries and linked tracks. |
| Rate Stretch | Change duration and playback rate; audio sync, export and limits. |
| Remix | Exercise audio-only operation, duration, undo and explicit unavailable/error states. |
| Razor | Cut at playhead/pointer, all-track modifier, clip boundaries and linked A/V. |
| Slip | Change source in/out while preserving timeline duration and neighbors. |
| Slide | Move clip while changing neighboring trims; enforce source bounds. |
| Pen | Add/move/delete supported keyframes or shapes in the correct context; interpolation and undo. |
| Rectangle | Draw, select, edit and render a shape; keyboard/shortcut discoverability. |
| Ellipse | Draw, select, edit and render a shape; keyboard/shortcut discoverability. |
| Hand | Pan only, no unintended edit; mouse, trackpad and focus. |
| Zoom | Zoom around intended anchor, preserve playhead and allow fit/reset. |
| Type | Create and edit horizontal title; Unicode, fonts, caret, export and undo. |
| Vertical Type | Create/edit vertical text or explicitly indicate unsupported scripts/layout; verify exported pixels. |

Premiere's guide also lists a generative extend tool [1](https://helpx.adobe.com/premiere/desktop/get-started/tour-the-workspace/tools-panel-and-options-panel.html). No corresponding ScenePath `Tool` variant is declared; this is **M as a toolbar tool**, not proof that all generative workflows are absent. Treat any generative equivalent as a later, optional, consent-based capability, not a dependency of editing.

## Capability gaps and decisions

1. **Project safety and core edit:** validate new/open/save/Save As, atomic replacement, backups, crash recovery, dirty prompts, linked media, relinking, undo/redo and cancellation first. Do not claim the inherited code is safe until failure injection and reopen tests pass. Use original footage and independent output decoding.
2. **Timeline/monitor depth:** test insert/overwrite, ripple/roll/slip/slide, sync locks, nesting, multicam, speed, snapping, markers, source/program and trim monitors; verify code paths even where upstream says they exist. Build an actual per-tool/gesture ledger, including modifiers and boundary behavior.
3. **Effects and color:** audit each effect and transition by ID/parameter, not only catalog size; compare CPU/GPU preview and export using gradients, alpha, keyframes, transforms, titles and known frame references. Document approximation and unsupported parameters. Premiere's newer Properties effect cards and Color mode are reference workflows, not existing ScenePath requirements to copy [3](https://helpx.adobe.com/premiere/desktop/whats-new/whats-new.html).
4. **Audio:** test synchronized playback, seeking, scrubbing, device loss, gain, fades, mixer, meters, channels, resampling, clipping and export against sample-level or loudness tolerances. Evaluate plugins/control surfaces after basics; upstream reports no VST3/Audio Units/OpenFX host [1](https://github.com/storytold/filmcraft).
5. **Captions/text:** test subtitle sidecar import/export and rendered titles, Unicode/RTL/font fallback, styled captions, embedded streams (F04) and optional local transcription (F03). Current Premiere also offers caption workflows from transcript [2](https://helpx.adobe.com/premiere-pro/using/working-with-captions.html); ScenePath should not require an account for local editing.
6. **Media/proxies:** build a versioned, legally usable test corpus: VFR/CFR, fractional rates, mixed sample rates/channels, missing/corrupt files, still orientation, long paths, 10-bit/4:2:2 and representative phone/camera originals. Report codec/profile-specific outcomes; upstream notes camera and container limitations [1](https://github.com/storytold/filmcraft). Test proxy relinking and full-resolution export.
7. **Export/interchange:** verify safe temporary output/finalization, target conflict/source protection, progress, cancellation, partial-file cleanup, H.264/AAC, other supported paths and accurate errors. Audit FCP XML/OTIO/AAF imports/exports with round-trip reports. Upstream says native `.prproj` import is unavailable [1](https://github.com/storytold/filmcraft); treat any compatibility work as a separate lawful, tested project, not a promise.
8. **Desktop and accessibility:** test all panels at laptop and high-DPI sizes, zoom/scroll, dock/float, multiple monitors, shortcuts, focus, screen reader tree, contrast and reduced motion. AccessKit integration exists in dependencies, but real assistive-technology support is **U**. Original product visual identity and configurable branding remain incomplete.
9. **Advanced/online:** Premiere documents collaboration and generative/assistant capabilities [2](https://helpx.adobe.com/premiere/desktop/collaborate-with-others/collaboration-in-premiere.html) [3](https://helpx.adobe.com/premiere/desktop/whats-new/whats-new.html). ScenePath equivalents, if desired, are separate later products/features with opt-in consent, clear cost/credential disclosure and no dependency for offline work. No claim that every counterpart has been exhaustively found.

## Ordered implementation plan and release gates

### P0 — Build, isolate and tell the truth
- Establish Rust 1.95+ and native system dependencies, compile on Linux and Windows; run `cargo fmt --check`, `cargo clippy`, focused `cargo test`, and inspect failures rather than suppressing tests. Document exact toolchain and platform.
- Correct F06–F14: separate identity/data paths, remove or clearly label upstream links, repair dev icons, audit updater/network behavior, fix asset attribution and version drift, and label/disable placeholders. Review legal/codec/dependency obligations before redistribution.
- Make CI run on changes in addition to an explicitly authorized installer workflow; pin toolchain/actions, cache safely, retain test reports, require genuine oracle tools rather than silently skipped tests. No push, dispatch, signing, release or public account action without authorization.
- **Gate:** native app launches on the tested target, core error paths are honest, evidence and known failures are recorded. No parity or production-readiness claim.

### P1 — One dependable edit-to-export slice
- Add a reproducible original numbered/color-frame + tone fixture. Import and probe, place linked A/V, select/move/trim/split/delete, undo/redo, save/reopen, play/scrub, export H.264/AAC, and independently decode output. Assert expected ordering, duration/timing tolerance, channels, audio energy and source checksum.
- Reuse and run `apps/filmcraft-cli/tests/it/workflows.rs` with `FILMCRAFT_REQUIRE_ORACLES=1`, FFmpeg/ffprobe installed, and isolate project data. This inherited test source contains frame/audio checks but was **not run**. Supplement it with actual native UI interaction tests and crash/recovery/failed-write/conflict cases.
- **Gate:** passing automated oracle and hands-on Windows/Linux evidence; no source modification, no false completion on export failure, explicit known limits.

### P2 — Every screen, panel and tool
- For each of the 29 panels, all 17 tools, each declared menu/shortcut, dynamic command, context menu, dialog and export state: record input, enabled/disabled state, observed effect, undo, persistence, keyboard/focus, accessible name, error and platform results. Use `docs/ui-command-inventory.csv` as a starting list only; extract the live command registry and accessibility tree to find omissions.
- Fix the Libraries placeholder and tools overflow (or explicitly disable), complete/reasonably restrict sequence settings, original ScenePath styling, small-screen docking and all legacy user-visible names. Add regression tests for each defect, plus screenshot and accessibility-tree checks.
- **Gate:** no unlabeled placeholders or silent no-ops, all visible controls have a tested action or clear disabled reason; test report identifies every excluded item.

### P3 — Media, audio, color and format reliability
- Expand real-world media corpus, format/profile and hardware capability matrix, CPU/GPU output checks, audio device and clip/track mixing, caption/title rendering, proxies, caching and offline relinking. Establish reproducible performance measurements; do not invent smooth-playback claims.
- **Gate:** independent output verification per advertised format/feature/platform, failure and cancellation tests, measured resource limits and explicit unsupported paths.

### P4 — Professional depth and ecosystem
- Prioritize advanced trimming/multicam, effect fidelity/keyframes, color management/scopes, audio mixer/automation, captions, interchange and plugins based on P2/P3 results and owner priorities. Investigate optional native codec SDKs and hardware APIs only with licensing and hardware coverage.
- Evaluate local-first shared-project workflows and optional AI separately. Document differences from Adobe and FilmCraft; implement no proprietary brands, code, presets or unlicensed assets.
- **Gate:** publish only a feature matrix backed by tests; no claims of complete Premiere parity or project compatibility.

### P5 — Installer and release readiness
- Exercise unsigned `setup.exe` on clean Windows test machines/VMs: installation path, shortcuts/icon, launch, local media edit/export, upgrade/downgrade, uninstall, retained user projects, no administrator requirement, offline operation and failure recovery. Review runtime dependencies and license notices; audit macOS/Linux packaging separately.
- Signing, publishing, product license choice and any account/service changes require owner authorization. The existing workflow is a starting point, not evidence an installer has been built.

## Verification log and coverage remaining

| Check | Result |
|---|---|
| Clone and compare upstream directories at pinned revision | Completed; native crate differences concentrated in branding, UI menus, update handling and data directory; web frontend intentionally stubbed. |
| Static panel/tool/command inspection | Completed at source level; 29 panels, 17 tools, 230 literal UI command declarations inventoried. Does not cover every dynamic control or prove behavior. |
| `python3 -m unittest discover -s tests -v` | 5 static scaffold/inventory checks passed; they do not execute Rust/UI/media. |
| `python3 scripts/inventory_ui.py` | Generated `docs/ui-command-inventory.csv`; all rows `not run`. |
| Cargo build, fmt, clippy, Rust unit/integration tests | **Not run:** no Rust/Cargo in environment. |
| Native UI, actual playback/export, FFmpeg oracle, Windows installer | **Not run:** no executable, display, FFmpeg/ffprobe, Windows runner or authorized Actions run. |
| Premiere and FilmCraft interactive comparison | **Not run:** comparison based on documentation and FilmCraft source, not operation of either application. |

**Evidence to capture for each future test:** commit/build and OS, screen/panel, command/widget ID, input fixture hash, steps, expected and actual state, observable output, pass/fail/blocked, logs/screenshots/accessibility tree where relevant, and a regression-test link. Never mark an unrun item passed.
