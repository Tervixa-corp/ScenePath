//! The ScenePath wordmark and brand mark, drawn in code.
//!
//! Nothing here embeds or reproduces another product's artwork. The mark is an original
//! idea for ScenePath: a "path" of three frames (a cut, a move, a cut) threaded by a bright
//! stroke — the editing gesture the product is named for. The wordmark is set in the app's own
//! UI face so it inherits the user's language, DPI and appearance settings, and so no font or
//! logo file has to be redistributed.
//!
//! Colours come from [`Tokens`](crate::theme::Tokens) where an application palette exists, so the
//! mark follows the theme; the fallback constants match the ScenePath accent used at startup.

use egui::{Color32, FontId, Painter, Pos2, Rect, Stroke, StrokeKind, vec2};

/// The scene-path accent: a cool teal that stays legible on the neutral editing greys.
pub const ACCENT: Color32 = Color32::from_rgb(94, 214, 198);

/// The darker half of the mark, for use on light surfaces.
pub const ACCENT_DARK: Color32 = Color32::from_rgb(20, 122, 112);

/// Wordmark ink on dark surfaces.
pub const INK_DARK: Color32 = Color32::from_rgb(232, 240, 238);

/// Wordmark ink on light surfaces.
pub const INK_LIGHT: Color32 = Color32::from_rgb(26, 40, 38);

/// The text of the primary wordmark: product name only. "Tervixa" is drawn in the dimmer ink by
/// [`paint_wordmark`] so the product reads as ScenePath first and the family second.
pub const WORDMARK: &str = "ScenePath";

/// The family prefix drawn ahead of [`WORDMARK`] in the dimmer ink.
pub const FAMILY: &str = "Tervixa";

/// The drawing grid the mark is designed on, so the same shape scales from a 14 pt toolbar glyph
/// to a 96 pt splash tile without a separate asset per size.
const GRID: f32 = 16.0;

/// Paint the original ScenePath mark inside `rect`, keeping its aspect ratio (1:1) and centring it.
///
/// The mark is three frame outlines on a diagonal — frames on a path — with a stroke running
/// through them and a filled node on the last frame. It stays readable down to about 12 pt.
pub fn paint_mark(painter: &Painter, rect: Rect, accent: Color32) {
    if !rect.is_positive() {
        return;
    }
    let side = rect.width().min(rect.height());
    if side < 2.0 {
        return;
    }
    let s = rect.center() - vec2(side / 2.0, side / 2.0);
    let scale = side / GRID;
    let at = |x: f32, y: f32| s + vec2(x, y) * scale;
    let r = |x: f32, y: f32, w: f32, h: f32| Rect::from_min_max(at(x, y), at(x + w, y + h));

    // A dimmer copy of the accent for the two trailing frames, so the path reads front-to-back.
    let back = Color32::from_rgba_premultiplied(accent.r() / 2, accent.g() / 2, accent.b() / 2, accent.a());
    let hair = (1.0 * scale).max(1.0);

    // The path: a rising stroke from the lower left to the upper right, behind the frames.
    let path = vec![at(1.0, 14.0), at(5.0, 10.0), at(9.0, 6.0), at(14.5, 2.5)];
    painter.add(egui::epaint::PathShape::line(path, Stroke::new(hair, back)));

    // Two trailing frames (dim), then the leading frame (accent).
    for (x, y) in [(1.5, 9.0), (6.0, 5.0)] {
        painter.rect_stroke(r(x, y, 5.0, 5.0), 1.0 * scale, Stroke::new(hair, back), StrokeKind::Middle);
    }
    let lead = r(9.5, 1.5, 5.0, 5.0);
    painter.rect_filled(lead, 1.0 * scale, accent);

    // The playhead node where the path leaves the leading frame: the moment being edited.
    painter.circle_filled(at(12.0, 4.0), 1.6 * scale, Color32::from_rgb(16, 24, 24));
    painter.circle_stroke(at(12.0, 4.0), 1.6 * scale, Stroke::new(hair, accent));
}

/// Paint the ScenePath wordmark with its left edge at `left_center` and return its bounds.
///
/// `height` is the cap height in points; the returned rect is the whole wordmark, including the
/// dimmer "Tervixa" family prefix, so callers can place something after it without measuring the
/// text themselves. Returns `None` only when the height is too small to draw.
pub fn paint_wordmark(ui: &egui::Ui, left_center: Pos2, height: f32, dark: bool) -> Option<Rect> {
    if height < 4.0 {
        return None;
    }
    let painter = ui.painter();
    let ink = if dark { INK_DARK } else { INK_LIGHT };
    let family = if dark { Color32::from_rgb(150, 168, 164) } else { Color32::from_rgb(96, 112, 108) };
    let accent = if dark { ACCENT } else { ACCENT_DARK };

    // The mark sits to the left of the words at 1.25 × the cap height.
    let mark_side = height * 1.25;
    let mark_rect = Rect::from_center_size(left_center + vec2(mark_side / 2.0, 0.0), vec2(mark_side, mark_side));
    paint_mark(painter, mark_rect, accent);

    let mut x = mark_rect.max.x + height * 0.5;
    // Family prefix, dimmer and slightly smaller.
    let fam_galley = painter.layout_no_wrap(FAMILY.to_string(), FontId::proportional(height * 0.78), family);
    let fam_y = left_center.y - fam_galley.size().y / 2.0 + height * 0.08;
    painter.galley(Pos2::new(x, fam_y), fam_galley.clone(), family);
    x += fam_galley.size().x + height * 0.28;

    // Product name, at full height and in the main ink.
    let name_galley = painter.layout_no_wrap(WORDMARK.to_string(), FontId::proportional(height), ink);
    let name_y = left_center.y - name_galley.size().y / 2.0;
    painter.galley(Pos2::new(x, name_y), name_galley.clone(), ink);
    x += name_galley.size().x;

    Some(Rect::from_min_max(mark_rect.min, Pos2::new(x, mark_rect.max.y)))
}

