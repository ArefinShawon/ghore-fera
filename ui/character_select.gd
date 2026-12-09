extends Control
## Pick boy or girl, type a name, choose an outfit colour, then start.

const WORLD_SCENE := "res://game/spike/spike.tscn"

var _gender := "girl"
var _outfit := 0
var _name_edit: LineEdit
var _swatch_row: HBoxContainer
var _turntable: Node3D
var _lang_button: Button


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	_gender = Game.save.gender
	_outfit = Game.save.outfit
	_build_background()
	_build_preview()
	_build_panel()
	_build_language_toggle()
	_refresh_model()


func _process(delta: float) -> void:
	if _turntable:
		_turntable.rotation.y += delta * 0.6


func _build_background() -> void:
	var grad := Gradient.new()
	grad.set_color(0, Color("a9d8ee"))
	grad.set_color(1, Color("f7e7c6"))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var bg := TextureRect.new()
	bg.texture = tex
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)


func _build_preview() -> void:
	var container := SubViewportContainer.new()
	container.stretch = true
	container.anchor_right = 0.52
	container.anchor_bottom = 1.0
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	container.add_child(vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b4aed0")
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, -30, 0)
	sun.light_energy = 0.9
	sun.light_color = Color("fff2dc")
	sun.shadow_enabled = true
	vp.add_child(sun)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.5, 5.2)
	cam.fov = 30.0
	vp.add_child(cam)
	cam.look_at_from_position(cam.position, Vector3(0, 0.85, 0))

	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.95
	cyl.bottom_radius = 1.0
	cyl.height = 0.12
	cyl.radial_segments = 48
	disc.mesh = cyl
	disc.position.y = -0.06
	disc.material_override = Toon.material(Color("d9b886"), 0.02)
	vp.add_child(disc)

	_turntable = Node3D.new()
	_turntable.rotation.y = 0.5
	vp.add_child(_turntable)


func _build_panel() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.52
	panel.anchor_right = 1.0
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = 8
	panel.offset_right = -48
	panel.offset_top = -276
	panel.offset_bottom = 290
	add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title := Label.new()
	title.text = "CHAR_TITLE"
	title.add_theme_font_override("font", UiTheme.BOLD)
	title.add_theme_font_size_override("font_size", 38)
	box.add_child(title)
	var sub := Label.new()
	sub.text = "CHAR_SUBTITLE"
	sub.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	box.add_child(sub)

	box.add_child(_spacer(6))
	var genders := HBoxContainer.new()
	genders.add_theme_constant_override("separation", 12)
	box.add_child(genders)
	var group := ButtonGroup.new()
	for g in SaveData.GENDERS:
		var b := Button.new()
		b.text = "GIRL" if g == "girl" else "BOY"
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = g == _gender
		b.custom_minimum_size = Vector2(0, 60)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 26)
		b.pressed.connect(_on_gender.bind(g))
		genders.add_child(b)

	box.add_child(_section_label("NAME"))
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "NAME_HINT"
	_name_edit.max_length = SaveData.MAX_NAME_LENGTH
	_name_edit.text = Game.save.player_name
	_name_edit.custom_minimum_size = Vector2(0, 56)
	box.add_child(_name_edit)

	box.add_child(_section_label("OUTFIT"))
	_swatch_row = HBoxContainer.new()
	_swatch_row.add_theme_constant_override("separation", 16)
	box.add_child(_swatch_row)
	_build_swatches()

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(fill)
	var start := Button.new()
	start.text = "START"
	start.custom_minimum_size = Vector2(0, 68)
	UiTheme.accent_button(start)
	start.pressed.connect(_on_start)
	box.add_child(start)


func _build_swatches() -> void:
	for c in _swatch_row.get_children():
		c.queue_free()
	var group := ButtonGroup.new()
	var colors: Array = SaveData.OUTFITS[_gender]
	for i in colors.size():
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = i == _outfit
		b.custom_minimum_size = Vector2(60, 60)
		b.tooltip_text = ""
		b.add_theme_stylebox_override("normal", _swatch_box(colors[i], Color.WHITE, 3))
		b.add_theme_stylebox_override("hover", _swatch_box(colors[i], Color("fffdf6"), 4))
		b.add_theme_stylebox_override("pressed", _swatch_box(colors[i], UiTheme.INK, 5))
		b.add_theme_stylebox_override("hover_pressed", _swatch_box(colors[i], UiTheme.INK, 5))
		b.pressed.connect(_on_outfit.bind(i))
		_swatch_row.add_child(b)


func _build_language_toggle() -> void:
	_lang_button = Button.new()
	_lang_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_lang_button.anchor_left = 1.0
	_lang_button.anchor_right = 1.0
	_lang_button.offset_left = -170
	_lang_button.offset_right = -24
	_lang_button.offset_top = 14
	_lang_button.offset_bottom = 66
	_lang_button.pressed.connect(_on_language)
	add_child(_lang_button)
	_update_language_button()


func _update_language_button() -> void:
	_lang_button.text = "English" if Game.settings.language == "bn" else "বাংলা"


func _refresh_model() -> void:
	for c in _turntable.get_children():
		c.queue_free()
	_turntable.add_child(PlaceholderModel.build(_gender, SaveData.OUTFITS[_gender][_outfit]))


func _on_gender(g: String) -> void:
	_gender = g
	_outfit = clampi(_outfit, 0, SaveData.OUTFITS[g].size() - 1)
	_build_swatches()
	_refresh_model()
	Game.vibrate()


func _on_outfit(i: int) -> void:
	_outfit = i
	_refresh_model()
	Game.vibrate()


func _on_language() -> void:
	Game.settings.language = "en" if Game.settings.language == "bn" else "bn"
	Game.save_settings()
	_update_language_button()


func _on_start() -> void:
	var player_name := SaveData.clean_name(_name_edit.text)
	if player_name.is_empty():
		player_name = tr("DEFAULT_NAME_GIRL" if _gender == "girl" else "DEFAULT_NAME_BOY")
	Game.save.has_player = true
	Game.save.gender = _gender
	Game.save.outfit = _outfit
	Game.save.player_name = player_name
	Game.save_game()
	Game.vibrate(40)
	get_tree().change_scene_to_file(WORLD_SCENE)


func _section_label(key: String) -> Label:
	var l := Label.new()
	l.text = key
	l.add_theme_font_override("font", UiTheme.SEMIBOLD)
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	return l


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


func _swatch_box(color: Color, border: Color, width: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(30)
	b.set_border_width_all(width)
	b.border_color = border
	b.anti_aliasing = true
	b.shadow_color = Color(0, 0, 0, 0.18)
	b.shadow_size = 4
	b.shadow_offset = Vector2(0, 2)
	return b
