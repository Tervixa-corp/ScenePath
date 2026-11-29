//! Headless tests for ScenePath's deliberate removal of upstream promotional links. The upstream
//! FilmCraft help remains explicitly labeled and only opens when requested by the user.

use crate::support::{Drive, Launch, builder, demo_session, driver, save_snapshot, with_snapshots};
use filmcraft_ui_egui::links;
use serde_json::json;

driver!(Driver);

impl Driver {
    fn demo() -> Self {
        Self::open(demo_session(), with_snapshots(builder()))
    }
    fn snapshot(&mut self, name: &str) {
        save_snapshot(self, 2, &format!("links-{name}.png"));
    }
}

#[test]
fn upstream_promotional_links_are_not_presented_as_scenepath_links() {
    let mut d = Driver::demo();
    let menu = d.ok("ui.menu.list", json!({}));
    let text = menu.to_string();
    for (id, _, _) in links::ALL {
        assert!(!text.contains(id), "upstream promotional command {id} must not appear in the menu");
    }
    assert!(text.contains("help.filmcraftHelp"), "the explicitly labeled upstream help remains available");
    assert!(text.contains("FilmCraft upstream help (online)"), "users must know that help is upstream and online");
    assert!(d.ids("header.discord").is_empty(), "no upstream Discord button in the header");
    d.snapshot("header");

    d.ok("engine.execute", json!({"command": "app.about", "params": {}}));
    d.frames(3);
    let about = d.ids("about.");
    for id in ["about.discord", "about.website", "about.appPage", "about.github", "about.reportIssue"] {
        assert!(!about.iter().any(|a| a == id), "upstream link {id} in About: {about:?}");
    }
    d.snapshot("about");
    d.ok("ui.key", json!({"key": "Escape"}));
    d.frames(3);
    assert!(d.ids("about.").is_empty(), "Escape closes About");

    d.ok("engine.execute", json!({"command": "mode.import", "params": {}}));
    d.frames(3);
    assert!(d.ids("import.link.").is_empty(), "Home does not advertise upstream community links as ScenePath links");
    d.snapshot("home");
}
