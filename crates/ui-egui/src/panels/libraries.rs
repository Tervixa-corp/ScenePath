//! Project-local collections, not a cloud asset service. All mutations are engine commands.

use egui::{Rect, vec2};
use serde_json::json;

use crate::FilmcraftApp;

pub fn show(app: &mut FilmcraftApp, ui: &mut egui::Ui, rect: Rect) {
    let mut child = ui.new_child(egui::UiBuilder::new().max_rect(rect.shrink2(vec2(app.tokens.gap, app.tokens.gap))));
    let ui = &mut child;
    let label = tl!("Local collections reference assets in this project. Cloud libraries and cross-project packages are not available.");
    let r = ui.label(label);
    app.auto.add_response("libraries.scope", &r, label);
    let key = egui::Id::new("local-library-name");
    let mut name = ui.data(|d| d.get_temp::<String>(key)).unwrap_or_default();
    let edit = ui.add(egui::TextEdit::singleline(&mut name).hint_text(tl!("Collection name")).char_limit(128));
    app.auto.add_response("libraries.name", &edit, tl!("Collection name"));
    ui.data_mut(|d| d.insert_temp(key, name.clone()));
    let add = ui.add_enabled(!name.trim().is_empty() && !app.session.state.project_selection.is_empty(), egui::Button::new(tl!("Add selected project items")));
    app.auto.add_response("libraries.add", &add, tl!("Add selected project items"));
    if add.clicked() {
        if let Err(e) = app.session.execute("library.add", json!({"collection": name})) {
            app.ui.status = e.to_string();
        }
    }
    let catalog = filmcraft_engine::libraries::catalog(&app.session.project);
    if !catalog["errors"].as_array().is_none_or(Vec::is_empty) {
        let label = tl!("Some collection metadata is invalid. It has been preserved; inspect library.list for details.");
        let r = ui.label(label);
        app.auto.add_response("libraries.error", &r, label);
    }
    if let Some(collections) = catalog["collections"].as_object() {
        if collections.is_empty() {
            let label = tl!("No local collections yet. Select assets in the Project panel, enter a collection name, and add them here.");
            let r = ui.label(label);
            app.auto.add_response("libraries.empty", &r, label);
        }
        egui::ScrollArea::vertical().show(ui, |ui| {
            for (n, members) in collections {
                ui.heading(n);
                if let Some(members) = members.as_array() {
                    for member in members {
                        let (Some(id), Some(label)) = (member["item"].as_u64(), member["name"].as_str()) else { continue };
                        ui.horizontal(|ui| {
                            let selected = app.session.state.project_selection.iter().any(|i| i.0 == id);
                            let r = ui.selectable_label(selected, label);
                            app.auto.add_response(&format!("libraries.item.{n}.{id}"), &r, label);
                            if r.clicked() {
                                if let Err(e) = app.session.execute("project.select", json!({"items": [id]})) {
                                    app.ui.status = e.to_string();
                                }
                            }
                            let r = ui.button(tl!("Remove from collection"));
                            app.auto.add_response(&format!("libraries.remove.{n}.{id}"), &r, tl!("Remove from collection"));
                            if r.clicked() {
                                if let Err(e) = app.session.execute("library.remove", json!({"collection": n, "items": [id]})) {
                                    app.ui.status = e.to_string();
                                }
                            }
                        });
                    }
                }
            }
        });
    }
}
