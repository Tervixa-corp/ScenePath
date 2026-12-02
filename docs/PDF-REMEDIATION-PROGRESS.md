# PDF remediation progress

This is a follow-up ledger, not a claim that all 64 topics are fixed. The attachment supplied for this continuation has SHA256 `44e59c218e471ee18c320d93c3a0cb78565d4e2de79a189fe896c2db06f38653`. The restored workspace PDF differs (`ec1b2726a5cab49f08727cb2f4eda623fddc896b228acdf218a5de3ef14a7ef7`); it was preserved, not silently overwritten. The original report stays unchanged so its findings remain traceable.

## Implemented in this batch

- `01359a8`: probe reopened outputs without making an unresponsive stream the master clock; keep wall-clock motion, bounded timeout, and no rewind on delayed callback. Program and Source share the probe logic. Stop/restart clears pending probes.
- Recovery tests now distinguish a successfully opened but stuck device from one delivering samples. The old `Reviving` fake returned a constant zero even when labelled ticking; it now advances a counter. Existing Program/Source stalled-device integration tests were not edited or weakened.
- `a172d6e`: Rectangle and Ellipse can be assigned user keyboard shortcuts. Added actual key-dispatch coverage; no default shortcut is imposed on existing users.
- `b6ee20e`: workflows use checkout v5 and upload-artifact v6, both explicitly declaring Node 24. Actions runtime metadata and minimum runner requirement checked; full workflow execution remains pending.
- UI inventory generator now emits deterministic LF line endings; current snapshots list 237 literal commands and 875 integration test declarations, 8 ignored. These are inventories, not test results.

## Validation

Local: 11 Python tests pass; `git diff --check` passes. Cargo/native tools are absent in the current sandbox.

Fresh runs:
- **PASSED:** Audio recovery at `01359a8`: https://github.com/Tervixa-corp/ScenePath/actions/runs/46875247832 — 13 library recovery cases, 11 Source cases and 3 Program-clock cases, zero failures. Counts surfaced by inspection run 46877564424.
- **PASSED:** UI at audio commit: https://github.com/Tervixa-corp/ScenePath/actions/runs/46875253570
- **PASSED:** UI including shape shortcuts: https://github.com/Tervixa-corp/ScenePath/actions/runs/46875414336

Recovered old audio diagnostics: https://github.com/Tervixa-corp/ScenePath/actions/runs/46875258678 confirmed 13 library recovery tests passed, then Source integration failed. The earlier unknown failure cause is therefore diagnosed, not silently waived.

## All PDF topics accounted for

