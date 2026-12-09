class_name ActionButton
extends Button
## Big round context button, bottom-right. Shows what you can do with the nearest thing.

signal used(target: Interactable)

const SIZE := 132.0

var target: Interactable
var _pop := 0.0


func _ready() -> void:
	anchor_left = 1.0
	anchor_top = 1.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = -SIZE - 40
	offset_top = -SIZE - 36
	offset_right = -40
	offset_bottom = -36
	pivot_offset = Vector2(SIZE, SIZE) / 2.0
	focus_mode = Control.FOCUS_NONE
	add_theme_font_override("font", UiTheme.BOLD)
	add_theme_font_size_override("font_size", 26)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var is_down: bool = state.contains("pressed")
		add_theme_stylebox_override(state, _circle(Color("fff3d6") if is_down else Color("fff8ea")))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(c, UiTheme.INK)
	pressed.connect(_on_pressed)
	set_target(null)


func set_target(t: Interactable) -> void:
	target = t
	visible = t != null
	if t:
		text = t.action_key
		_pop = 1.0


func _process(delta: float) -> void:
	if _pop > 0.0:
		_pop = maxf(_pop - delta * 4.0, 0.0)
		var s := 1.0 + 0.12 * sin(_pop * PI)
		scale = Vector2(s, s)


func _on_pressed() -> void:
	if target:
		Game.vibrate(30)
		used.emit(target)


func _circle(bg: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(int(SIZE / 2.0))
	b.set_border_width_all(5)
	b.border_color = Color("e9b949")
	b.shadow_color = Color(0.24, 0.16, 0.04, 0.3)
	b.shadow_size = 10
	b.shadow_offset = Vector2(0, 5)
	b.anti_aliasing = true
	return b
