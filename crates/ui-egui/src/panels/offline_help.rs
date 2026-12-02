//! Owned, embedded quick-start help; never opens a browser or reads a network resource.

use crate::{Dialog, FilmcraftApp};
use serde_json::{Value, json};

/// One source for visible help and the automation response, in the current language.
pub fn sections() -> Vec<Value> {
    vec![
        json!({"id": "project", "title": tl!("Start and save"), "text": tl!("Use File to create or open a project and import your own media. Save the project before editing. Project files reference source media; keep those files available when moving or reopening the project.")}),
        json!({"id": "edit", "title": tl!("Edit a sequence"), "text": tl!("Place imported clips on the timeline. Select clips before applying an edit. Use the Selection tool to arrange clips and the Razor tool to split them. Undo reverses supported edits. Save a separate project copy before experimenting.")}),
        json!({"id": "keys", "title": tl!("Keyboard and commands"), "text": tl!("Open Keyboard Shortcuts to inspect and change bindings for your active preset. Commands depend on the focused panel. Use the menus when a shortcut is unassigned. Escape closes this help window.")}),
        json!({"id": "audio", "title": tl!("Playback and audio"), "text": tl!("If playback is silent, stop and restart, check the selected audio output and operating-system volume, and inspect the audio meters. Keep your project saved. A moving playhead does not prove that an output device is producing sound.")}),
        json!({"id": "export", "title": tl!("Export and verify"), "text": tl!("Open Export and review format, range, dimensions and audio settings. Encoder availability depends on the platform and installed hardware. Export a short sample first and play the resulting file independently before relying on a full export.")}),
        json!({"id": "limits", "title": tl!("Limits and troubleshooting"), "text": tl!("Disabled controls and unavailable panels are not implemented features. This quick start is not a complete manual or a compatibility guarantee. Help also offers online documentation, log files and a system compatibility report. Those online links require a connection; this window does not.")}),
    ]
}

pub fn show(app: &mut FilmcraftApp, ui: &mut egui::Ui) {
    egui::ScrollArea::vertical().max_height(440.0).show(ui, |ui| {
        for section in sections() {
            if let (Some(id), Some(title), Some(text)) = (section["id"].as_str(), section["title"].as_str(), section["text"].as_str()) {
                ui.heading(title);
                let r = ui.label(text);
                app.auto.add(&format!("help.offline.{id}"), r.rect, text);
                ui.add_space(app.tokens.gap);
            }
        }
    });
    let close = ui.button(tl!("Close"));
    app.auto.add("help.offline.close", close.rect, tl!("Close"));
    if close.clicked() {
        app.dialog = None;
    }
    // Move real keyboard/accessibility focus into the window on first presentation.
    let focus = egui::Id::new("offline_help_focused");
    if !ui.data(|d| d.get_temp::<bool>(focus).unwrap_or(false)) {
        close.request_focus();
        ui.data_mut(|d| d.insert_temp(focus, true));
    }
}

pub fn open(app: &mut FilmcraftApp, ctx: &egui::Context) -> Value {
    ctx.data_mut(|d| d.remove::<bool>(egui::Id::new("offline_help_focused")));
    app.dialog = Some(Dialog::OfflineHelp);
    json!({"offline": true, "sections": sections()})
}
