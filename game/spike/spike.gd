extends Node3D
## Courtyard test scene: greybox world, toon-shaded placeholder player,
## joystick + orbit camera, fps overlay, quality presets, Bangla text.

const PLAYER_SCRIPT := preload("res://game/player/player.gd")
const CAMERA_SCRIPT := preload("res://game/player/camera_rig.gd")
const COMPAT_LIGHT_SCALE := 0.6

var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var overlay: DebugOverlay
var day: DayCycle
var player: Player
var clock_label: Label
var action_button: ActionButton
var dialogue: DialogueBox
var audio: AudioDirector
var _clock_timer := 0.0


func _ready() -> void:
	_build_environment()
	add_child(Courtyard.new())
	_build_day_cycle()
	player = _build_player()
	var rig := _build_camera(player)
	var joystick := _build_ui()
	player.joystick = joystick
	player.camera_rig = rig
	rig.joystick = joystick
	_build_nani()
	_wire_interaction()
	_build_audio()
	Game.settings_changed.connect(_apply_settings)
	_apply_settings()


func _build_environment() -> void:
	env = Environment.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("3f8fd2")
	sky_mat.sky_horizon_color = Color("cfe6ee")
	sky_mat.ground_horizon_color = Color("cfe6ee")
	sky_mat.ground_bottom_color = Color("8dbb5a")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a8a4c8")
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color("dbe8ee")
	env.fog_density = 0.003
	env.fog_sky_affect = 0.2
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_color = Color("fff2dc")
	sun.light_energy = 0.85
	# The Compatibility renderer (web) lights brighter than Mobile; even it out.
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		sun.light_energy *= COMPAT_LIGHT_SCALE
		env.ambient_light_energy *= COMPAT_LIGHT_SCALE
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)


func _build_day_cycle() -> void:
	day = DayCycle.new()
	day.sun = sun
	day.env = env
	day.sky_material = sky_mat
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		day.light_scale = COMPAT_LIGHT_SCALE
	add_child(day)
	day.apply()


func _build_audio() -> void:
	audio = AudioDirector.new()
	audio.day = day
	audio.player = player
	add_child(audio)
	action_button.used.connect(func(_t: Interactable) -> void: audio.play_ui())
	var cow := Cow.new()
	cow.audio = audio
	cow.position = Vector3(-7.4, 0, -2.2)
	cow.rotation.y = 2.7
	add_child(cow)


func _build_nani() -> void:
	var nani := Nani.new()
	nani.position = Vector3(2.2, 0, -4.6)
	nani.player = player
	nani.talk_requested.connect(_on_talk)
	add_child(nani)


func _wire_interaction() -> void:
	var interactor := Interactor.new()
	interactor.position.y = 0.8
	interactor.target_changed.connect(
		func(t: Interactable) -> void:
			if not dialogue.is_open():
				action_button.set_target(t)
	)
	player.add_child(interactor)
	action_button.used.connect(func(t: Interactable) -> void: t.interact(player))
	dialogue.finished.connect(_on_dialogue_finished.bind(interactor))


func _on_talk(lines: Array) -> void:
	player.input_locked = true
	player.joystick.visible = false
	action_button.visible = false
	dialogue.show_lines(lines)


func _on_dialogue_finished(interactor: Interactor) -> void:
	player.input_locked = false
	player.joystick.visible = true
	action_button.set_target(interactor.target)


func _process(delta: float) -> void:
	_clock_timer -= delta
	if _clock_timer <= 0.0:
		_clock_timer = 0.5
		var period := tr(DayCycle.period_key(day.hour))
		clock_label.text = "%s  %s" % [period, Lang.num(DayCycle.clock(day.hour))]


func _build_player() -> Player:
	var p: Player = PLAYER_SCRIPT.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.5
	shape.shape = capsule
	shape.position.y = 0.75
	p.add_child(shape)

	var model := PlaceholderModel.build(Game.save.gender, Game.save.outfit_color())
	model.rotation.y = PI  # face into the courtyard, away from the camera
	p.add_child(model)

	p.position = Vector3(0, 0.1, 2)
	add_child(p)
	return p


