# ScenePath three-app audit register

Merged main: `1de7308f746ec879eb070c1fa0a76de54d0b2101`

Evidence-based review, not exhaustive defect certification. Current audio and UI CI failed.

## SP-001 - Cold-start audio can become silent
**REPRODUCED / HISTORICAL | P0**

An idle virtual PulseAudio output delivered its first callback, then paused long enough to trigger the one-second fallback. Warming the sink was diagnostic, not a fix. The new retry path does not establish reliable cold startup.

Evidence: docs/LOCAL-NATIVE-VALIDATION.md; docs/AUDIO-STALL-RECOVERY-FIX.md

- Start with an idle sink and no warmup stream; record callbacks and audible output.
- Measure A/V alignment through startup and the first retry.
- Repeat on physical devices; retain device, OS and timing evidence.

## SP-002 - Stalled-clock integration regressions after retry change
**CONFIRMED CI FAILURE | P0**

The fresh UI run has two failures: Program and Source stalled-device cases expect wall-clock fallback, but audio_clock is true at their final observation. Retry changes the observable clock lifecycle. Whether this is a transient retry-state contract or a user-visible freeze requires diagnosis; do not weaken the assertions without investigation.

Evidence: UI run 46866181525; playback_clock_ui.rs:66; source_playback_ui.rs:159

- Reproduce both existing failures at the merged audio revision.
- Track playhead and audio_clock before, during and after every retry.
- Distinguish an attempted stream from an advancing device clock; preserve no-freeze coverage.

## SP-003 - Dedicated audio recovery gate is red
**CONFIRMED CI FAILURE / CAUSE UNKNOWN | P0**

Audio regression run 46866092590 failed in its test step with exit code 101. Setup and dependency installation passed. Logs/artifacts redirect to hosts blocked in this workspace, so this audit cannot name the failing library case or call it a compiler error. This is a separate evidence gap from the two known UI failures.

Evidence: .github/workflows/native-ci.yml; Actions run 46866092590

- Read the retained audio-regression-logs artifact in GitHub.
- Identify whether failure is compilation, a library assertion or a monitor integration case.
- Rerun the unchanged cases after a justified correction and record the exact revision.

## SP-004 - Software-rendered playback drops frames
**REPRODUCED / HISTORICAL | P1**

An isolated sandbox sample reported 29 dropped frames and six shown frames despite an active audio clock. This is not realtime acceptance and is not a physical-GPU benchmark against either reference application.

Evidence: docs/LOCAL-NATIVE-VALIDATION.md; docs/validation/local-native-results.json

- Profile decode, queue, composition, readback and presentation separately.
- Benchmark fixed 1080p/4K projects on named hardware without competing builds.
- Record frame deadlines, dropped frames, memory and audio continuity over long playback.

## SP-005 - Libraries panel has no asset-library implementation
**CONFIRMED MISSING FEATURE | P2**

Libraries explicitly directs users to the Project panel. There is no completed reusable local asset-library workflow behind that panel. This is an honest unavailable state, not a broken Project panel.

Evidence: crates/ui-egui/src/panels.rs; docs/READINESS-REVIEW.md

- If prioritized, design local asset collections, search, import and deletion.
- Persist library references without modifying source assets.
- Retain the unavailable explanation until real functionality and tests exist.

## SP-006 - Sequence geometry controls are partly read-only
**CONFIRMED LIMITATION | P1**

Editing Mode, editable Pixel Aspect Ratio and Fields have no equivalent editable implementation in Sequence Settings. Pixel aspect is rendered and can come from New Sequence From Clip; the limitation is this editing control, not all aspect-ratio support.

Evidence: crates/ui-egui/src/panels/sequence_settings.rs:13-17

- Test each disabled explanation with keyboard and assistive technology.
- For future support, verify geometry, export metadata, undo and reopen.
- Keep unsupported values non-editable instead of storing ignored changes.

## SP-007 - Sequence audio controls are incomplete
**CONFIRMED LIMITATION | P1**

