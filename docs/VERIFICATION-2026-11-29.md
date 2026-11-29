# Verification and remaining work — 2026-11-29

This supplements the comparison, which records findings from the earlier source-audit baseline. It is not a release certification.

## Follow-up edits

- Removed the upstream Windows `--finish-update` helper entry point. Startup update checks and the updater menu were already disabled. A broader network/process audit is still required.
- Labeled F1 as online upstream FilmCraft help and changed the Quit and sequence-settings messages to ScenePath. Other legacy names and links remain; offline ScenePath help does not exist.
- Added matching 256/512 ScenePath icons and a ScenePath name for the opt-in Linux dev desktop entry. They have not been checked in an X11 or Wayland session.
- Added provenance sidecars and corrected attribution for replacement icons. License terms for the new ScenePath artwork remain **undecided**; a passing attribution checker would not confer redistribution rights.
- Made the installer version a required preprocessor input, supplied by both Windows workflows from `workspace.package.version` in `Cargo.toml`. Installer compilation, upgrade and uninstall behavior remain unverified.
- Added pull-request CI for Linux desktop compilation, foundation and synthetic media tests, and Windows compilation plus an unsigned installer. Configuration and its first runs need to be checked on GitHub; passing compilation does not prove every UI control works.

## Commands and results

- `python3 -m unittest discover -s tests -v`: **5 passed** (static scaffold and inventory checks only).
- A temporary, third-party `rustc-bin` PyPI wheel (1.100.1) and its companion wheels were installed outside the repository. `rustc --version` and `cargo --version` ran. This is not an official authenticated Rust distribution; no provenance assurance was established. It is not a production build toolchain and must not be used for a release.
- The wheel omits lld; a standalone hello-world program compiled and ran with `-C linker=cc -C link-self-contained=-linker -C link-arg=-fuse-ld=bfd`. This does not compile or test ScenePath.
- `cargo metadata --no-deps --format-version 1 --offline` succeeded (35 workspace members). `cargo test --locked --offline -p filmcraft-time` failed before compiling because the git dependency on the pinned egui fork is not cached. Crates.io and the official Rust download service were unreachable here; desktop development headers and a graphical display are also absent.
- No native application build, GUI control, actual editing/export workflow, Windows installer, or network behavior was verified locally. The first CI workflow push had an invalid YAML plain scalar and failed before starting any job; it was corrected in the follow-up commit and must be rerun.

## Still required before merge/release

The list in `COMPARISON-AND-PLAN.md` remains substantive: functional tool/panel coverage including a small-panel tool overflow, media import/edit/save/undo/export correctness, GUI and installer acceptance, Linux/macOS/Windows platform validation, legal/license decisions, comprehensive privacy/network review and real codec fixtures. There is no evidence of complete Premiere parity. Do not treat this draft as merge-ready merely because the branch exists or CI is configured.

## First GitHub CI run (commit `e84da23`)

