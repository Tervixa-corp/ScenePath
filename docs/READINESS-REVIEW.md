# ScenePath readiness review: FilmCraft and Adobe Premiere comparison

## Verdict

**Not perfect; not exhaustively verified; not yet justified as a production-ready Premiere replacement.**
ScenePath is a substantial native Rust editor with useful working, tested editing paths—not
just a visual mockup. The evidence supports continued development and controlled evaluation.
It does not support claiming every tool, function, screen, effect, format or device works.

This is a source/readiness review of the current working tree on
`arena/979a04ed-scenepath`. Existing work was preserved. This review changes documentation,
not engine behavior, dependencies or workflows.

## What was checked again, and what was not

Fresh checks in this review:

- Read repository rules, clean-room restrictions, current source, acceptance ledgers,
  native-results JSON, static command/test inventories and inherited parity documents.
- Ran `python3 -m unittest discover -s tests -v`: **11 passed**.
- Ran `git diff --check`: **passed**.
- Confirmed **29 panel kinds**, **235 literal UI command declarations**, and **874 UI
  integration-test declarations**, eight marked ignored. These counts are inventories,
  **not runtime passes**. Dynamic commands/widgets are outside the literal command snapshot.
- Inspected disabled sequence controls, Libraries dispatch, export availability,
  interchange limitations, optional speech configuration and selected source differences
  from a newly retrieved FilmCraft snapshot.
- Read public Adobe feature/release documentation. No proprietary app was operated,
  installed, instrumented or read internally. No proprietary code/assets were copied.

The previous completed local native pass remains the execution evidence:

| Recorded execution | Result | Limits |
|---|---|---|
| Canonical desktop and CLI build/install | Passed in Debian 12 sandbox | Not a fresh build in this review or a distributable installer |
| Selected Rust foundations/engine/audio/render/interchange/color/captions/scopes/edit | 1,854 passed, zero failed, nine existing ignored | Not all workspace packages, functions or media combinations |
| Native tools | All 17 basic scenarios passed in the isolated run | Warm virtual audio sink; not all modifiers, cancel paths, nested sequences or edge cases |
| Sample workflow | Native Razor/Type, save, fresh-process reopen, H.264/AAC export and independent decode passed; source hash unchanged | Short generated project, not long-form production/media fidelity |
| Native accessibility | Initial tree: 194 nodes; edited tree reached 250-node capture limit | Native tree presence, not complete naming/focus/screen-reader acceptance |
| Earlier headless UI CI | Ledger records 866 passed, eight ignored at its named revision | Historical result, not a fresh current-tree full-suite pass |

See [local native validation](LOCAL-NATIVE-VALIDATION.md),
[recorded machine-readable results](validation/local-native-results.json), and the
[reliability ledger](RELIABILITY-IMPLEMENTATION-2026-11-30.md).

The sandbox was recreated: Rust, the installed native binaries, media tools and transient
native screenshots were absent when this review began. **No new Rust or native-window run
was performed here.** The previous results were not relabeled as reruns. Exhaustively
rechecking everything would require restored dependencies plus a defined multi-platform
acceptance matrix; even that would not prove perfection.

## All screen groups: implementation versus verification

The complete `PanelKind` set is covered by the groups below. Source dispatch is not a claim
that every screen was opened and tested interactively in this review.

| Screen group | Panel kinds | Assessment |
|---|---|---|
| Media organization | Project, Media Browser, Libraries, Info, Metadata, History, Markers | Organization/metadata/history code exists. **Libraries explicitly unavailable.** Long-path, relink, missing-media and large-bin workflows need broader acceptance. |
| Editing | Timeline, Tools | All 17 named basic gestures have recorded native passes. Full modifier/selection/linking/ripple/transition/cancel/undo combinations are not certified. |
| Monitoring | Source, Program, Reference Monitor, Timecode | Playback, preview and time displays exist. Source/program A/V sync, cold devices, fractional/VFR time and multi-monitor/DPI need further tests. |
| Effects and color | Effects, Effect Controls, Color Grading, Video Scopes, Properties | Broad implementation and selected numerical/render tests. Parameter extremes, interpolation, masks, HDR, alpha and preview/export consistency remain incomplete evidence. |
| Audio | Audio Clip Mixer, Audio Track Mixer, Audio Meters, Essential Sound | DSP/mixer code and tests exist. Cold virtual sink failure is reproduced; real audio interfaces, microphone permissions, channel routing and device-loss recovery need acceptance. |
| Titles, captions and transcripts | Essential Graphics, Text, Script | Native typed-title workflow passed; caption and transcript-related code exists. Font fallback, complex scripts, caption timing/export variations and packaged transcription are not fully verified. |
| Voice synthesis | Text to Speech | Optional backend/model-dependent functionality; not an unconditional feature guarantee for default packages. |
| Diagnostics and notes | Events, Progress, Project Notes | Present in panel dispatch. Error/cancel reporting, progress accuracy, persistence and keyboard accessibility require scenario checks. |