Number of Channels and audio Display Format remain unsupported/read-only in Sequence Settings. Other audio channel-format and sample-rate controls do exist.

Evidence: crates/ui-egui/src/panels/sequence_settings.rs:13-17

- Verify supported sample-rate and channel-format changes in actual output.
- Check that disabled channel-count/display controls explain the restriction.
- If implemented, test routing, meters, persistence and export channel layout.

## SP-008 - Sequence preview, depth and VR settings are limited
**CONFIRMED LIMITATION | P1**

Preview format, preview codec and size, Maximum Bit Depth and VR Properties are unsupported in the dialog. Linear-light composition is fixed on rather than a selectable mode; that fixed policy is not itself a defect.

Evidence: crates/ui-egui/src/panels/sequence_settings.rs:13-17

- Distinguish output bit depth from this unsupported preview setting.
- Do not imply stereoscopic/VR metadata or projection is accepted.
- Validate preview invalidation and rendering before exposing editable controls.

## SP-009 - Embedded CEA-608/708 captions cannot be restored
**CONFIRMED MISSING FEATURE | P1**

Restore Captions from Source Clip is disabled because the engine cannot read embedded CEA-608/708 streams. Sidecars, timeline captions and burn-in are different capabilities.

Evidence: crates/engine/src/project_tools.rs:20,180,339

- Use owned embedded-caption files to specify extraction and time offsets.
- Preserve an explicit unsupported response in GUI and automation.
- If added, check language services, frame-rate changes and reopen.

## SP-010 - Speech and voice capabilities depend on build features
**CONFIRMED BUILD LIMITATION | P2**

Speech-to-text and natural-voice backends are optional and default off in the ScenePath build. A visible panel or command does not establish a usable model or an enabled release binary.

Evidence: apps/scenepath/Cargo.toml; crates/engine/src/transcript.rs; docs/COMPARISON-AND-PLAN.md F03

- Show actual build/model availability before offering an operation.
- Test opt-in download consent, cancellation, missing models and offline use.
- Record model licence, size and language/timing accuracy before enabling a shipped backend.

## SP-011 - HEVC and AV1 export depend on registered encoders
**CONFIRMED CONDITIONAL SUPPORT | P1**

The format contract requires registered hardware/platform encoders for HEVC and AV1. Enum entries are not universal export support; availability varies by platform, device and build.

Evidence: crates/export/src/format.rs; crates/platform/src/lib.rs

- Probe the actual encoder and profile on each supported target.
- Fail clearly without replacing an existing output when hardware is unavailable.
- Independently decode supported profiles, dimensions, frame rates and HDR metadata.

## SP-012 - ScenePath lacks the newly registered upstream AMD AMF path
**CONFIRMED SOURCE DIFFERENCE | P1**

Fresh FilmCraft revision 1c2616fa registers amf::export::factory and HEVC probes. ScenePath platform registration has no AMF module or factory. This establishes an upstream integration difference, not a measured speed or quality advantage.

Evidence: crates/platform/src/lib.rs; FilmCraft 1c2616fa crates/platform/src/lib.rs

- Review the complete upstream change, licence and driver fallback contract.
- Test AMD hardware availability and mixed-adapter selection on Windows.
- Do not import unrelated upstream changes or promise hardware results without a device run.

## SP-013 - Interchange fidelity and external-app round trips are unproven
**PARTIAL SUPPORT / VERIFICATION GAP | P1**

EDL/XML/OTIO/AAF/OMF paths exist, but effects, metadata and timeline semantics may be lost. Existing self-round-trip tests are not acceptance in Premiere, Avid or Pro Tools.

Evidence: docs/READINESS-REVIEW.md; docs/gaps.md G15; crates/interchange

- Make a feature-by-format loss matrix and surface warnings.
- Open owned interchange projects in the actual receiving apps.
- Check track layout, timing, gain, transitions, markers and media relinking independently.

## SP-014 - Native Premiere project compatibility is not established
**FEATURE NOT ESTABLISHED | P2**