[Native CI run](https://github.com/Tervixa-corp/ScenePath/actions/runs/46246617710): Linux `cargo check --locked -p filmcraft`, static scaffold checks and editing-foundation tests passed. The headless real-media workflow step **failed with exit code 101**; this sandbox cannot access GitHub's external log-storage host, so the underlying cause is not established. The Windows foundation tests, release desktop build, `--version` smoke test, and unsigned installer build succeeded; a `setup.exe` artifact was uploaded. Installation, uninstall, upgrades and GUI editing remain untested. CI was subsequently amended to surface the tail of failed media test logs in a GitHub error annotation so the next run can be diagnosed without hiding failure. No interactive GUI test has been performed.

A second CI run at commit `2719d11` repeated the Linux media-step failure. Its diagnostic annotation was truncated before the error; the CI annotation was shortened and color disabled for the next diagnostic run. The original run log is still inaccessible from this sandbox.

## Diagnostic media run (commit `932cb80`)

[Diagnostic CI run](https://github.com/Tervixa-corp/ScenePath/actions/runs/46249247443): Linux desktop checking and editing-foundation tests passed again. Of the two synthetic headless media workflows, the camera/ProRes workflow passed and the phone VFR/H.264 workflow failed: at export frame 20, the expected source frame was the closest match but mean pixel difference was 19.04, over the test's threshold of 6.0. The test stopped there; its later title, audio and sync checks were not reached. The cause is not yet determined: do not weaken the assertion or assume the failure is harmless without inspecting the decoded frames, color transforms and encoding. The Windows job in this run was still running at the time of this note. The earlier Windows artifact comes from `e84da23`, not this later commit.

## Screen and tool audit follow-up

The Windows job of [diagnostic run 46249247443](https://github.com/Tervixa-corp/ScenePath/actions/runs/46249247443) subsequently completed successfully and produced an unsigned installer artifact. Install/uninstall and GUI interaction have still not been tested.

The [headless UI integration audit](https://github.com/Tervixa-corp/ScenePath/actions/runs/46253581956) was dispatched for commit `36c0086` using `cargo test --locked -p filmcraft-ui-egui --test it -- --test-threads=2`; it was still running when this note was written. Check the run for final status and its uploaded log. A static scan identified 873 test declarations, eight ignored by default; this is **not** the number executed or passed. The test harness is not a real desktop session and does not validate every GUI control.

On the comparison follow-up, `python3 -m unittest discover -s tests -v` passed **6** local static tests. The current app was compared again to pinned upstream FilmCraft source and Adobe's November 2026 documentation; see the updated comparison and screen/tool plan for gaps and unresolved questions.

## UI audit results and follow-up (not release certification)

[UI integration audit 46253581956](https://github.com/Tervixa-corp/ScenePath/actions/runs/46253581956), commit `36c0086`: **850 passed, 15 failed, eight ignored**. [Diagnostic run 46258806772](https://github.com/Tervixa-corp/ScenePath/actions/runs/46258806772) surfaced individual failures: fourteen include missing Japanese or Korean glyph panics (including the shortcut-editor failures); one test expected upstream promotional links intentionally removed in ScenePath. Those panics may mask additional failures; fixes require a fresh audit.

A real Noto Sans CJK JP Regular font is now bundled with its OFL license for offline fallback. It provides Japanese, Korean and Chinese glyph coverage, but Japanese Han forms are not a substitute for locale-specific faces. Source code attempts to prefer regional craft/system faces; rendering, startup cost, packaging and all locale forms remain to be verified. A compact Tools overflow menu, explicit Libraries-unavailable message, and updated ScenePath link regression test were also added. Libraries is **not implemented**. New Rust tests and these changes are **unverified** until their runs complete. The [targeted Tools run 46258549010](https://github.com/Tervixa-corp/ScenePath/actions/runs/46258549010) and [follow-up audit 46258814504](https://github.com/Tervixa-corp/ScenePath/actions/runs/46258814504) were in progress when this section was first written. The latter was cancelled in favor of [audit 46258986673](https://github.com/Tervixa-corp/ScenePath/actions/runs/46258986673), which tests the updated link and Libraries tests at commit `76919f6`; its result was pending.

Current local checks: `python3 -m unittest discover -s tests -v` passed six static tests; a third-party `@scalar/rust-fmt` parser accepted the changed Rust sources. Neither is a Rust compilation, GUI verification, or evidence of production readiness. The static UI test inventory now contains 874 declarations, eight ignored; it is not an execution result.

## Subsequent results and integration blocker

[Follow-up headless UI audit 46258986673](https://github.com/Tervixa-corp/ScenePath/actions/runs/46258986673) at `76919f6` completed successfully (**866 passed, zero failed, eight ignored**; [summary](https://github.com/Tervixa-corp/ScenePath/actions/runs/46263800505)), and [Tools/CJK run 46259024195](https://github.com/Tervixa-corp/ScenePath/actions/runs/46259024195) at `b726691` completed successfully. The latter reports 11 Tools tests passed and ran the focused CJK checks. These are headless tests, not real desktop, accessibility, installation or release verification. The [earlier UI failure](https://github.com/Tervixa-corp/ScenePath/actions/runs/46253581956) and the phone export failure remain historical facts; the updated UI tests do not resolve the latter.

Meanwhile [PR #2](https://github.com/Tervixa-corp/ScenePath/pull/2) was merged into `main` at `a642262`. It independently imports and alters a different FilmCraft snapshot, renames the applications, vendors many dependencies and introduces a separate Windows packaging workflow. Its [Windows CI job](https://github.com/Tervixa-corp/ScenePath/actions/runs/46246624604) was marked successful; the step named for end-to-end verification checks saved project content, exported file existence and sizes plus a CLI probe, not a user-driven GUI or independent pixel/audio oracle. The workflow invokes `packaging/windows/package.ps1`, which runs a silent install, checks installed files and CLI, invokes the uninstaller and checks its exit code; it then forcibly removes the test folder. This is useful automated coverage but does not verify interactive GUI use, clean uninstall or upgrades. The results do not prove parity, codec correctness, network privacy or release readiness.

A non-mutating `git merge-tree --write-tree HEAD origin/main` reported **142 conflicts**, mostly add/add because the two branches independently imported the editor from a nearly empty common base. Main uses different app names, dependency paths, assets and packaging; resolving by taking one side wholesale risks discarding real work or licensing/branding changes. Merge requires a careful per-file reconciliation, regenerated lockfile and fresh native/media/UI/installer checks on the combined result. The user selected `arena/9004c8e3-scenepath` for deletion only after the work is safely merged; it remains intact.

The targeted phone workflow now has opt-in diagnostics that preserve only generated synthetic source/export samples as short-lived CI artifacts and report RGB/color metadata without changing the failing assertion. This is instrumentation, **not a fix**; [run 46263798315](https://github.com/Tervixa-corp/ScenePath/actions/runs/46263798315) still needs to complete and its artifacts must be examined. Ten local Python static checks passed.

## Color-oracle diagnosis and candidate reconciliation

[Phone diagnostics run 46263798315](https://github.com/Tervixa-corp/ScenePath/actions/runs/46263798315) still failed at the same gray-frame assertion. [Independent analysis 46266252826](https://github.com/Tervixa-corp/ScenePath/actions/runs/46266252826) found that frame 20's decoded RGB mean absolute difference was **1.618** and matched-frame BT.709 luma difference was **1.681**, while FFmpeg's direct gray outputs differed by **19.036**. The source is untagged and the export is tagged BT.709; source gray matches BT.601 luma while output gray matches BT.709 luma. This identifies a concrete inconsistency in the gray comparison at that sample, not a general guarantee of color fidelity or export correctness.

The phone workflow oracle in both CLI test trees now decodes RGB and applies the same BT.709 luma weights to source and export. Its existing pixel threshold and subsequent timing/audio/title assertions are unchanged. The revised workflow has **not yet been executed**, so other failures may remain.

A candidate integration with `main` was prepared using the FilmCraft source as a comparison baseline and individual handling of overlapping files. It retains the separate ScenePath and FilmCraft application packages and both installer approaches pending unification. Local checks passed ten Python tests, parsed the modified Rust files with a third-party formatter, and parsed workspace manifests using an unverified third-party Rust distribution and `cargo metadata --no-deps --offline`. None of those checks compile the app. The combined lockfile, native builds, UI/media tests, actual installer, privacy and licensing still need validation before merge or release.

The candidate integration's combined workspace lockfile was resolved by [GitHub Actions run 46266572567](https://github.com/Tervixa-corp/ScenePath/actions/runs/46266572567) using `cargo metadata --format-version 1`; its returned Git blob was verified by SHA-1 before copying into the branch. Resolution is not a build or test. The one-off write-capable workflow job was removed after retrieving the blob.

## Integrated test results

[Tools/CJK regression run 46266747572](https://github.com/Tervixa-corp/ScenePath/actions/runs/46266747572), commit `3f72006`, passed the Tools and bundled CJK checks. [Phone export regression 46267661545](https://github.com/Tervixa-corp/ScenePath/actions/runs/46267661545), commit `9d3b3d4`, passed the synthetic VFR/H.264 workflow with the revised common-luma oracle and unchanged threshold, including its subsequent title, audio and sync checks. It is one synthetic fixture, not proof of general media correctness.

The integrated [headless UI audit 46266744891](https://github.com/Tervixa-corp/ScenePath/actions/runs/46266744891) on `3f72006` failed with **865 passed, one failed, eight ignored**. The failing export-selection dialog test expected `.fcproj`, while the integrated dialog defaults to `.spproj`. The test now checks the `.spproj` default and additionally opens the saved selection and checks that its selected clip survives; this revision has not yet been verified by the fresh audit. The preceding phone run failed earlier because it expected the old MCP server name; a later run passed after aligning the expectation.

The latest integration retains duplicate app/CLI packages and has not passed comprehensive CI or real desktop acceptance. A prior Windows job failed its newly strict layering/attribution step; missing layer assignments were added and the [next run](https://github.com/Tervixa-corp/ScenePath/actions/runs/46268159508) passed that step but was cancelled during build when a newer revision was pushed. Packaging and installation of the combined commit therefore remain unverified. Eleven Python static checks pass locally.
