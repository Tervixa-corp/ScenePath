# Reliability implementation and acceptance — 2026-11-30

This is an implementation/evidence ledger, not a declaration of perfect behavior.
The earlier [comparison audit](AUDIT-2026-11-30.md) records the pre-fix findings.

## Implemented

### Deterministic queued-frame fixture

- Production `FrameServer::new(..., 0)` still starts at least one worker.
- A separate, documented `pending_for_testing` constructor shares initialization but creates no native workers. No scheduler, sleep duration or machine speed determines whether its queue stays pending.
- The existing regression retains both original assertions: there must be queued frames, and the UI must become idle rather than poll. It also verifies pending frames remain after the idle check.
- UI CI repeats the exact regression ten times before running the entire integration suite. No test was ignored, deleted or relaxed.
- This is a fixture repair, not a claim that a production playback defect was reproduced.

### Windows output identity

- Unix device/inode checking is preserved.
- Windows now compares safe `same-file` handles (volume/file index) and fails closed when identity cannot be established, replacing the unchecked `true` fallback on Windows.
- Existing streamed and reserved-output displacement regressions now also run on Windows. The reserved-output test renames the still-open reservation before creating its replacement, allowing meaningful Windows testing without delete-pending ambiguity.
- `same-file` 1.0.6 was already pinned transitively. It is now a direct Windows-only dependency; its MIT notice is retained and packaged. No new unsafe block or L3-to-platform layer inversion was introduced.
- This detects displacement at verification time; it is not an OS lock or a complete transactional-export guarantee. Other non-Unix/non-Windows targets retain their historical fallback.

### Windows verification pipeline

- CI installs a pinned FFmpeg 9.1 external executable archive from its GitHub release URL and checks its SHA-256 before extraction. The release API digest was inspected during implementation.
- Both FFmpeg and ffprobe must exist and pass executable version checks. The install updates both the current PowerShell PATH and subsequent Actions steps through `GITHUB_PATH`.
- Installation no longer depends on an unpinned Chocolatey FFmpeg package or stale command shims.
- Provisioning now occurs before the expensive app build. A provisioning failure still fails the workflow; media checks are not skipped as successful.
- External executables stay under `RUNNER_TEMP`, outside the packaging stage. They are test oracles, not linked/bundled ScenePath dependencies.
- The prior failed run's underlying installer error could not be retrieved locally because its log-download host was blocked. The replacement provisioning step has independently passed in the new Windows run; this does not retroactively diagnose that older failure.

### One shipping installer and real project preservation

- All three Windows workflows now call `packaging/windows/package.ps1`, using the same NSIS recipe, per-user path and registry identity. The competing Inno recipe was removed.
- Historical Inno installs are detected by NSIS and installation is refused with a backup/uninstall explanation, including silent mode. No untested cross-installer migration is attempted.
- The packaging smoke test silently installs into an isolated directory, executes the installed CLI, creates a real demo project with a new bin, hashes it, reinstalls, checks its hash and reopens it with the installed CLI.
- Uninstall must preserve that project byte-for-byte and remove application files. Cleanup does not recursively conceal leftover application files before checking them.
- These are isolated same-version lifecycle checks, not interactive install or cross-version upgrade certification.

### One implementation behind compatibility executable names

- `apps/filmcraft` and `apps/filmcraft-cli` retain their package/executable names for compatibility, but their manifests compile the canonical ScenePath source files. The desktop compatibility package also uses the canonical build script.
- Removed duplicate legacy implementations, rather than deleting canonical editing functionality or maintaining two divergent trees.
- Legacy CLI tests still launch the legacy executable name; identity assertions now expect the canonical ScenePath branding. Behavior assertions remain intact.
- Native CI compiles the compatibility desktop and exercises compatibility CLI cases.
- Corrected the canonical nightly version response to ScenePath; upstream update behavior remains disabled.

### Broader automated validation

- Native Linux CI now includes the engine, render, color, audio DSP, captions, interchange and scopes library suites, in addition to editing foundations and independent media workflows.
- Added an explicit render-audit scope running committed CPU goldens and GPU-compositor comparisons with Mesa/software Vulkan. `FILMCRAFT_REQUIRE_GPU=1` makes missing adapters/device/float-target support fail instead of silently passing without comparisons.
- Software Vulkan exercises the GPU API/compositor path. It is **not** physical GPU/driver, monitor/HDR-output or interactive desktop acceptance.
- The full headless UI suite includes keyboard/focus cases, but a screen reader or physical keyboard has not been exercised in this environment.