Separate modes/dialogs also require coverage: Import/Edit/Export, home/startup, New Sequence,
Sequence Settings, preferences, keyboard editor, native file dialogs, relink, recovery, export
queue, docking/floating panels and resize/DPI. Counting 29 panel kinds does not cover these.

## Definite gaps or restrictions verified in current code

1. **Libraries is unavailable.** `crates/ui-egui/src/panels.rs` displays an explicit
   unavailable message, pointing users to the Project panel. A local reusable asset/preset
   library could be added; mandatory cloud integration is unnecessary.
2. **Some sequence settings are not editable/supported.** The header and controls in
   `crates/ui-egui/src/panels/sequence_settings.rs` identify editing mode, pixel-aspect
   editing, fields, channel-count controls, audio display format, preview format/codec/size,
   maximum bit depth and VR properties as unsupported/read-only. Pixel-aspect rendering
   existing elsewhere does not make its dialog editable. Linear-light compositing is fixed
   behavior, not a user-selectable mode.
3. **HEVC/AV1 export is conditional.** `crates/export/src/format.rs` has no built-in software
   encoder for either; a platform encoder must register support. Actual device capabilities
   and HDR support must be checked, not inferred from a format name in source.
4. **Interchange is not lossless for every feature.** `crates/interchange/README.md` explicitly
   records AAF/OMF omissions/approximations, including speed/frame-hold handling, graphics,
   synthetic media and most effects. Own-format save/reopen does not prove cross-app fidelity.
5. **No demonstrated native Premiere-project or third-party plugin ecosystem parity.**
   Current `crates`/`apps` search found no `.prproj` implementation or VST3/OFX host; upstream
   also documents those gaps. Treat this as no established support, not a formal proof from
   string search alone. Existing EDL/XML/OTIO/AAF/OMF paths are different capabilities.

## ScenePath versus FilmCraft

A fresh GitHub source comparison used immutable FilmCraft snapshot
`0b4de505f1ab8fe4f0629d5affd7d01cf638af5d`. This is a source snapshot, **not an independently
built/tested FilmCraft executable**. The earlier audit used `431d5df1`; do not conflate them.

| Sample | Comparison with ScenePath working tree | Meaning |
|---|---|---|
| `crates/render/src/lib.rs` | Byte-identical | Shared crate entry point; not proof the entire renderer/dependency graph is identical |
| `crates/export/src/format.rs` | Byte-identical | Shared format availability contract, including conditional encoders |
| `crates/edit/src/lib.rs` | Different | Upstream extracted split-item handling; inspect surrounding transition-edit changes/tests before considering an update |
| `crates/ui-egui/src/source_playback.rs` | Different | Upstream adds a continuous-run identifier; investigate related changes before syncing, not proof of a current ScenePath defect |
| Engine command registry, panels dispatch, sequence-settings source | Different | Some differences are ScenePath wording/policy; a source difference is not inherently a feature improvement |

FilmCraft's inspected `docs/gaps.md` still acknowledges gaps in project interchange,
plugins, hardware, media support, reliability, effects depth and parity measurement. Those
statements may lag code. ScenePath inherits a foundation and potentially shared limitations;
branding, test passes and fork-specific safety fixes do not automatically make it more capable
or reliable than FilmCraft across all workflows.

**Recommendation:** review upstream changes individually with provenance, focused regression
cases and full relevant tests. Do not replace ScenePath wholesale or assume a newer commit is
safe. Neither app was benchmarked head-to-head in this review.

## Premiere comparison: documented capability, not measured equivalence