No verified direct .prproj import/export workflow is established by the inspected ScenePath source and evidence. Do not equate FCP XML or OTIO interchange with native Premiere project compatibility.

Evidence: docs/READINESS-REVIEW.md; docs/gaps.md G2

- Confirm the intended compatibility scope before implementation.
- Use a lawful clean-room behaviour specification and owned fixtures.
- Report unsupported constructs and avoid silently dropping project content.

## SP-015 - Third-party plugin hosting is not established
**FEATURE NOT ESTABLISHED | P2**

No comparable VST3/Audio Units/OpenFX or Premiere-extension hosting workflow is verified. Built-in effects and automation are not third-party binary plugin compatibility. Premiere publicly documents a much broader plugin ecosystem.

Evidence: docs/gaps.md G11; docs/READINESS-REVIEW.md; Adobe plugin reference A3

- Decide which host APIs fit product, safety and licensing constraints.
- Specify discovery, sandboxing, crash isolation, persistence and missing-plugin errors.
- Test real legally available plugins rather than only catalog names.

## SP-016 - Professional camera decode coverage needs current fixtures
**INHERITED CLAIM / NEEDS REPRODUCTION | P1**

Inherited codec notes list H.264 High 10/4:2:2/4:4:4, interlaced/lossless paths and HEVC RExt restrictions, often with hardware-dependent fallback. These upstream statements are not fresh ScenePath failures.

Evidence: docs/gaps.md G3; docs/codec-parity.md

- Test owned 10-bit/4:2:2 originals across all target platforms.
- Separate software capability, hardware capability and unsupported-profile messages.
- Check decoded pixels and metadata rather than extension recognition.

## SP-017 - Camera RAW and specialist import remain uncertain
**INHERITED CLAIM / NEEDS REPRODUCTION | P2**

Inherited import backlog names R3D, ARRIRAW, Sony RAW/X-OCN, Canon RAW, BRAW, ProRes RAW, JPEG2000/JPEG XS MXF and incomplete CinemaDNG handling. Current ScenePath support must be checked per format; do not declare all absent from an old list.

Evidence: docs/gaps.md G10; docs/file-format-parity.md

- Create a lawful, hashed format/profile fixture list.
- Check colour transforms, timecode, dimensions and decoded frame integrity.
- Record SDK/licence constraints separately from decoder defects.

## SP-018 - Layered stills, deep EXR and image metadata need validation
**INHERITED CLAIM / NEEDS REPRODUCTION | P2**

Inherited notes describe flattened PSD rather than a layer workflow, precision reductions, unsupported EXR variants, HEIF/HEIC/AI/EPS gaps and orientation edge cases. A readable still is not proof of full document fidelity.

Evidence: docs/gaps.md G10; docs/file-format-parity.md

- Check PSD/PSB layers and 16/32-bit precision against reference images.
- Exercise tiled/deep/multipart/compressed EXR and unusual DPX layouts.
- Test rotation, alpha, legacy manually rotated projects and exported overlays.

## SP-019 - Specialist delivery formats and smart rendering lack acceptance
**INHERITED CLAIM / NEEDS REPRODUCTION | P2**

Inherited delivery notes name MPEG-2/DVD/Blu-ray, DCP, broadcast MXF profiles, interlaced encoding, smart rendering and MP3 VBR/gapless limitations. Those notes contain stale/duplicated entries; this audit does not repeat them as verified current absences.

Evidence: docs/gaps.md G13; docs/file-format-parity.md

- Probe each requested delivery profile on the current build.
- Validate metadata, legal levels, audio layout and receiver acceptance.
- Separate codec availability from a standards-compliant delivery package.

## SP-020 - Automatic music remix to a target duration is unavailable
**CONFIRMED LIMITATION | P2**

Essential Sound explicitly says remixing music to a target duration is not available and suggests trimming plus a crossfade. A Remix tool selection does not prove an automatic music-restructuring backend exists.

Evidence: crates/ui-egui/src/panels/essential_sound.rs:322

