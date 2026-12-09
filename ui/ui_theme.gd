class_name UiTheme
extends RefCounted
## The game's UI look: warm cream panels, soft shadows, rounded buttons, Hind Siliguri.

const INK := Color("2f2a1c")
const INK_SOFT := Color("5d5440")
const CREAM := Color("fff8ea")
const CREAM_DEEP := Color("f6e6c4")
const BORDER := Color("e3c78f")
const ACCENT := Color("d9473f")
const ACCENT_DARK := Color("b5352f")
const LEAF := Color("2e8b57")

const REGULAR := preload("res://assets/fonts/HindSiliguri-Regular.ttf")
const SEMIBOLD := preload("res://assets/fonts/HindSiliguri-SemiBold.ttf")
const BOLD := preload("res://assets/fonts/HindSiliguri-Bold.ttf")


static func build() -> Theme:
	var t := Theme.new()
	t.default_font = REGULAR
	t.default_font_size = 22

	t.set_color("font_color", "Label", INK)

	t.set_stylebox("panel", "PanelContainer", panel_box())
	t.set_stylebox("panel", "Panel", panel_box())

	t.set_font("font", "Button", SEMIBOLD)
	t.set_color("font_color", "Button", INK)
	t.set_color("font_hover_color", "Button", INK)
	t.set_color("font_pressed_color", "Button", INK)
	t.set_color("font_focus_color", "Button", INK)
	t.set_color("font_hover_pressed_color", "Button", INK)
	t.set_stylebox("normal", "Button", button_box(CREAM, BORDER))
	t.set_stylebox("hover", "Button", button_box(Color("fffdf6"), BORDER))
	t.set_stylebox("pressed", "Button", button_box(CREAM_DEEP, Color("c99a3e"), 3))
	t.set_stylebox("hover_pressed", "Button", button_box(CREAM_DEEP, Color("c99a3e"), 3))
	t.set_stylebox("focus", "Button", focus_box())
	t.set_stylebox("disabled", "Button", button_box(Color("eee6d6"), Color("d8cdb6")))

	t.set_color("font_color", "LineEdit", INK)
	t.set_color("font_placeholder_color", "LineEdit", Color("9a8f78"))
	t.set_color("caret_color", "LineEdit", ACCENT)
	t.set_stylebox("normal", "LineEdit", button_box(Color.WHITE, BORDER))
	t.set_stylebox("focus", "LineEdit", focus_box())

	t.set_stylebox("slider", "HSlider", _flat(Color("ead9b0"), 6, 0, Color.TRANSPARENT))
	t.set_stylebox("grabber_area", "HSlider", _flat(ACCENT, 6, 0, Color.TRANSPARENT))
	t.set_stylebox("grabber_area_highlight", "HSlider", _flat(ACCENT, 6, 0, Color.TRANSPARENT))
	t.set_color("font_color", "CheckButton", INK)
	return t


static func panel_box() -> StyleBoxFlat:
	var b := _flat(Color(1, 0.973, 0.918, 0.97), 28, 0, Color.TRANSPARENT)
	b.shadow_color = Color(0.24, 0.16, 0.04, 0.22)
	b.shadow_size = 18
	b.shadow_offset = Vector2(0, 6)
	b.set_content_margin_all(28)
	return b


static func button_box(bg: Color, border: Color, border_w := 2) -> StyleBoxFlat:
	var b := _flat(bg, 18, border_w, border)
	b.content_margin_left = 22
	b.content_margin_right = 22
	b.content_margin_top = 10
	b.content_margin_bottom = 12
	return b


static func accent_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", _accent_box(ACCENT))
	btn.add_theme_stylebox_override("hover", _accent_box(Color("e5574e")))
	btn.add_theme_stylebox_override("pressed", _accent_box(ACCENT_DARK))
	btn.add_theme_stylebox_override("hover_pressed", _accent_box(ACCENT_DARK))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(c, Color.WHITE)
	btn.add_theme_font_override("font", BOLD)
	btn.add_theme_font_size_override("font_size", 28)


static func focus_box() -> StyleBoxFlat:
	var b := _flat(Color.TRANSPARENT, 20, 3, Color("4a90c8"))
	b.draw_center = false
	return b


static func _accent_box(bg: Color) -> StyleBoxFlat:
	var b := button_box(bg, bg.darkened(0.15))
	b.shadow_color = Color(0.5, 0.12, 0.08, 0.3)
	b.shadow_size = 8
	b.shadow_offset = Vector2(0, 4)
	b.content_margin_top = 14
	b.content_margin_bottom = 16
	return b


static func _flat(bg: Color, radius: int, border_w: int, border: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(radius)
	b.set_border_width_all(border_w)
	b.border_color = border
	b.anti_aliasing = true
	return b