Existing inherited parity documents target Premiere 26.5.2. Adobe's retrieved release notes
now document version 27.0, including a color-focused workspace, AI assistance and expanded
Properties/masking workflows. The old documents therefore are not a complete current target.
[4](https://helpx.adobe.com/premiere/desktop/whats-new/release-notes.html)

| Area | Premiere public reference | ScenePath conclusion |
|---|---|---|
| Core editing and UI | Adobe documents timeline/text-based workflows and evolving Properties tools. [4](https://helpx.adobe.com/premiere/desktop/whats-new/release-notes.html) | Familiar NLE UI and basic native editing evidence; no all-screen/gesture equivalence certification. |
| Color/HDR | Documented input/working/output color management, camera RAW handling and tone mapping. [1](https://helpx.adobe.com/premiere/desktop/correct-color/set-up-color-management/about-color-management.html) | Color engine/controls exist; independent color/alpha/HDR reference validation and physical-display acceptance remain required. |
| Plugins | Adobe documents third-party effects, audio, codecs, titles and workflow extensions. [5](https://helpx.adobe.com/premiere/desktop/use-premiere-with-other-apps/plug-ins.html) | No established comparable plugin-host ecosystem. |
| Multi-editor organization | Adobe documents Productions for linked multi-project workflows and Team Projects/cloud collaboration. [2](https://helpx.adobe.com/premiere/desktop/collaborate-with-others/collaborate-using-productions/about-productions.html) [4](https://helpx.adobe.com/my_en/premiere/desktop/collaborate-with-others/collaboration-in-premiere.html) | No verified equivalent collaborative workflow. Optional local/shared-storage collaboration would fit ScenePath better than mandatory accounts. |
| New AI-assisted workflows | Adobe release notes describe generation, transcript-driven assembly and assistant features. [4](https://helpx.adobe.com/premiere/desktop/whats-new/release-notes.html) | Do not present optional speech/voice backends or automation as full equivalence. AI is a lower priority than reliable editing. |
| Output compatibility | Adobe documents OTIO interchange in its newer release notes. [4](https://helpx.adobe.com/premiere/desktop/whats-new/release-notes.html) | ScenePath has several interchange implementations; end-to-end cross-app round trips and honest loss reports still need validation. |

These comparisons establish requirements to investigate, not that Premiere is bug-free or that
ScenePath must copy its UI, cloud services, proprietary formats, assets or feature names.
No defensible single “percent of Premiere” or “percent perfect” was measured. Do not reuse
inherited breadth/readiness percentages as ScenePath certification.

## Recommended edits, in priority order

### First: fix or close release-blocking evidence gaps

1. **Cold-start audio:** fix the reproduced first-callback/stall interaction. Acceptance must
   start with an idle device, sustain callbacks without a warmup stream, keep A/V aligned and
   recover from device loss/reselection. Preserve the existing no-freeze fallback.
2. **Playback performance:** investigate the isolated software-renderer result (six shown,
   29 dropped frames). Benchmark decode/mix/composite/present separately. Establish 1080p/4K,
   mixed-frame-rate, effects-heavy and long-timeline targets on named physical hardware.
   The sandbox result is not a benchmark against Premiere or proof that all GPUs are slow.
3. **Current-tree platform gates:** restore dependencies and run the complete selected native,
   full UI, formatting/lint and packaging gates against the final tree; then real Windows,
   macOS and Linux install/edit/save/export tests. Historical passes are not interchangeable.
4. **Data preservation:** expand disk-full, permission-denied, cancel, output conflict, crash,
   backup/recovery, moved media and long-project tests. Existing Windows output-identity fixes
   are already recorded; the older audit's claim of no Windows identity check is superseded.

### Next: deepen current features before adding more buttons

5. **UI audit by screen:** keyboard-only use, focus restoration, screen readers, contrast,
   200% text/DPI, resize/docking, modal errors and panel persistence. A nonempty tree alone
   is insufficient. Exercise all 235 literal commands plus dynamic/conditional controls.
6. **Output fidelity:** golden corpus for transitions, keyframes, masks, transforms, alpha,
   color/scopes and audio. Compare CPU/GPU preview and export with independent references;
   follow clean-room policy for any external-product reference work.
7. **Media matrix:** representative licensed/generated 8/10-bit, 4:2:0/4:2:2, VFR, rotation,
   phone/camera, fractional-rate, multistream, corrupt/truncated and Unicode-path inputs.
   Run on devices where platform codecs are absent as well as available.
8. **Documentation/capability honesty:** distinguish implemented, tested, conditional and
   unsupported. README still contains pre-validation claims, while inherited parity/gap docs
   can predate fixes. Keep an evidence ledger instead of silently marking everything done.

### Optional additions, selected for the intended audience

- Local reusable asset/preset library and local template organization.
- The unsupported sequence-setting edits users actually need, with save/render/undo tests.
- More interoperable timeline import/export and actionable feature-loss reports.
- Broader codec/GPU support only after capability detection and independent conformance tests.
- Plugin hosting, shared-project collaboration and offline/consent-based AI if product scope
  warrants their implementation, security, licensing and maintenance costs.

Do not add fake controls, change license terms, release publicly, add mandatory accounts or
silently enable model/network downloads to make a checklist look complete.

## Bottom line

**Useful and promising: yes. Fully verified or perfect: no.**
Prioritize audio, playback performance, preservation, whole-screen accessibility and real
platform acceptance. Add features after those gates are solid. A catalogue match, FilmCraft
lineage, screenshots and passing selected tests are each useful evidence—but none is a
certificate that all functionality matches Premiere or never fails.

## Implementation follow-up — current branch

The comparison above is not a declaration that all errors were found or fixed.
Confirmed ScenePath changes now committed and pushed on `arena/979a04ed-scenepath`:

- `f4bb124`: Program and Source monitors schedule a new output attempt after an
  opened audio device stops advancing. Includes a deterministic regression test;
  this does not yet prove the cold-device startup problem is solved.
- `3197fdf`: dedicated manual audio regression CI scope, including library recovery
  tests and both monitors' integration tests.
- `e4d60b3`: graphics fallback notice no longer claims a previous crash when the
  graphics mode may have been explicitly selected by the user.
- `9eff968`: desktop version and argument-error output use ScenePath identity.
- `2294594`: native acceptance requires sustained audio callbacks on the device
  clock and a populated native application accessibility tree, rather than
  accepting silent wall-clock playback or an empty accessibility desktop.

Fresh local checks: 11 Python tests passed; `git diff --check` passed.
Rust is unavailable in the current sandbox. Actual external validation was started:

- [Audio regressions, commit 3197fdf](https://github.com/Tervixa-corp/ScenePath/actions/runs/46866092590)
- [Headless UI audit, commit 2294594](https://github.com/Tervixa-corp/ScenePath/actions/runs/46866181525)

Both runs were **in progress at the last check**. Neither is counted as passing.
They do not substitute for physical-device audio, rendering performance, Windows/
macOS installation, Premiere round-trip compatibility, or exhaustive UI acceptance.

### Completed-run update

Both fresh runs have now completed with **failure**. Audio run 46866092590
failed in its test step (exit 101); redirected log/artifact storage is blocked in
this environment, so its specific failure cause is not established. UI run
46866181525 reported **864 passed, 2 failed, 8 ignored**. Failed cases:

- `playback_clock_ui::a_stalled_audio_device_does_not_freeze_playback`
- `source_playback_ui::stalled_source_audio_falls_back_to_wall_clock`

Both assertions observe `audio_clock` still true at the final check following the
new retry lifecycle. Diagnose whether an attempted stream is incorrectly treated
as an advancing clock; do not weaken the existing no-freeze tests to obtain green
CI. The repeated queued-frame idle regression step passed.

All accumulated implementation edits and evidence were merged via PR #4 into
`main` at `1de7308f746ec879eb070c1fa0a76de54d0b2101` at the owner's explicit request.
That merge is not release approval or a passing validation claim.

The subsequent refreshed comparison and complete 80-page review register are in
[the PDF](reports/ScenePath-Three-App-Audit-80-Pages.pdf), with
[searchable text](reports/ScenePath-Three-App-Audit.md) and
[structured findings](reports/scenepath-audit-register.json).
The new FilmCraft source snapshot is `1c2616fa0ad0f6f51bdab050b8d59dc0c17ce339`;
its AMF encoder registration is a confirmed difference from ScenePath, not a
runtime performance measurement. The original source comparison above remains
historical and pinned to its stated older revision.