- Keep tool and panel unsupported messages consistent.
- Specify acceptable edit points, beat continuity and target-duration tolerance.
- If implemented, assess output musically as well as with duration assertions.

## SP-021 - Advanced effects have documented approximation risks
**INHERITED CLAIM / NEEDS REPRODUCTION | P2**

Inherited notes describe 2-D stabilization, face-unaware morphing, mask-corner edit limitations and approximate effect behaviour. Catalog presence does not certify equivalence to Premiere.

Evidence: docs/gaps.md G18; docs/target-app-parity.md

- Use original motion, occlusion and geometric reference clips.
- Check edge artifacts, temporal consistency and editable mask round trips.
- Record exact, approximate and unsupported behaviours per effect.

## SP-022 - HDR, colour management and scopes lack hardware acceptance
**VERIFICATION GAP | P1**

Colour controls and software tests exist, but camera input, working-space transforms, HDR output, tone mapping and display behaviour are not independently certified on physical displays. This is not a claim that every transform is wrong.

Evidence: docs/READINESS-REVIEW.md; docs/RELIABILITY-IMPLEMENTATION-2026-11-30.md

- Render measured SDR/HDR/log ramps with known matrix and transfer metadata.
- Compare CPU, GPU, preview and export with explicit tolerances.
- Check scopes, display transforms and clipping on calibrated hardware.

## SP-023 - Localization and right-to-left completeness are uncertain
**INHERITED CLAIM / VERIFICATION GAP | P2**

Inherited localization notes report missing Hindi/Arabic/Vietnamese catalogs, incomplete Ukrainian, limited RTL interface layout and largely unreviewed translations. Current catalogs need recounting; engine/CLI errors may remain English.

Evidence: docs/localization-parity.md; docs/gaps.md G14

- Recount current keys rather than reusing old percentages.
- Have native speakers review menus, dialogs, errors and shortcuts.
- Exercise Arabic/Hebrew mixed-direction fields, titles, caret movement and export.

## SP-024 - Offline privacy and external-service boundaries need audit
**VERIFICATION GAP | P1**

Upstream updater startup checks are disabled, but inherited network, model-download, browser-link and control-server paths remain. Disabled update UI is not proof of no outbound traffic or complete automation isolation.

Evidence: docs/COMPARISON-AND-PLAN.md F06,F14; docs/READINESS-REVIEW.md

- Observe fresh startup/import/edit/export with outbound networking blocked.
- Review control-server binding, read/write roots and file path enforcement.
- Require explicit consent and accurate errors for optional services; inspect without exposing secrets.

## SP-025 - Product licence, naming and redistribution decisions remain open
**OWNER DECISION / RELEASE GATE | P1**

Original ScenePath marks have provenance, but final artwork/product terms and naming clearance remain decisions. Dependency, font, codec and model rights need a release-specific review; checksum verification alone does not grant redistribution rights.

Evidence: ATTRIBUTION.md; docs/LOCAL-NATIVE-VALIDATION.md; docs/RELIABILITY-IMPLEMENTATION-2026-11-30.md

- Confirm product and original-art terms with the owner.
- Audit dependency/model/font/media licences for the exact distribution.
- Retain required upstream notices and compatibility identifiers.

## SP-026 - Platform installation lifecycle is not fully accepted
**VERIFICATION GAP | P1**

Historical Windows silent install/reinstall/uninstall and native builds passed at named revisions. Interactive install, supported-version upgrades, downgrade policy, macOS packaging and a final-tree platform matrix remain unverified.

Evidence: docs/RELIABILITY-IMPLEMENTATION-2026-11-30.md; packaging/windows

- Test clean install and interactive launch on supported Windows/macOS/Linux versions.
- Check paths, file associations, icons, retained projects and permissions.
- Verify upgrades and explicit migration refusal without damaging an existing installation.

## SP-027 - Adverse-condition project preservation needs wider coverage
**VERIFICATION GAP | P0**

