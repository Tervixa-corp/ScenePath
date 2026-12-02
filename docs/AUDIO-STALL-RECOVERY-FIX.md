# Audio-stall retry correction — implementation and verification status

## Defect

Both Program and Source transport distinguish a device that returns no playback clock
from one that keeps returning an unchanged frame count. Both paths correctly switch to
the wall clock rather than freezing the timeline. However, the unchanged-count path
stopped the device without scheduling a reopen. A successful start clears the retry
deadline, so that playback run could remain silent indefinitely even after the device
became available again.

This is directly visible in `crates/ui-egui/src/app/playback.rs` and
`crates/ui-egui/src/source_playback.rs`. It is related to, but not synonymous with,
the previously reproduced cold PulseAudio null-sink startup delay.

## Change

- Schedule the existing `AUDIO_RETRY_S` retry after a Program audio-clock stall.
- Schedule the same retry for a Source clock stall, not only a missing clock.
- Preserve the existing one-second no-freeze fallback and current-position reanchoring.
- Preserve explicit stop behavior, which prevents transport advancement/retries.
- No device backend, stall threshold, dependency, workflow, test ignore or public
  feature declaration changed.

## Regression case

`stalled_outputs_are_retried_for_program_and_source_without_rewinding` exercises both
monitors with a fake output that successfully opens but reports a stuck frame counter.
It checks wall-clock progress, reopening without pause/play, no backward position jump,
clock reacquisition and cancellation after stop. Existing lost-device and failed-open
cases do not exercise the stuck-but-still-present clock branch.

The test is in the existing UI library audio-recovery module. It uses deterministic
clock advancement, not sleeps or a physical device. With the previous code, the retry
count remains unchanged and the retry assertion should fail. That expectation has
**not yet been confirmed by a Rust execution in this sandbox**.

## Actual checks this turn

- Repository rules and testing standard read; searched repository issues/PRs for
  the audio-stall retry work and inspected relevant main history.
- `python3 -m unittest discover -s tests -v`: **11 passed**.
- `git diff --check`: **passed**.
- Rust build, regression execution, clippy, formatting and native cold-start rerun:
  **not run**. The recreated sandbox has no Cargo/Rust toolchain or restored dependencies.
  Previous 1,854-test results predate this patch and do not validate it.

Run after restoring dependencies:

```sh
cargo test --locked -p filmcraft-ui-egui --lib \
  stalled_outputs_are_retried_for_program_and_source_without_rewinding
cargo test --locked -p filmcraft-ui-egui --lib audio_recovery_tests
cargo test --locked -p filmcraft-ui-egui
cargo clippy --locked -p filmcraft-ui-egui --all-targets -- -D warnings
cargo fmt --check
```

Also repeat the native test with a **cold** audio device and no silent keepalive.
This patch makes a stalled stream retry; it does not establish that repeated reopening
will overcome every cold device delay or deliver gapless sound. Do not mark the full
cold-start problem resolved until that experiment passes.

## Remaining scope

The larger readiness review is still open: software-renderer frame drops, physical
GPU/audio testing, all-screen keyboard/accessibility, platform packaging/runtime,
preservation fault injection, output fidelity, unsupported sequence controls and a
local asset library. Some are missing product features rather than bugs. They are
not fixed by the audio change and must not be marked complete without implementation
and applicable acceptance evidence. See `docs/READINESS-REVIEW.md`.

## Subsequent CI result — not validated as fixed

Audio CI run 46866092590 failed in its test step. Its specific cause could not be
retrieved through the blocked redirected log/artifact storage hosts. Full UI run
46866181525 failed with 864 passed, 2 failed and 8 ignored. Both existing stalled
monitor cases (`playback_clock_ui::a_stalled_audio_device_does_not_freeze_playback`
and `source_playback_ui::stalled_source_audio_falls_back_to_wall_clock`) observed
an active `audio_clock` at their final check after the retry change. The retry
lifecycle and distinction between stream-open and clock-advancing require
investigation. Existing assertions have not been weakened or removed.

These changes were merged by PR #4 at the owner's explicit request, with failed/
incomplete CI disclosed. Merging does not establish correct cold-start audio.

## PDF remediation follow-up

Commit `01359a8` separates reopened-stream probing from an advancing master
clock. A zero-frame retry leaves both monitors on wall time; the stream has a
bounded callback grace period, delayed recovery cannot rewind the displayed
frame, and stop clears probing/retry state. Initial playback keeps its existing
preroll contract; physical cold-start audio and A/V alignment remain open.

Focused run [46875247832](https://github.com/Tervixa-corp/ScenePath/actions/runs/46875247832)
**passed**: 13 recovery library tests, 11 Source integration tests and 3 Program
clock tests. Inspection run 46877564424 independently surfaced all three runner
summaries. Existing stalled-clock integration assertions were not edited.
The recovery fake now advances frames when it claims to be ticking; the delayed
callback regression explicitly keeps frames at zero until recovery is requested.

The original dedicated-run cause was also recovered via inspection run
46875258678: its 13 library tests passed, then Source stalled-clock integration
failed. The earlier missing-log diagnosis is superseded by that evidence.
See `docs/PDF-REMEDIATION-PROGRESS.md` for current full-UI and other PDF topics.
