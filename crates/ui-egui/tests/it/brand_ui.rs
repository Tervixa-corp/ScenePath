//! Headless UI test of the original ScenePath brand drawing on Home: the mark and wordmark are
//! painted into the Community row, and must neither fail to draw nor move the registered import
//! cards or the link buttons they sit above.

use crate::support::{Drive, Launch, driver};
use filmcraft_ui_egui::state::Mode;

driver!(Driver);

impl Driver {
    /// Open the demo project, then show Home (Import mode) as the header's Home button does.
    fn home() -> Self {
        let mut d = Self::demo();
        // The header's Home button and File ▸ Home both only set the mode.
        d.app().ui.mode = Mode::Import;
        d.frames(3);
        d
    }

    /// Everything Home registers, by automation id, as (id, x, y, w, h).
    fn home_elements(&mut self) -> Vec<(String, [f32; 4])> {
        self.app().auto.query("import.").into_iter().map(|e| (e.id.clone(), e.rect)).collect()
    }
}

#[test]
fn home_draws_the_brand_and_keeps_its_links_reachable() {
    let mut d = Driver::home();
    let els = d.home_elements();
    assert!(!els.is_empty(), "Home registered no import elements");
    assert!(d.app().ui_error.is_none(), "{:?}", d.app().ui_error);

    // The four source cards, each a clickable target of a usable size.
    for cmd in ["file.import", "file.importDemoFootage", "file.openDemoProject", "file.newBarsAndTone"] {
        let id = format!("import.{cmd}");
        let (_, rect) = els.iter().find(|(i, _)| *i == id).unwrap_or_else(|| panic!("{id} not registered"));
        assert!(rect[2] > 100.0 && rect[3] > 50.0, "{id} is too small to click: {rect:?}");
    }
    // The Community links follow the brand row, so they must sit below the cards. Their ids
    // (`import.link.<id>`) drop the `help.` prefix of the link command.
    let links: Vec<(String, [f32; 4])> = els.iter().filter(|(i, _)| i.starts_with("import.link.")).cloned().collect();
    assert!(!links.is_empty(), "Community links were not registered; got {:?}", els.iter().map(|(i, _)| i.clone()).collect::<Vec<_>>());
    let cards_bottom = els.iter().filter(|(i, _)| i.starts_with("import.file.")).map(|(_, r)| r[1] + r[3]).fold(0.0_f32, f32::max);
    for (id, r) in links {
        assert!(r[1] >= cards_bottom, "{id} overlaps the source cards: {}", r[1]);
        assert!(r[2] > 30.0 && r[3] > 20.0, "{id} is too small: {r:?}");
    }
}
