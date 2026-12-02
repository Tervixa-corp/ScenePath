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
