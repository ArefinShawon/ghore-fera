class_name DebugOverlay
extends VBoxContainer
## Shows fps, frame time and draw calls, with buttons to switch quality preset.

signal preset_selected(preset: Quality.Preset)

var _label: Label
var _preset_name := ""


func _ready() -> void:
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_label.add_theme_constant_override("outline_size", 6)
	add_child(_label)
	var row := HBoxContainer.new()
	add_child(row)
	for preset: Quality.Preset in Quality.NAMES:
		var b := Button.new()
		b.text = Quality.NAMES[preset]
		b.custom_minimum_size = Vector2(110, 48)
		b.pressed.connect(func() -> void: preset_selected.emit(preset))
		row.add_child(b)


func set_preset_name(preset_name: String) -> void:
	_preset_name = preset_name


func _process(_delta: float) -> void:
	var fps := Engine.get_frames_per_second()
	var ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	_label.text = "%d fps | %.1f ms | %d draws | %s" % [fps, ms, draws, _preset_name]
