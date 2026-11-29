//! ScenePath wordmark, drawn as text instead of embedding upstream trademark artwork.

/// Draw the ScenePath wordmark and return its bounds.
pub fn paint_wordmark(ui: &egui::Ui, left_center: egui::Pos2, height: f32, dark: bool) -> Option<egui::Rect> {
    let color = if dark { egui::Color32::from_rgb(220, 235, 233) } else { egui::Color32::from_rgb(28, 46, 46) };
    Some(ui.painter().text(left_center, egui::Align2::LEFT_CENTER, "TERVIXA FORGE", egui::FontId::proportional(height), color))
}
