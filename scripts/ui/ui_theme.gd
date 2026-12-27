class_name HirayaUITheme
## Shared cozy anime-parchment UI theme builder for all 20 screens.

const COL_PARCHMENT := Color(0.984, 0.953, 0.878, 0.97) # #FBF3E0
const COL_PARCHMENT_DARK := Color(0.933, 0.875, 0.753, 0.98)
const COL_WOOD_BORDER := Color(0.486, 0.322, 0.204, 1.0) # #7C5234
const COL_INK := Color(0.227, 0.149, 0.094, 1.0) # #3A2618
const COL_LEAF := Color(0.310, 0.541, 0.357, 1.0) # #4F8A5B
const COL_LEAF_HOVER := Color(0.369, 0.631, 0.420, 1.0)
const COL_GOLD := Color(0.898, 0.663, 0.235, 1.0) # #E5A93C
const COL_CORAL := Color(0.82, 0.42, 0.36, 1.0)
const COL_OVERLAY_BG := Color(0.10, 0.08, 0.06, 0.60)

static func create_parchment_style(radius: int = 16, border: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COL_PARCHMENT
	sb.border_color = COL_WOOD_BORDER
	sb.set_border_width_all(border)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.12, 0.08, 0.04, 0.28)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb

static func create_button_style(base_col: Color = COL_LEAF, radius: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = base_col
	sb.border_color = base_col.darkened(0.28)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.18)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

static func style_panel(panel: PanelContainer, radius: int = 16) -> void:
	panel.add_theme_stylebox_override("panel", create_parchment_style(radius))

static func style_button(btn: Button, bg: Color = COL_LEAF, text_col: Color = Color.WHITE) -> void:
	btn.add_theme_stylebox_override("normal", create_button_style(bg))
	btn.add_theme_stylebox_override("hover", create_button_style(bg.lightened(0.10)))
	btn.add_theme_stylebox_override("pressed", create_button_style(bg.darkened(0.14)))
	btn.add_theme_stylebox_override("disabled", create_button_style(Color(0.65, 0.62, 0.58)))
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.custom_minimum_size = Vector2(max(btn.custom_minimum_size.x, 48), max(btn.custom_minimum_size.y, 44))

static func style_label(lbl: Label, size: int = 18, col: Color = COL_INK) -> void:
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", col)
