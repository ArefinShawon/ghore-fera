extends Control
## Title: the courtyard at golden hour behind the game's name, with
## Continue / New game / Settings and a language switch.

const CHARACTER_SELECT := "res://ui/character_select.tscn"
const WORLD := "res://game/spike/spike.tscn"
## Slow side-to-side sway of the camera (radians, and radians per second).
const SWAY := 0.22
const SWAY_SPEED := 0.06

var _pivot: Node3D
var _t := 0.0
var _lang_button: Button
var _menu: VBoxContainer


func _ready() -> void:
	_build_backdrop()
	_build_shade()
	_build_title()
	_build_menu()
	_build_language_toggle()
	var version := Label.new()
	version.text = "v" + str(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	version.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	version.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	version.add_theme_font_size_override("font_size", 16)
	version.anchor_left = 1.0
	version.anchor_top = 1.0
	version.anchor_right = 1.0
	version.anchor_bottom = 1.0
	version.offset_left = -90
	version.offset_top = -36
	add_child(version)


func _process(delta: float) -> void:
	_t += delta
	_pivot.rotation.y = -0.45 + sin(_t * SWAY_SPEED * TAU) * SWAY


func _build_backdrop() -> void:
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	container.add_child(vp)
	var world := Node3D.new()
	vp.add_child(world)
	var day := WorldLook.build(world, 17.2)
	day.running = false
	world.add_child(Courtyard.new())
	var nani := Nani.new()
	nani.position = Vector3(2.2, 0, -4.6)
	world.add_child(nani)
	_pivot = Node3D.new()
	_pivot.position = Vector3(0, 0, -3)
	_pivot.rotation.y = -0.5
	world.add_child(_pivot)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 6.0, 16)
	cam.rotation_degrees.x = -14
	cam.fov = 55
	_pivot.add_child(cam)


## Soft dark gradient on the left so the menu reads over the scene.
func _build_shade() -> void:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.1, 0.06, 0.02, 0.62))
	grad.set_color(1, Color(0.1, 0.06, 0.02, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(1, 0)
	var shade := TextureRect.new()
	shade.texture = tex
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.anchor_bottom = 1.0
	shade.anchor_right = 0.62
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)


func _build_title() -> void:
	var box := VBoxContainer.new()
	box.position = Vector2(72, 92)
	box.add_theme_constant_override("separation", 0)
	add_child(box)
	var title := Label.new()
	title.text = "ঘরে ফেরা"
	title.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	title.add_theme_font_override("font", UiTheme.BOLD)
	title.add_theme_font_size_override("font_size", 104)
	title.add_theme_color_override("font_color", Color("fff6e4"))
	title.add_theme_color_override("font_shadow_color", Color(0.15, 0.08, 0.02, 0.55))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 5)
	title.add_theme_constant_override("shadow_outline_size", 10)
	box.add_child(title)
	var sub := Label.new()
	sub.text = "TITLE_TAGLINE"
	sub.add_theme_font_override("font", UiTheme.SEMIBOLD)
	sub.add_theme_font_size_override("font_size", 26)
	sub.add_theme_color_override("font_color", Color("f6dcae"))
	box.add_child(sub)


func _build_menu() -> void:
	_menu = VBoxContainer.new()
	_menu.position = Vector2(72, 330)
	_menu.custom_minimum_size = Vector2(320, 0)
	_menu.add_theme_constant_override("separation", 14)
	add_child(_menu)
	if Game.save.has_player:
		var cont := _menu_button("CONTINUE", _on_continue)
		UiTheme.accent_button(cont)
		_menu_button("NEW_GAME", _on_new_game)
	else:
		var start := _menu_button("NEW_GAME", _on_new_game)
		UiTheme.accent_button(start)
	_menu_button("SETTINGS", func() -> void: add_child(SettingsPanel.new()))


func _menu_button(key: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = key
	b.custom_minimum_size = Vector2(320, 64)
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(
		func() -> void:
			Game.vibrate(25)
			action.call()
	)
	_menu.add_child(b)
	return b


func _on_continue() -> void:
	get_tree().change_scene_to_file(WORLD)


func _on_new_game() -> void:
	if not Game.save.has_player:
		get_tree().change_scene_to_file(CHARACTER_SELECT)
		return
	var dlg := ConfirmationDialog.new()
	dlg.title = "NEW_GAME"
	dlg.dialog_text = "NEW_GAME_CONFIRM"
	dlg.ok_button_text = "START_OVER"
	dlg.cancel_button_text = "CANCEL"
	dlg.dialog_autowrap = true
	dlg.min_size = Vector2i(480, 200)
	dlg.confirmed.connect(_start_over)
	add_child(dlg)
	dlg.popup_centered()


func _start_over() -> void:
	Game.save = SaveData.new()
	Game.save_game()
	get_tree().change_scene_to_file(CHARACTER_SELECT)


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


func _on_language() -> void:
	Game.settings.language = "en" if Game.settings.language == "bn" else "bn"
	Game.save_settings()
	_update_language_button()
