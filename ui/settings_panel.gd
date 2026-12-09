class_name SettingsPanel
extends Control
## Modal settings: language, volumes, graphics, vibration, text size.
## Every change is saved and applied immediately.

const QUALITY_KEYS := ["QUALITY_LOW", "QUALITY_BALANCED", "QUALITY_HIGH"]
const TEXT_KEYS := ["TEXT_NORMAL", "TEXT_LARGE", "TEXT_XLARGE"]


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.07, 0.03, 0.45)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)

	var title := Label.new()
	title.text = "SETTINGS"
	title.add_theme_font_override("font", UiTheme.BOLD)
	title.add_theme_font_size_override("font_size", 34)
	box.add_child(title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 14)
	box.add_child(grid)
	var s := Game.settings

	_row(
		grid,
		"LANGUAGE",
		_toggles(["বাংলা", "English"], GameSettings.LANGUAGES.find(s.language), _on_language, false)
	)
	_row(grid, "MUSIC", _slider(s.music_volume, _on_music))
	_row(grid, "SOUND", _slider(s.sfx_volume, _on_sfx))
	_row(grid, "QUALITY", _toggles(QUALITY_KEYS, s.quality, _on_quality))
	var haptics := CheckButton.new()
	haptics.button_pressed = s.haptics
	haptics.toggled.connect(_on_haptics)
	_row(grid, "HAPTICS", haptics)
	_row(
		grid,
		"TEXT_SIZE",
		_toggles(TEXT_KEYS, GameSettings.TEXT_SCALES.find(s.text_scale), _on_text_size)
	)

	var close := Button.new()
	close.text = "CLOSE"
	close.custom_minimum_size = Vector2(0, 60)
	UiTheme.accent_button(close)
	close.pressed.connect(queue_free)
	box.add_child(close)


func _row(grid: GridContainer, key: String, control: Control) -> void:
	var l := Label.new()
	l.text = key
	l.add_theme_font_override("font", UiTheme.SEMIBOLD)
	grid.add_child(l)
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(control)


func _toggles(labels: Array, selected: int, on_pick: Callable, translate := true) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var group := ButtonGroup.new()
	for i in labels.size():
		var b := Button.new()
		b.text = labels[i]
		if not translate:
			b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = i == selected
		b.custom_minimum_size = Vector2(0, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(on_pick.bind(i))
		row.add_child(b)
	return row


func _slider(value: float, on_change: Callable) -> HSlider:
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = value
	sl.custom_minimum_size = Vector2(300, 44)
	sl.value_changed.connect(on_change)
	return sl


func _commit() -> void:
	Game.save_settings()
	Game.vibrate(15)


func _on_language(i: int) -> void:
	Game.settings.language = GameSettings.LANGUAGES[i]
	_commit()


func _on_music(v: float) -> void:
	Game.settings.music_volume = v
	Game.save_settings()


func _on_sfx(v: float) -> void:
	Game.settings.sfx_volume = v
	Game.save_settings()


func _on_quality(i: int) -> void:
	Game.settings.quality = i as Quality.Preset
	_commit()


func _on_haptics(on: bool) -> void:
	Game.settings.haptics = on
	_commit()


func _on_text_size(i: int) -> void:
	Game.settings.text_scale = GameSettings.TEXT_SCALES[i]
	_commit()


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		queue_free()