| ID | Topic | Current status |
|---|---|---|
| SP-001 | Cold-start audio can become silent | open: native reproduction required |
| SP-002 | Stalled-clock integration regressions after retry change | fixed: focused and full UI regressions pass |
| SP-003 | Dedicated audio recovery gate is red | closed for focused gate at 01359a8 |
| SP-004 | Software-rendered playback drops frames | open: not completed in this batch |
| SP-005 | Libraries panel has no asset-library implementation | partially implemented: project-local collections; integrated validation pending |
| SP-006 | Sequence geometry controls are partly read-only | partially implemented: PAR Linux/engine and UI CI pass; Editing Mode/Fields remain open |
| SP-007 | Sequence audio controls are incomplete | open: not completed in this batch |
| SP-008 | Sequence preview, depth and VR settings are limited | open: not completed in this batch |
| SP-009 | Embedded CEA-608/708 captions cannot be restored | open: not completed in this batch |
| SP-010 | Speech and voice capabilities depend on build features | open: not completed in this batch |
| SP-011 | HEVC and AV1 export depend on registered encoders | open: not completed in this batch |
| SP-012 | ScenePath lacks the newly registered upstream AMD AMF path | integrated: Windows format/clippy/platform tests pass; hardware acceptance open |
| SP-013 | Interchange fidelity and external-app round trips are unproven | open: not completed in this batch |
| SP-014 | Native Premiere project compatibility is not established | open: not completed in this batch |
| SP-015 | Third-party plugin hosting is not established | open: not completed in this batch |
| SP-016 | Professional camera decode coverage needs current fixtures | open: not completed in this batch |
| SP-017 | Camera RAW and specialist import remain uncertain | open: not completed in this batch |
| SP-018 | Layered stills, deep EXR and image metadata need validation | open: not completed in this batch |
| SP-019 | Specialist delivery formats and smart rendering lack acceptance | open: not completed in this batch |
| SP-020 | Automatic music remix to a target duration is unavailable | partially implemented: duration panel connected and cache isolation fixed; validation pending |
| SP-021 | Advanced effects have documented approximation risks | open: not completed in this batch |
| SP-022 | HDR, colour management and scopes lack hardware acceptance | open: not completed in this batch |
| SP-023 | Localization and right-to-left completeness are uncertain | open: not completed in this batch |
| SP-024 | Offline privacy and external-service boundaries need audit | open: not completed in this batch |
| SP-025 | Product licence, naming and redistribution decisions remain open | owner decision required |
| SP-026 | Platform installation lifecycle is not fully accepted | open: not completed in this batch |
| SP-027 | Adverse-condition project preservation needs wider coverage | open: not completed in this batch |
| SP-028 | No controlled three-app fidelity or performance benchmark | open: not completed in this batch |
| SP-029 | Selection tool: remaining acceptance | open: not completed in this batch |
| SP-030 | Track Select Forward tool: remaining acceptance | open: not completed in this batch |
| SP-031 | Track Select Backward tool: remaining acceptance | open: not completed in this batch |
| SP-032 | Ripple tool: remaining acceptance | open: not completed in this batch |
| SP-033 | Rolling tool: remaining acceptance | open: not completed in this batch |
| SP-034 | Rate Stretch tool: remaining acceptance | open: not completed in this batch |
| SP-035 | Remix tool: remaining acceptance | open: not completed in this batch |
| SP-036 | Razor tool: remaining acceptance | open: not completed in this batch |
| SP-037 | Slip tool: remaining acceptance | open: not completed in this batch |
| SP-038 | Slide tool: remaining acceptance | open: not completed in this batch |
| SP-039 | Pen tool: remaining acceptance | open: not completed in this batch |
| SP-040 | Rectangle tool: remaining acceptance | shortcut fix verified; drawing/export acceptance remains open |
| SP-041 | Ellipse tool: remaining acceptance | shortcut fix verified; drawing/export acceptance remains open |
| SP-042 | Hand tool: remaining acceptance | open: not completed in this batch |
| SP-043 | Zoom tool: remaining acceptance | open: not completed in this batch |
| SP-044 | Type tool: remaining acceptance | open: not completed in this batch |
| SP-045 | Vertical Type tool: remaining acceptance | open: not completed in this batch |
| SP-046 | Accessibility beyond a populated application tree | open: not completed in this batch |
| SP-047 | DPI, compact layouts and multiple displays need acceptance | open: not completed in this batch |
| SP-048 | Docking and workspace state need broader native testing | open: not completed in this batch |
| SP-049 | Project bins and media browsing need scale/error coverage | open: not completed in this batch |
| SP-050 | Info and metadata accuracy/write policy needs validation | open: not completed in this batch |
| SP-051 | Effect Controls and contextual Properties need deep checks | open: not completed in this batch |
| SP-052 | Mixers, meters and voice-over need physical audio tests | open: not completed in this batch |
| SP-053 | Graphics and template fidelity need end-to-end references | open: not completed in this batch |
| SP-054 | Sidecar captions and transcript editing need broader checks | open: not completed in this batch |
| SP-055 | Export option coverage is narrower than the format catalog | open: not completed in this batch |
| SP-056 | Proxy, nested-sequence and multicamera workflows need scale tests | open: not completed in this batch |
| SP-057 | History and markers need durable boundary checks | open: not completed in this batch |
| SP-058 | Script, reference, timecode and notes need consistency checks | open: not completed in this batch |
| SP-059 | Events, status and progress require truthful failure states | partially fixed: outcome/cancellation classification; integrated validation pending |
| SP-060 | Offline help and residual user-facing identity need review | partially implemented: embedded offline quick start passed full UI; residual identity open |
| SP-061 | Shared editing and integrated review lack equivalent evidence | open: not completed in this batch |
| SP-062 | New assisted-editing capabilities are not equivalent | open: not completed in this batch |
| SP-063 | Final-tree format, lint and complete platform gates are incomplete | partially implemented: focused regression gate added; final-tree/platform acceptance open |
| SP-064 | CI actions report deprecated Node.js runtime targets | implemented: checkout runtime verified; artifact runtime pending |

