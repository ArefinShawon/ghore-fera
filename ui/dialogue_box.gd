class_name DialogueBox
extends Control
## Bottom-centre speech panel. Text appears letter by letter; tap to finish the line
## or go to the next one. Lines are translation keys.

signal finished

const CHARS_PER_SEC := 45.0

var _lines: Array = []
var _index := 0
var _shown := 0.0
var _speaker: Label
var _text: Label
var _hint: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -400
	panel.offset_right = 400
	panel.offset_top = -210
	panel.offset_bottom = -28
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	_speaker = Label.new()
	_speaker.add_theme_font_override("font", UiTheme.BOLD)
	_speaker.add_theme_font_size_override("font_size", 22)
	_speaker.add_theme_color_override("font_color", UiTheme.LEAF)
	box.add_child(_speaker)
	_text = Label.new()
	_text.add_theme_font_override("font", UiTheme.SEMIBOLD)
	_text.add_theme_font_size_override("font_size", 28)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	box.add_child(_text)
	_hint = Label.new()
	_hint.text = "TAP_CONTINUE"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	box.add_child(_hint)
	visible = false


## lines: [{"speaker": "NANI", "text": "NANI_HELLO"}, ...]
func show_lines(lines: Array) -> void:
	_lines = lines
	_index = 0
	visible = true
	_show_current()


func is_open() -> bool:
	return visible


func _show_current() -> void:
	var line: Dictionary = _lines[_index]
	_speaker.text = line.get("speaker", "")
	_text.text = line["text"]
	_shown = 0.0
	_text.visible_ratio = 0.0
	_hint.modulate.a = 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	var total := _text.get_total_character_count()
	if _shown < total:
		_shown += delta * CHARS_PER_SEC
		_text.visible_characters = int(_shown)
	else:
		_hint.modulate.a = minf(_hint.modulate.a + delta * 3.0, 1.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		accept_event()
		_advance()


func _advance() -> void:
	var total := _text.get_total_character_count()
	if _shown < total:
		_shown = total
		_text.visible_characters = -1
		return
	_index += 1
	if _index >= _lines.size():
		visible = false
		finished.emit()
	else:
		_show_current()
