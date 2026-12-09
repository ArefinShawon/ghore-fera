class_name DebugOverlay
extends Label
## Shows fps, frame time, draw calls and the current quality preset.

var _preset_name := ""


func _ready() -> void:
	add_theme_font_size_override("font_size", 18)
	add_theme_color_override("font_color", Color.WHITE)
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	add_theme_constant_override("outline_size", 6)
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_preset_name(preset_name: String) -> void:
	_preset_name = preset_name


func _process(_delta: float) -> void:
	var fps := Engine.get_frames_per_second()
	var ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var draws := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	text = "%d fps | %.1f ms | %d draws | %s" % [fps, ms, draws, _preset_name]
