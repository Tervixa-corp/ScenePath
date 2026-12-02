# Project-local asset collections (SP-005)

The Libraries panel now groups existing project items into named local collections.
Select assets in Project, enter a collection name in Libraries and choose Add selected
project items. Selecting a member changes Project selection; Remove from collection
removes only membership, never the item or its source file. Undo/redo applies to
membership edits. Removing the last member removes the empty collection.

`library.list`, `library.add` and `library.remove` are the same engine entry points
used by the UI and headless automation. Mutations accept a collection name and an
optional `items` array; omitted items use Project selection. Explicit malformed
or nonexistent IDs reject the entire batch before mutation. Duplicate additions
are no-ops and do not create undo entries.

Membership is a JSON string set under the existing `ScenePath Local Collections`
item metadata key, not an unversioned Project field. This travels through the
existing project format and older readers' metadata maps without schema changes.
Internal membership is excluded from Project panel column suggestions. Damaged
metadata is reported and preserved, never silently reset by adding another asset.
Names and operation sizes are bounded. Source files are never copied or modified.

This is **not cloud sync**, a shared multi-user asset service, a cross-project
package manager or a way to embed external media. Original source paths must
remain accessible. The GUI explains these limitations rather than claiming parity
with those services. SP-005 is partially addressed, not fully closed.

## Accessibility and naming

Standard text entry, buttons, selectable rows and scrolling use the app's theme
and egui accessibility nodes; controls also register automation IDs. No custom
painted interactive controls or new colours. Translated English source strings
are used; missing locale entries fall back to English. Native assistive-tech
acceptance is still pending. No proprietary app was operated or copied.
“Local collections” describes grouping project references, not a vendor-branded
service. No new third-party code, assets, fixtures or dependency was added.

## Regression scope

Engine tests cover real `.fcproj` encoding/decoding, undo/redo, removal without
asset loss, selection defaults, idempotence and atomic malformed-batch rejection.
UI tests preserve the unsupported-cloud explanation and exercise member selection,
removal and undo. Hosted Linux/engine and full UI validation must pass before
claiming this integrated revision validated.