## Evidence recorded so far

| Check | Result and revision |
|---|---|
| Local `python3 -m unittest discover -s tests -v` | 11 passed after the changes, including regenerated UI declaration locations and canonical-installer/compatibility safeguards. These are static/helper checks. |
| Local `git diff --check` | Passed. |
| Python TOML parsing | Workspace manifest/lockfile, compatibility app manifests and export manifest parsed. Not a Cargo build. |
| [CPU goldens/software Vulkan run 46418624151](https://github.com/Tervixa-corp/ScenePath/actions/runs/46418624151) | **Passed**, revision `4e493970dd53fbd52ad74e4b655162097c8a077e`. No golden blessing/update was used. |
| [Windows native run 46417622896](https://github.com/Tervixa-corp/ScenePath/actions/runs/46417622896) | Windows output identity/displacement test step **passed**, revision `8a4298bfb20efa475cc2289379ce90b1d563e893`; whole run was still executing when this observation was recorded. |
| [Primary Windows run 46418628883](https://github.com/Tervixa-corp/ScenePath/actions/runs/46418628883) | New checksum-verified media-oracle provisioning **passed**, revision `4e493970dd53fbd52ad74e4b655162097c8a077e`; the app/installer packaging step subsequently **passed**, including silent install, real project creation/reinstall/reopen and uninstall preservation; the whole workflow has now **passed**, including release unit tests, project/MP4/WAV checks, Windows output-safety tests, independent video/audio decode and installer/portable artifact uploads. |
| [UI run 46417617085](https://github.com/Tervixa-corp/ScenePath/actions/runs/46417617085) | **Passed** on `8a4298bfb20efa475cc2289379ce90b1d563e893`: ten consecutive focused runs, then **866 passed / 0 failed / 8 ignored** in the full suite. Summary independently surfaced through inspection run 46422005305. |
| [Consolidated native run 46419292278](https://github.com/Tervixa-corp/ScenePath/actions/runs/46419292278) | Started on `749e0d0dc727396b3e0eae529608874af3989bd4`; compatibility desktop compilation and 21 compatibility CLI cases **passed**. Expanded engine suite **failed**: 970 passed / 1 failed / 3 ignored; APV preset oracle returned no codec name. This failure is not hidden or waived. Windows job subsequently **passed**, including the canonical NSIS lifecycle check and artifact upload. The overall historical run remains failed because of the Linux APV oracle mismatch, resolved in Linux rerun 46423272716. |

Additional evidence:

- [Linux job in run 46417850885](https://github.com/Tervixa-corp/ScenePath/actions/runs/46417850885), revision `1c12286fe3ba17ecdd8739031d59925e3ecfd1cc`, **passed** desktop compilation, editing foundations, render/color/audio/captions/interchange/scopes libraries, output safety and independent media workflows. Its Windows job also **passed** the canonical NSIS build and lifecycle checks and uploaded `scenepath-windows-experimental-unsigned` (145,980,982 bytes). It did not yet include the full engine library suite.
- The expanded engine failure was diagnosed using completed-job annotations in run 46422638752: `export_tests::every_builtin_preset_exports_and_ffprobe_confirms`, `APV 422-10`, expected codec `apv`, observed null. Ubuntu 24.04's system oracle predates APV support; `docs/testing.md` already requires a recent FFmpeg for APV. No preset assertion was weakened or skipped.
- Added a versioned, checksum-pinned APV-capable Linux FFmpeg/ffprobe under `RUNNER_TEMP`, with a mandatory APV decoder capability check. [Linux rerun 46423272716](https://github.com/Tervixa-corp/ScenePath/actions/runs/46423272716) on `78e0410` **passed**, including provisioning, canonical/compatibility desktop compilation, compatibility CLI checks, editing foundations, full engine/render/color/audio/captions/interchange/scopes suites, output safety and independent real-media workflows. The APV assertion was kept and passed with the capable oracle.
- Successful Linux log inspection [46425511937](https://github.com/Tervixa-corp/ScenePath/actions/runs/46425511937) confirms: engine **971 passed / 0 failed / 3 ignored**; render **273 passed / 0 failed / 3 ignored**; audio DSP **161 passed / 2 ignored**; captions 17 passed; color 34 passed; interchange 58 passed; scopes 14 passed / 1 ignored; both selected output-safety cases passed; both selected independent media workflows passed. Ignored cases remain excluded evidence, not successes.
- Local `bash -n scripts/install-linux-media-oracles.sh` passed. A shell parse is not a binary download/capability test.
- Completed-job log inspection initially failed because hosted `gh` rejects ANSI-bearing raw logs by default. Explicit allowance plus sanitization fixed the inspection workflow; the successful diagnostic run did not change or repair application tests.

An intermediate dispatch on `da152d3` was rejected because `runner.temp` was used in a job-level environment expression. It was moved to a shell export, committed, pushed and the corrected render audit passed. Do not treat that rejected dispatch as successful validation.

Local Rust/Cargo, PowerShell, FFmpeg and an interactive desktop are unavailable in this resumed sandbox. Native evidence above comes from the stated Actions revisions, not an invented local run. Native application lint/format acceptance is not established by Python parsing or whitespace checks.

## Intentionally retained honest unsupported states

- Libraries continues to display its explicit unavailable explanation and points to local Project organization. This follows the requested option to keep the unavailable message instead of adding fake functionality.
- Unsupported sequence settings remain disabled/read-only with explanations. No ignored settings were made editable merely to resemble another editor.
- HEVC/AV1 remain capability-dependent. No unconditional format-support claim was added.

## Remaining work — not completed by this change

| Gate | Status / required evidence |
|---|---|
| Real Windows/Linux desktop workflow | **Not performed:** import owned camera/phone footage; preview with actual sound; seek/step/play; drag/move/trim/split/modifiers; undo/redo; save/reopen; relink; export and independent picture/audio checks. Record build, OS, GPU/driver, audio device, source hashes and observed results. |
| Recovery and adverse conditions | The full engine library suite passed on Linux; this adds automated evidence, but interactive recovery, device removal, full-disk/permission errors, export cancellation and long-session use still need fault-injection/manual acceptance on each target platform. |
| Interactive installation and upgrades | Silent same-version checks are automated. Clean interactive install, upgrade from supported older versions, downgrade policy and retained settings remain unverified. Historical Inno migration is explicitly refused rather than guessed. |
| Accessibility | Full UI harness passed (866 cases, 8 ignored); physical keyboard traversal, screen-reader announcements, contrast and all custom surfaces still need an assistive-technology audit. |
| Physical GPU and A/V fidelity | Software Vulkan comparisons passed. Real adapters, HDR displays, audio-device changes, lip sync, long projects and preview/export consistency need hardware/media matrices. |
| Broader camera corpus | No large or third-party media was added. Collect legally usable, hashed fixtures for VFR, 10-bit/4:2:2, rotation, multiple streams, corrupt media, long/Unicode paths and fractional rates. |
| Local asset/preset Libraries | Not implemented; explicit unavailable state retained. |
| Deeper delivery/interchange and plugin hosting | Not implemented in this reliability change. Requires designed contracts, round-trip/host tests and licensing review. |
| Optional AI/automation expansion | Deferred; current optional/consent boundaries must not become compulsory cloud dependencies. |
| Product/release approval | No release published. Owner-selected product license, naming clearance and full dependency/model/codec review remain separate decisions. |

**Completion rule:** pending CI is not a pass; code present is not runtime verification; software-rendered or headless acceptance is not real-device acceptance. This change closes concrete implementation gaps and expands evidence, but cannot honestly close every item in the long-term roadmap or certify the whole editor as perfect.

## Follow-up recheck

Rechecked after the primary Windows workflow completed: run **46418628883 is fully successful**.
The prior pending-Windows gate is therefore closed for its pinned revision `4e49397`.
Windows job 141849977232 in run 46419292278 also succeeded at revision `749e0d0`.
Local Python checks were rerun: 11 passed; `git diff --check` passed. Working tree was clean
before this evidence update. No new interactive GUI or hardware tests were performed.

These results span the explicitly recorded revisions; they are not a claim that one full
cross-platform matrix ran on the latest documentation commit. The inspected FilmCraft reference
remains `431d5df1`; no fresh FilmCraft build or installed Premiere session was performed.
The remaining-work table still applies: automated success is not whole-product perfection.