/// The width the wordmark occupies at `height`, without painting it. Used to lay out rows that
/// must reserve space (the Home panel footer, the About dialog header).
pub fn wordmark_width(painter: &Painter, height: f32) -> f32 {
    if height < 4.0 {
        return 0.0;
    }
    let fam = painter.layout_no_wrap(FAMILY.to_string(), FontId::proportional(height * 0.78), INK_DARK);
    let name = painter.layout_no_wrap(WORDMARK.to_string(), FontId::proportional(height), INK_DARK);
    height * 1.25 + height * 0.5 + fam.size().x + height * 0.28 + name.size().x
}

/// Paint the product tile used at startup and on the Home panel: the mark on a rounded accent
/// tile, with the tagline beneath when there is room.
pub fn paint_tile(painter: &Painter, rect: Rect, dark: bool, tagline: Option<&str>) {
    if !rect.is_positive() {
        return;
    }
    let side = rect.width().min(rect.height());
    if side < 8.0 {
        return;
    }
    let tile = Rect::from_center_size(rect.center() - vec2(0.0, side * 0.12), vec2(side, side));
    let bg = if dark { Color32::from_rgb(18, 30, 30) } else { Color32::from_rgb(240, 248, 246) };
    painter.rect_filled(tile, side * 0.22, bg);
    painter.rect_stroke(tile, side * 0.22, Stroke::new(1.0, Color32::from_rgb(44, 66, 62)), StrokeKind::Inside);
    paint_mark(painter, tile.shrink(side * 0.2), if dark { ACCENT } else { ACCENT_DARK });
    if let Some(text) = tagline {
        let ink = if dark { Color32::from_rgb(168, 186, 182) } else { Color32::from_rgb(90, 108, 104) };
        let galley = painter.layout(text.to_string(), FontId::proportional(side * 0.085), ink, side * 1.6);
        let pos = Pos2::new(tile.center().x - galley.size().x / 2.0, tile.max.y + side * 0.1);
        painter.galley(pos, galley, ink);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The wordmark must claim room on the row for the mark *and* both words; a regression that
    /// measured only the product name would overlap whatever is drawn after it.
    #[test]
    fn wordmark_bounds_cover_the_mark_and_both_words() {
        let ctx = egui::Context::default();
        let mut painted: Option<Rect> = None;
        let _ = ctx.run_ui(egui::RawInput::default(), |ui| {
            painted = paint_wordmark(ui, egui::pos2(40.0, 60.0), 20.0, true);
        });
        let r = painted.expect("a 20 pt wordmark draws");
        // The bounds must include the mark and both words, which is what a caller reserves.
        let mark_side = 25.0;
        let words = r.width() - mark_side;
        assert!(words > 40.0, "both words are inside the bounds: {words}");
        assert!(r.width() > 20.0 * 1.25, "wider than the mark alone: {}", r.width());
        assert!(r.left() <= 40.0, "starts at the requested left edge");
        assert_eq!(r.height(), 25.0, "the square mark sets the height");
    }

    /// The mark has to survive being drawn tiny (a 14 pt toolbar slot) without panicking on a
    /// degenerate rect, because the header can be squeezed on a small laptop screen.
    #[test]
    fn the_mark_tolerates_tiny_and_empty_rects() {
        let ctx = egui::Context::default();
        let _ = ctx.run_ui(egui::RawInput::default(), |ui| {
            paint_mark(ui.painter(), Rect::from_min_size(Pos2::ZERO, vec2(1.0, 1.0)), ACCENT);
            paint_mark(ui.painter(), Rect::NOTHING, ACCENT);
            paint_tile(ui.painter(), Rect::from_min_size(Pos2::ZERO, vec2(4.0, 4.0)), true, Some("x"));
        });
        assert!(paint_wordmark_for_test(2.0).is_none(), "too small to draw");
    }

    fn paint_wordmark_for_test(height: f32) -> Option<Rect> {
        let ctx = egui::Context::default();
        let mut out = None;
        let _ = ctx.run_ui(egui::RawInput::default(), |ui| {
            out = paint_wordmark(ui, Pos2::ZERO, height, false);
        });
        out
    }
}