Output identity protection and sample source hashes have evidence. They do not cover every save/export failure, full disk, permission change, crash, backup recovery, cancellation or concurrent process. No new data-loss incident was reproduced in this audit.

Evidence: crates/export/src/output.rs; docs/LOCAL-NATIVE-VALIDATION.md; docs/READINESS-REVIEW.md

- Inject disk-full and permission errors during save and export.
- Exercise hard links, symlinks, output replacement, cancellation and interrupted writes.
- Reopen backups and verify source/output hashes after every failure case.

## SP-028 - No controlled three-app fidelity or performance benchmark
**VERIFICATION GAP | P1**

ScenePath source and historical tests, FilmCraft source, and Premiere public documentation are different evidence types. There is no controlled identical-project runtime comparison, so numerical parity/readiness scores would be misleading.

Evidence: docs/READINESS-REVIEW.md; docs/gaps.md G1,G7

- Pin builds, hardware, project files and original media.
- Compare frames, audio samples, export metadata and task timings.
- Publish tolerances, unsupported cases and raw measurements without reusing inherited percentages.

## SP-029 - Selection tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Single/multi-selection; drag; edge trim; locked tracks; overlap
- Move clips with linked audio, undo and reopen; verify no unrelated clip moves.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-030 - Track Select Forward tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- One-track/all-track selection; modifier rules; locked tracks
- Move the selected later set and verify earlier clips and ineligible tracks remain unchanged.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-031 - Track Select Backward tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Earlier-clip range; modifiers; track eligibility
- Exercise selection at the first edit and locked/hidden tracks; verify movement and undo.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-032 - Ripple tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Head/tail trims; gaps; linked A/V; sync locks
- Trim across an adjacent edit and check source bounds, downstream offsets and total duration.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-033 - Rolling tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Shared edit point; source handles; linked media
- Verify total sequence duration is invariant while both neighboring source ranges change legally.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-034 - Rate Stretch tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Shorter/longer duration; zero/negative limits; audio timing
- Independently inspect exported motion and sound; distinguish rate change from simple trimming.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-035 - Remix tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Audio-only eligibility; disabled reasons; selection and undo
- Check honest unavailable behaviour, not automatic music quality; backend limitation is SP-020.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-036 - Razor tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Pointer/playhead cut; all-track modifier; linked items
- Cut at frame boundaries and existing edges; verify identifiers, durations and exact undo.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-037 - Slip tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Source in/out; fixed timeline bounds; handles
- Check the edited source frames, unchanged neighbors and legal bounds after reopen.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-038 - Slide tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Neighbor trims; linked media; timeline limits
- Verify the moved clip length and source range remain fixed while adjacent edits absorb movement.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-039 - Pen tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Context routing; add/move/delete keyframes; interpolation
- Verify visible handles edit the intended parameter/path and persist without unintended timeline edits.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-040 - Rectangle tool: remaining acceptance
**LIMITATION + VERIFICATION GAP | P1**

The tool is declared and selectable. Rectangle and Ellipse return no shortcut command; this is a discoverability/binding limitation, not absence of drawing support. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- No shortcut command; flyout selection; shape geometry
- Confirm shortcut discoverability limitation; test constrained draw, fill/stroke, render and undo.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-041 - Ellipse tool: remaining acceptance
**LIMITATION + VERIFICATION GAP | P1**

The tool is declared and selectable. Rectangle and Ellipse return no shortcut command; this is a discoverability/binding limitation, not absence of drawing support. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- No shortcut command; flyout selection; constrained draw
- Confirm shortcut discoverability limitation; test small/large shapes, transforms and exported edges.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-042 - Hand tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Panning; pointer capture; trackpad; focus
- Pan without mutating edit history or clip timing; test after a modal closes.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-043 - Zoom tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Pointer anchor; fit/reset; min/max scale
- Preserve intended anchor and playhead, avoid jumps at view bounds and verify keyboard access.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-044 - Type tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Caret/selection; Unicode; font fallback; render
- Edit horizontal text across focus changes and verify saved/exported glyphs, not only editor labels.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-045 - Vertical Type tool: remaining acceptance
**VERIFICATION GAP | P1**

