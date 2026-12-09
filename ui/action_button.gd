class_name ActionButton
extends Button
## Big round context button, bottom-right. Shows what you can do with the nearest thing.
## Targets with hold_seconds > 0 need the button held; a ring fills meanwhile.

signal used(target: Interactable)

const SIZE := 132.0

var target: Interactable
var _pop := 0.0
var _held := -1.0
var _holding: Interactable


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
	add_theme_font_size_override("font_size", 24)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var is_down: bool = state.contains("pressed")
		add_theme_stylebox_override(state, _circle(Color("fff3d6") if is_down else Color("fff8ea")))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(c, UiTheme.INK)
	pressed.connect(_on_pressed)
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	set_target(null)


func set_target(t: Interactable) -> void:
	if t != target:
		_stop_hold()
	target = t
	visible = t != null
	if t:
		text = t.action_key
		_pop = 1.0


## 0..1 while the button is being held on a hold target, else -1.
func hold_progress() -> float:
	if _held < 0.0 or target == null or target.hold_seconds <= 0.0:
		return -1.0
	return clampf(_held / target.hold_seconds, 0.0, 1.0)


func _process(delta: float) -> void:
	if target and text != target.action_key:
		text = target.action_key
		_pop = 1.0
	if _held >= 0.0 and target and target.hold_seconds > 0.0:
		_held += delta
		queue_redraw()
		if _held >= target.hold_seconds:
			_stop_hold()
			Game.vibrate(40)
			used.emit(target)
	if _pop > 0.0:
		_pop = maxf(_pop - delta * 4.0, 0.0)
		var s := 1.0 + 0.12 * sin(_pop * PI)
		scale = Vector2(s, s)


func _on_down() -> void:
	if target and target.hold_seconds > 0.0:
		_held = 0.0
		_holding = target
		target.hold_started.emit()
		Game.vibrate(15)


func _on_up() -> void:
	_stop_hold()


func _stop_hold() -> void:
	_held = -1.0
	if _holding:
		_holding.hold_stopped.emit()
		_holding = null
	queue_redraw()


func _draw() -> void:
	var p := hold_progress()
	if p < 0.0:
		return
	var c := Vector2(SIZE, SIZE) / 2.0
	draw_arc(c, SIZE / 2.0 - 9.0, -PI / 2.0, -PI / 2.0 + TAU * p, 48, UiTheme.LEAF, 9.0, true)


func _on_pressed() -> void:
	if target and target.hold_seconds <= 0.0:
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


## E or Space acts as the button on keyboards (web and desktop).
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or key.echo or not visible or key.keycode not in [KEY_E, KEY_SPACE]:
		return
	get_viewport().set_input_as_handled()
	if key.pressed:
		if target and target.hold_seconds > 0.0:
			_on_down()
		else:
			_on_pressed()
	else:
		_on_up()
