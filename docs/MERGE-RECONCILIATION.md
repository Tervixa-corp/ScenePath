# Reconciliation of the two ScenePath imports

This is an integration checklist, not a merge or release approval. On 2026-11-29,
`main` at `a6422621bbdc4db6dcd6ca9622eca6a96df34166` contains merged PR #2;
PR #1's branch independently imported FilmCraft from the same nearly empty ScenePath
ancestor. `git merge-tree --write-tree HEAD origin/main` reported **142 conflicts**.
No merge was performed by this analysis.

## Mechanical triage

For diagnosis only, each conflicted path was compared with the corresponding file in
FilmCraft revision `99073f6e407140f9da3850a7d376de7d44d14a18`. A scratch
`git merge-file` returned no textual conflict for 125 paths, reported overlapping
changes for 11, and had no upstream baseline for six newly created icon files/sidecars.
This revision is a *candidate* common source, not proof of the other branch's exact
origin. A conflict-free textual result is **not** proof of semantic correctness; in
particular, never accept a mechanically merged `Cargo.lock` as validated. None of
these scratch results were applied to the branch.

The overlapping files were:

- `ATTRIBUTION.md`, `README.md`, `crates/engine/src/autosave.rs`;
- `crates/ui-egui/src/brand.rs`, `header.rs`, `menus.rs`, `os_window.rs`,
  `panels/dialogs.rs`, `panels/import_mode.rs`, `panels/keyboard.rs`, `updates_ui.rs`.

The six no-baseline files are the 256px and 512px Linux ScenePath icon PNGs and
sidecars plus `assets/app-icon/scenepath.png` and its sidecar. Neither version's
presence resolves the owner’s undecided product artwork licence.

## Reconciliation gates

1. Determine which application packages and executable names are authoritative:
   `main` uses `apps/scenepath` and `apps/scenepath-cli`, while PR #1 uses
   `apps/filmcraft` and `apps/filmcraft-cli`. Avoid shipping duplicate entry points,
   mismatched desktop/installer paths, update mechanisms, or changed project formats
   accidentally. Preserve the new and inherited notices and product-license caveat.
2. Reconcile `Cargo.toml` dependency revisions and main's vendored craft-libs against
   the pinned FilmCraft snapshot and its existing build/test features. Check vendored
   dependency provenance and licence obligations. Regenerate, do not hand-wave, the
   lockfile; check that all enabled package and feature combinations build.
3. Resolve the overlapping code, translation catalogs, UI behavior, icons and
   attribution individually. Preserve the offline/privacy requirements and the tested
   Tools overflow and bundled CJK fallback. Inspect the automatically clean results too.
4. Unify the two Windows packaging/CI approaches. Verify the actual installer on a
   clean Windows machine including install, launch, upgrade, uninstall, retained user
   projects, offline operation, and unsigned warnings. A successful build/upload job
   alone is not an installer-lifecycle test.
5. Rerun the headless UI suite, core/editor/media tests, and Windows/Linux builds on
   the combined commit. Diagnose the existing phone VFR/H.264 pixel mismatch without
   weakening its assertion. Complete real GUI, audio, GPU, accessibility, save/recovery
   and privacy/network testing and the open legal decisions before treating the editor
   as finished or release-ready.

The user selected `arena/9004c8e3-scenepath` for deletion after safe integration; it is
not deleted while PR #1 remains conflicted and unfinished.

## Candidate merge in progress

The branch now contains a candidate merge with the main snapshot above. Conflicting source files were resolved using the candidate upstream baseline, with manual resolution of the overlapping product identity, UI links, update policy, data paths and attribution. Main's current app icons and their existing sidecars were retained; the owner must still review product-artwork licensing. Both application package families and both packaging approaches remain and must be unified deliberately rather than silently removing one. A regenerated lockfile and validation of the integrated result are still required. The 125 mechanically clean merges were not independently behavior-verified.