The tool is declared in ScenePath. Historical warm-sink scripted runs exercised basic tool scenarios, but they do not certify all gestures, limits, persistence or native-device behaviour. No new runtime failure is asserted here.

Evidence: crates/ui-egui/src/state.rs; scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Script support; layout; caret; exported glyphs
- Check vertical text punctuation and mixed scripts; explicitly state unsupported writing modes.
- Repeat with native keyboard/pointer input; save, reopen and independently inspect the result.

## SP-046 - Accessibility beyond a populated application tree
**VERIFICATION GAP | P1**

The acceptance driver now requires populated AT-SPI nodes. This only proves some native accessibility exposure. Roles, names, editable states, live announcements, focus restoration, contrast and every custom timeline/monitor surface remain unaudited end to end.

Evidence: scripts/desktop_acceptance.py; docs/LOCAL-NATIVE-VALIDATION.md

- Traverse every modal and panel without a pointer; check no focus trap.
- Use real screen readers on target platforms and inspect live announcements.
- Measure 4.5:1 text and 3:1 control contrast; do not use colour as the only signal.

## SP-047 - DPI, compact layouts and multiple displays need acceptance
**VERIFICATION GAP | P2**

A 1600x1000 virtual window does not establish high-DPI, small-screen, large-text or multi-monitor behaviour. Tools overflow has focused tests, not blanket native-layout certification.

Evidence: crates/ui-egui/src/panels/tools.rs; docs/SCREEN-AND-TOOL-TEST-PLAN.md

- Check 100/150/200% scaling, large fonts and minimum window dimensions.
- Move windows between mixed-DPI displays and test full-screen transitions.
- Verify flyouts, numeric fields and modal action buttons remain reachable.

## SP-048 - Docking and workspace state need broader native testing
**VERIFICATION GAP | P2**

Workspace/docking code and harness cases exist. Native dock/float, keyboard recovery, detached windows, display removal and restart restoration are not fully accepted across targets.

Evidence: crates/ui-egui/src/dock.rs; crates/ui-egui/tests/it/workspaces_ui.rs

- Save/reset/rename/delete layouts and restart after each action.
- Remove a monitor and recover any off-screen floating panel.
- Verify focus follows the panel and stale workspace data fails safely.

## SP-049 - Project bins and media browsing need scale/error coverage
**VERIFICATION GAP | P1**

Import, bins, search and relinking exist and basic workflows have historical evidence. Huge collections, inaccessible folders, Unicode/long paths, cancel races and media moved during import require more acceptance.

Evidence: crates/ui-egui/tests/it/project_panel_ui.rs; docs/SCREEN-AND-TOOL-TEST-PLAN.md

- Import duplicate names and very large owned media sets.
- Rename/move/delete bins and undo without losing media references.
- Exercise read-only folders, missing drives and cancelled multi-file imports.

## SP-050 - Info and metadata accuracy/write policy needs validation
**VERIFICATION GAP | P1**

A populated metadata table is not proof that timecode, duration, rotation, frame rate or channel labels are correct. Writeback versus project-only metadata must be clear and preserve original media.

Evidence: crates/ui-egui/src/panels.rs; docs/SCREEN-AND-TOOL-TEST-PLAN.md

- Compare metadata with an independent parser for known fixtures.
- Switch selection rapidly and verify fields do not remain stale.
- Document editability and verify source hashes after editable metadata actions.

## SP-051 - Effect Controls and contextual Properties need deep checks
**VERIFICATION GAP | P1**

Controls and keyframe tests exist, but each effect parameter, mixed selection, reset, mask edit and contextual card requires an output-linked contract. This topic excludes the algorithm approximation in SP-021.

Evidence: crates/ui-egui/src/panels/effect_controls.rs; crates/ui-egui/tests/it/keyframes_ui.rs