## Validation commands

```sh
python3 -m unittest discover -s tests -v
git diff --check
cargo test --locked -p filmcraft-ui-egui --lib audio_recovery_tests -- --test-threads=2
cargo test --locked -p filmcraft-ui-egui --test it source_playback_ui:: -- --test-threads=2
cargo test --locked -p filmcraft-ui-egui --test it playback_clock_ui:: -- --test-threads=2
cargo test --locked -p filmcraft-ui-egui --test it keyboard_ui::shape_tools_accept_custom_keyboard_bindings
```

The audio Cargo commands passed in hosted CI at `01359a8`, not locally. Shape-shortcut and full UI acceptance passed at `a172d6e` (867 passed, zero failed, 8 ignored). The new pixel-aspect changes are queued separately.

Node 24 checkout validation: inspection run 46877424649 passed using checkout v5. Artifact action v6 metadata declares Node 24, but its upload path has not yet been exercised in a fresh run.

## Remaining scope

Libraries, unsupported sequence controls, embedded-caption decoding, AMF integration, native project compatibility, plugin hosting and professional media/delivery expansion are substantial separate implementations. Hardware/device/display acceptance, assistive-technology review and licensed external-application interoperability require appropriate environments. They are not completed by these fixes. Product naming/licensing choices cannot be selected on the owner's behalf.

Each open topic retains its original concrete close-out checks in `docs/validation/pdf-remediation-progress.json`. No unsupported control was made to pretend it works, no test was ignored, no output tolerance was loosened, and no report entry was relabelled fixed merely because a code path exists.

## Sequence geometry follow-up

Commit `1a6843c` adds editable Pixel Aspect Ratio to existing/new sequence dialogs
and a `par: [numerator, denominator]` parameter to `sequence.settings` and
`file.newSequence`. Ratios are reduced using the existing project helper and
rejected if zero, malformed or outside the renderer's existing 1:8 through 8:1
bounds. Existing rendering, saved project settings and command undo are reused.
The dialog's display-aspect preview follows its draft ratio; Cancel leaves the
project unchanged. The UI offers common ratios and retains a custom current
ratio. Other custom valid ratios can be set through automation.

Added engine coverage for actual composition geometry, JSON persistence, undo/
redo, malformed-input atomicity, and new-sequence ratios. Added UI coverage for
picker changes, cancellation, existing/new sequence application and undo.
Both hosted CI runs completed successfully at `1a6843c`. Exact fresh test counts
have not been retrieved; these are run-level conclusions, not invented counts:

- Linux/engine: https://github.com/Tervixa-corp/ScenePath/actions/runs/46881013172
- UI: https://github.com/Tervixa-corp/ScenePath/actions/runs/46881018424

No claim that sequence field-order, editing-mode, preview-codec, VR or other
unsupported controls now work is made. SP-006 is only partially addressed.

Previous full UI success was independently surfaced by inspection run
46880769879: **867 passed, 0 failed, 8 ignored**, revision `a172d6e`.
Local Python checks: **11 passed**; whitespace check passed. Cargo, formatting,
clippy, native audio/display and final-tree cross-platform acceptance are not
represented as freshly passed local checks.


## AMF source integration

Imported the pinned upstream MIT-licensed Windows AMF backend, retaining AMD
SDK notices and ABI/factory-decline tests. Registered conditional HEVC/HDR
probes and H.264/HEVC export; NVENC takes precedence on mixed-adapter hosts.
AV1 export remains disabled. See `docs/AMF-INTEGRATION.md` for provenance and
boundaries. Windows compilation/tests and physical-device export acceptance
are pending; this is not a closure claim for SP-011, SP-012 or SP-022.


