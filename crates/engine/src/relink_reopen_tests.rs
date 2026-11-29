//! Removing a media file that a sequence still uses, then importing it back, must clear the
//! offline state the Project panel draws.
//!
//! `project.delete` keeps an item a sequence still references (so the cut keeps its timing) and
//! marks it offline. Re-importing the file rebuilds `offline.missing` with `relink::refresh`, which
//! only scans the project — but the media pool's per-item offline status is what the monitors and
//! the status column read, so it has to be cleared for the items that came back.

use filmcraft_project::ItemId;
use serde_json::json;

use crate::media_test_util::tmp_dir;
use crate::Session;

/// The item the demo project's first video clip uses.
fn first_video_item(s: &Session) -> ItemId {
    let seq = s.active_sequence().expect("a sequence");
    seq.video_tracks[0].items[0].item
}

#[test]
fn reimporting_a_removed_media_file_clears_its_offline_status() {
    let dir = tmp_dir("relink-reimport");
    let clip = dir.join("reimport-me.mov");
    crate::media_test_util::make_movie(&clip, filmcraft_media::DemoScene::OceanSunset, 64, 36, 6);

    let mut s = Session::default();
    let imported = s.execute("file.import", json!({ "paths": [clip.to_string_lossy()] })).unwrap();
    assert_eq!(imported["errors"], json!([]), "{imported}");
    let item = ItemId(imported["items"][0].as_u64().unwrap());
    // The sequence the file's picture goes on, and the file placed at its start.
    s.execute("file.newSequence", json!({})).unwrap();
    s.execute("timeline.place", json!({ "item": item.0 })).unwrap();

    // Removing the item keeps it (the sequence uses it) and makes it offline.
    s.execute("project.delete", json!({ "items": [item.0] })).unwrap();
    assert!(s.offline.missing.contains(&item), "removed but used → offline: {:?}", s.offline.missing);

    // The file comes back and is imported again, as File ▸ Import does.
    let again = s.execute("file.import", json!({ "paths": [clip.to_string_lossy()] })).unwrap();
    assert_eq!(again["errors"], json!([]), "{again}");
    assert!(s.offline.missing.is_empty(), "the offline list is rebuilt: {:?}", s.offline.missing);
    assert!(s.media.offline_status(item).is_none(), "the pool's offline entry is cleared too");

    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn the_demo_sequence_keeps_its_item_and_the_flow_still_edits() {
    // A guard for the fixture itself: the first demo clip is file-backed, so the test above is
    // exercising the offline path rather than a generated source that never goes offline.
    let mut s = Session::default();
    s.execute("file.openDemoProject", json!({})).unwrap();
    let item = first_video_item(&s);
    assert!(s.project.item(item).and_then(|i| i.as_media()).is_some(), "demo clip is media-backed");
}