- Edit numeric values with pointer and keyboard, then undo and reopen.
- Test mixed values, multi-selection, effect reorder/removal and parameter reset.
- Confirm preview/export responds to the intended parameter and not stale selection.

## SP-052 - Mixers, meters and voice-over need physical audio tests
**VERIFICATION GAP | P1**

Warm virtual output confirms callbacks, not speaker routing, microphone permissions, channel mapping, clipping accuracy, record latency or device loss on real hardware.

Evidence: docs/LOCAL-NATIVE-VALIDATION.md; crates/ui-egui/tests/it/audio51_ui.rs; voiceover_ui.rs

- Measure known-tone levels, gain/pan, mute/solo, sends and surround channels.
- Record a physical microphone, cancel safely and verify track/time placement.
- Check device removal/reselection and exported sample alignment.

## SP-053 - Graphics and template fidelity need end-to-end references
**VERIFICATION GAP | P2**

Shapes, text and templates have implementation paths. Font substitution, template compatibility, nested graphics, alpha edges and typography are not globally certified by presence or a screenshot.

Evidence: crates/ui-egui/tests/it/graphics_ui.rs; graphics_templates_ui.rs

- Load original templates with missing fonts and unsupported fields.
- Check transformed shapes, alignment, alpha and precise text metrics.
- Save/reopen and compare exported graphics with the intended layout.

## SP-054 - Sidecar captions and transcript editing need broader checks
**VERIFICATION GAP | P1**

SRT/WebVTT editing and burn-in are separate from embedded-stream extraction. Timing, style losses, long transcripts, language tags, overlapping cues and line wrapping need independent output acceptance.

Evidence: crates/ui-egui/tests/it/caption_export_ui.rs; transcript_ui.rs

- Round-trip owned sidecars with Unicode, overlaps and fractional boundaries.
- Verify burned-in pixels, cue order and any intentional format losses.
- Check transcript edits against source timing and disabled-model states.

## SP-055 - Export option coverage is narrower than the format catalog
**VERIFICATION GAP | P0**

Historical synthetic workflows and one local sample export passed. They do not cover every preset/profile/range, output collision, queue ordering or render failure. The old VFR pixel failure has later passing workflow evidence and is not counted as a new failure.

Evidence: docs/RELIABILITY-IMPLEMENTATION-2026-11-30.md; docs/LOCAL-NATIVE-VALIDATION.md

- Verify range boundaries, fractional frame rates, audio tails and channel layouts.
- Exercise cancel/retry and confirm partial-output cleanup and truthful completion.
- Independently decode representative outputs for pixels, samples and metadata.

## SP-056 - Proxy, nested-sequence and multicamera workflows need scale tests
**VERIFICATION GAP | P1**

These code paths are not established as absent. Long-GOP proxy switching, relink identity, nested timing and many-camera playback need repeatable native acceptance beyond individual harness cases.

Evidence: crates/ui-egui/tests/it/nested_ui.rs; docs/gaps.md G18; docs/SCREEN-AND-TOOL-TEST-PLAN.md

- Switch proxy/full media without changing clip in/out or source identity.
- Nest sequences with different rates and verify rendering, undo and reopen.
- Switch multicamera angles during playback and measure sync under load.

## SP-057 - History and markers need durable boundary checks
**VERIFICATION GAP | P1**

Undo/redo and marker code exists. Compound-operation granularity, redo invalidation, marker IDs/ranges and fractional-boundary persistence need per-workflow acceptance rather than a blanket panel pass.

Evidence: crates/ui-egui/tests/it/marker_edit_ui.rs; docs/SCREEN-AND-TOOL-TEST-PLAN.md

- Perform compound edits, undo to saved state, redo and branch history.
- Create/update/delete clip and sequence markers with exact boundaries.
- Reopen the project and verify marker identity and current state.

## SP-058 - Script, reference, timecode and notes need consistency checks
**VERIFICATION GAP | P2**

These ancillary panels are present, not verified missing. Their shared risk is stale project/selection identity and incorrect navigation or persistence; each surface has distinct acceptance below.