## Embedded offline help (SP-060)

An owned quick start now opens from Help through `help.offline`. Its translated
content is embedded Rust text and is also returned through automation. It does
not read a remote resource or invoke the browser. Existing online documentation
and F1 behavior remain unchanged. A regression rejects browser calls, checks
visible help, dismisses it with Escape, and verifies the project is unchanged.

Accessibility design: a standard resizable window with built-in heading/label
nodes, scroll area and a keyboard-focusable Close button. Real focus moves to
Close on opening; Escape dismisses it. Existing window and text theme tokens are
used. No proprietary app was operated or copied. Native accessibility adapters,
focus restoration and magnifier/screen-reader acceptance are not certified here.
No screenshot was taken in this environment. Full manual coverage and residual
identity review remain open. English source strings use the translation system;
new locale translations are not fabricated.

Windows AMF run 46885871742 failed at formatting before compilation/tests. That
is a failed check, not hardware or encoder validation; diagnostics are in flight.

### Follow-up CI evidence

- Initial Windows formatting traversed incomplete vendored-workspace test paths;
  the workflow now scopes formatting to `filmcraft-platform` (not dependencies).
- Run 46886254919 then identified AMF module ordering; fixed in `f53d971`.
- Windows run 46886746237 at `f53d971`: platform formatting **passed**;
  clippy/compilation and platform tests still in progress when recorded.
- Offline help full UI run 46886206329 at `3d0bd55`: still in progress when recorded.
- Local scaffold tests **11 passed**; `git diff --check` passed.

These entries supersede neither physical-device gates nor the immutable PDF.


Latest Windows result: 46886746237 passed platform formatting, then stopped in
unchanged vendored `craft-raw` because `unpack_words32_msb` is unused (inspection
46887525834). No platform test success is claimed. New run 46887785183 at
`b330e39` scopes clippy to platform code with `--no-deps`; platform tests now run
independently even if linting fails, while the lint failure still fails the job.
No lint allowance or test assertion was removed. This new run and offline-help
UI run 46886206329 remain pending at this update.


## Latest implementation stretch

- Reconciled the restored source tree against `origin/arena/979a04ed-scenepath`:
  every source blob matched the last pushed revision; only the restored report PDF
  differed. Realigned local branch/index to that existing revision, preserving PDF.
- SP-005: working project-local asset collections (not cloud or cross-project media
  packages), undo/redo, bounded atomic commands and guarded membership metadata.
  Details: `docs/LOCAL-ASSET-COLLECTIONS.md`.
- SP-020/SP-035: Essential Sound's formerly stale “unavailable” text is replaced
  by target-duration controls invoking the existing beat-based backend. Original
  duration can be restored. Independent export/listening acceptance remains open.
- SP-020: fixed analysis cache collisions between projects or relinked sources:
  weak media-source identity plus source range and sample rate, not project-local
  numeric IDs. Regression uses generated rhythmic music versus equal-length silence.
  Added saved/reloaded audio-plan and mixed-sample equivalence coverage.
- SP-059: cancellation requests no longer conceal a simultaneous real failure.
  `jobs.list` includes running/cancelling/cancelled/failed/succeeded state. UI and
  Events classify the terminal result, not an arbitrary “cancel” substring.
- SP-012 and SP-060 earlier pending hosted runs are now confirmed successful at
  their tested revisions: Windows 46887785183 and UI 46886206329 respectively.
  Exact fresh counts were not retrieved; physical hardware remains unverified.

Local tooling: Python scaffold suite 11 passed. Changed Rust files were parsed/
formatted with a cached MIT-licensed rustfmt-on-Wasm tool (not an app dependency,
not committed). This is **not** a local cargo build, clippy or runtime result.
Hosted integration runs are pending. No baseline PDF topic is closed merely
because it is mapped to an existing test, an explanation or a future check.