func _build_camera(target: Player) -> CameraRig:
	var rig: CameraRig = CAMERA_SCRIPT.new()
	var arm := SpringArm3D.new()
	arm.name = "SpringArm3D"
	arm.margin = 0.2
	var probe := SphereShape3D.new()
	probe.radius = 0.25
	arm.shape = probe
	arm.add_excluded_object(target.get_rid())
	var cam := Camera3D.new()
	cam.fov = 60.0
	arm.add_child(cam)
	rig.add_child(arm)
	rig.target = target
	rig.position = target.position + Vector3(0, 1.4, 0)
	add_child(rig)
	return rig


func _build_ui() -> TouchJoystick:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	# Themes don't pass through CanvasLayer, so give the HUD its own themed root.
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.theme = get_tree().root.theme
	canvas.add_child(layer)

	var joystick := TouchJoystick.new()
	joystick.anchor_right = 0.45
	joystick.anchor_bottom = 1.0
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(joystick)

	overlay = DebugOverlay.new()
	overlay.position = Vector2(16, 16)
	layer.add_child(overlay)

	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", _chip_box())
	chip.anchor_left = 1.0
	chip.anchor_right = 1.0
	chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	chip.offset_right = -84
	chip.offset_top = 16
	layer.add_child(chip)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	chip.add_child(row)
	for key in ["PLACE_COURTYARD", "·", "SEASON_SHOROT"]:
		var l := Label.new()
		l.text = key
		l.add_theme_font_override("font", UiTheme.BOLD)
		l.add_theme_font_size_override("font_size", 24)
		row.add_child(l)
	var dot := Label.new()
	dot.text = "·"
	dot.add_theme_font_override("font", UiTheme.BOLD)
	dot.add_theme_font_size_override("font_size", 24)
	row.add_child(dot)
	clock_label = Label.new()
	clock_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	clock_label.add_theme_font_override("font", UiTheme.BOLD)
	clock_label.add_theme_font_size_override("font_size", 24)
	row.add_child(clock_label)

	var gear := Button.new()
	gear.icon = _gear_icon()
	gear.anchor_left = 1.0
	gear.anchor_right = 1.0
	gear.offset_left = -72
	gear.offset_right = -16
	gear.offset_top = 14
	gear.offset_bottom = 70
	gear.add_theme_stylebox_override("normal", _chip_box(28))
	gear.add_theme_stylebox_override("hover", _chip_box(28))
	gear.add_theme_stylebox_override("pressed", _chip_box(28))
	gear.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.pressed.connect(func() -> void: layer.add_child(SettingsPanel.new()))
	layer.add_child(gear)

	action_button = ActionButton.new()
	layer.add_child(action_button)
	dialogue = DialogueBox.new()
	layer.add_child(dialogue)
	return joystick


func _apply_settings() -> void:
	var preset: Quality.Preset = Game.settings.quality
	Quality.apply(preset, get_viewport(), sun)
	overlay.set_preset_name(Quality.NAMES[preset])


func _chip_box(radius := 22) -> StyleBoxFlat:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 0.98, 0.93, 0.92)
	bg.set_corner_radius_all(radius)
	bg.content_margin_left = 18
	bg.content_margin_right = 18
	bg.content_margin_top = 4
	bg.content_margin_bottom = 6
	bg.shadow_color = Color(0.24, 0.16, 0.04, 0.18)
	bg.shadow_size = 6
	return bg


func _gear_icon() -> ImageTexture:
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) / 2.0
	for y in size:
		for x in size:
			var p := Vector2(x + 0.5, y + 0.5) - c
			var a := atan2(p.y, p.x)
			var outer := 12.5 if fmod(a + TAU, TAU / 8.0) < TAU / 16.0 else 10.0
			var d := p.length()
			if d <= outer and d >= 4.5:
				img.set_pixel(x, y, UiTheme.INK)
	return ImageTexture.create_from_image(img)