Evidence: crates/ui-egui/tests/it/script_ui.rs; timecode_ui.rs; docs/AUDIT-2026-11-30.md

- Relink script takes and verify reference monitor sync/independent modes.
- Check drop-frame minute/hour boundaries and reject invalid timecode.
- Save Unicode project notes and ensure panel switching does not lose edits.

## SP-059 - Events, status and progress require truthful failure states
**VERIFICATION GAP | P1**

Existing status/progress panels do not prove every background job reports accurate completion. Errors, cancellation, multiple jobs, stale notifications and safe copy/clear behaviour need a task-state audit.

Evidence: crates/ui-egui/tests/it/status_bar_ui.rs; docs/SCREEN-AND-TOOL-TEST-PLAN.md

- Cancel and fail concurrent import/render/model tasks deliberately.
- Check progress never reports success for a failed or cancelled operation.
- Ensure errors identify a remedy without leaking private paths or secrets.

## SP-060 - Offline help and residual user-facing identity need review
**PARTIAL SUPPORT / VERIFICATION GAP | P2**

Version/error branding and many labels are fixed. Legacy catalogs, help links and compatible identifiers remain. Some are required attribution; a sweep must not indiscriminately rename formats, commands or upstream credits. No owned comprehensive offline help is established.

Evidence: apps/scenepath/src/main.rs; docs/COMPARISON-AND-PLAN.md F07; ATTRIBUTION.md

- Review visible labels in every enabled language and platform integration.
- Distinguish explanatory upstream help links from product identity mistakes.
- Provide owned offline help, accurate version information and preserved attribution.

## SP-061 - Shared editing and integrated review lack equivalent evidence
**FEATURE NOT ESTABLISHED | P2**

No verified equivalent to Premiere Team Projects, Productions/bin locking and integrated timestamped review is established. ScenePath review-related panels are not proof of multi-editor conflict resolution or cloud collaboration.

Evidence: docs/READINESS-REVIEW.md; Adobe collaboration reference A2

- Decide whether local/shared-storage collaboration is a product goal.
- Specify locking, conflict resolution, offline operation and media ownership.
- If added, test concurrent edits and retain local editing without mandatory accounts.

## SP-062 - New assisted-editing capabilities are not equivalent
**FEATURE NOT ESTABLISHED | P3**

Optional speech/voice, scene detection and colour tools do not establish parity with Premiere documented media generation, assistant and advanced masking workflows. A Generative Extend toolbar variant is not declared; this is not evidence that every generative possibility is absent.

Evidence: docs/COMPARISON-AND-PLAN.md; docs/gaps.md G12; Adobe release reference A1

- Prioritize reliable editing before optional assisted features.
- Specify individual workflows instead of one misleading AI parity label.
- Require opt-in model/service use, licensing, consent, cancellation and clear limits.

## SP-063 - Final-tree format, lint and complete platform gates are incomplete
**VERIFICATION GAP | P1**

Python checks and whitespace checks pass, but full cargo fmt/clippy/xtask/platform validation has not been freshly completed. Historical formatting failures and ignored tests remain excluded from success claims. Current UI is red as detailed in SP-002.

Evidence: docs/LOCAL-NATIVE-VALIDATION.md; AGENTS.md; .github/workflows/native-ci.yml

- Run prescribed formatting/lint/layer/asset checks on the final revision.
- Run applicable full suites, not just selected test-name filters.
- Record ignored/unavailable cases separately and retain exact build/features.

## SP-064 - CI actions report deprecated Node.js runtime targets
**CONFIRMED CI WARNING | P3**

Fresh check annotations warn that checkout@v4 and upload-artifact@v4 target deprecated Node.js 20 and are forced to Node.js 24. This warning is not the established cause of either Rust test failure.

Evidence: .github/workflows/native-ci.yml; check annotations 143407750478 and 143408063853

- Review supported action versions and compatibility before upgrading.
- Keep workflow maintenance separate from product behaviour fixes.
- Verify artifact upload, checkout permissions and runner support after changes.
