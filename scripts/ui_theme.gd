class_name UITheme
extends RefCounted

const BG_DARK := Color("#0e131f")
const BG_PANEL := Color("#151c2c")
const BG_CARD := Color("#1d273d")
const BG_CARD_HOVER := Color("#273554")
const BORDER_SUBTLE := Color("#3b4c6e")
const ACCENT_BLUE := Color("#478cbf")
const ACCENT_CYAN := Color("#38bdf8")
const ACCENT_GREEN := Color("#34d399")
const ACCENT_GOLD := Color("#fbbf24")
const ACCENT_RED := Color("#f87171")
const ACCENT_PURPLE := Color("#a78bfa")
const TEXT_MAIN := Color("#f8fafc")
const TEXT_MUTED := Color("#cbd5e1")

const FONT_PATH := "res://assets/ui_pack/Font/Kenney Future Narrow.ttf"
const PANEL_BLUE_TEX := "res://assets/ui_pack/PNG/Blue/Default/button_rectangle_depth_border.png"
const PANEL_GREY_TEX := "res://assets/ui_pack/PNG/Grey/Default/button_rectangle_depth_border.png"

static func make_panel_style(bg: Color = BG_PANEL, border: Color = BORDER_SUBTLE, radius: int = 10, border_w: int = 2, pad: int = 14) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	return sb

static func make_button_style(bg: Color = BG_CARD, border: Color = ACCENT_BLUE, radius: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

static func style_button(btn: Button, accent: Color = ACCENT_BLUE) -> void:
	btn.add_theme_stylebox_override("normal", make_button_style(BG_CARD, accent.darkened(0.2)))
	btn.add_theme_stylebox_override("hover", make_button_style(BG_CARD_HOVER, accent))
	btn.add_theme_stylebox_override("pressed", make_button_style(accent.darkened(0.45), accent))
	btn.add_theme_stylebox_override("disabled", make_button_style(BG_DARK, BORDER_SUBTLE))
	btn.add_theme_color_override("font_color", TEXT_MAIN)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func get_tier_color(tier: int) -> Color:
	match tier:
		1: return Color("#38bdf8")
		2: return Color("#34d399")
		3: return Color("#a78bfa")
		4: return Color("#f87171")
		5: return Color("#fbbf24")
		6: return Color("#f472b6")
		7: return Color("#fb923c")
		8: return Color("#2dd4bf")
		9: return Color("#818cf8")
		_: return ACCENT_BLUE

static func get_title_font() -> Font:
	if ResourceLoader.exists(FONT_PATH):
		return load(FONT_PATH) as Font
	return ThemeDB.fallback_font
