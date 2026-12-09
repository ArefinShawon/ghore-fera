extends Node3D
## Week-1 go/no-go spike: courtyard greybox, toon-shaded placeholder player,
## joystick + orbit camera, fps overlay, quality presets, Bangla text.

const PLAYER_SCRIPT := preload("res://game/player/player.gd")
const CAMERA_SCRIPT := preload("res://game/player/camera_rig.gd")
const BOLD_FONT := preload("res://assets/fonts/HindSiliguri-Bold.ttf")
const COMPAT_LIGHT_SCALE := 0.6

var sun: DirectionalLight3D
var overlay: DebugOverlay


func _ready() -> void:
	_build_environment()
	add_child(Courtyard.new())
	var player := _build_player()
	var rig := _build_camera(player)
	var joystick := _build_ui()
	player.joystick = joystick
	player.camera_rig = rig
	rig.joystick = joystick
	_apply_preset(Quality.Preset.BALANCED)


func _build_environment() -> void:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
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


func _build_player() -> Player:
	var player: Player = PLAYER_SCRIPT.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.5
	shape.shape = capsule
	shape.position.y = 0.75
	player.add_child(shape)

	var model := Node3D.new()
	model.name = "Model"
	player.add_child(model)
	var body := CapsuleMesh.new()
	body.radius = 0.28
	body.height = 1.1
	_part(model, body, Vector3(0, 0.6, 0), Color("c8383c"))
	var head := SphereMesh.new()
	head.radius = 0.22
	head.height = 0.44
	_part(model, head, Vector3(0, 1.33, 0), Color("e8b48e"))
	var hair := SphereMesh.new()
	hair.radius = 0.235
	hair.height = 0.4
	_part(model, hair, Vector3(0, 1.38, -0.04), Color("241a2c"))
	var braid := CapsuleMesh.new()
	braid.radius = 0.06
	braid.height = 0.5
	_part(model, braid, Vector3(0, 1.0, -0.24), Color("241a2c"))

	player.position = Vector3(0, 0.1, 2)
	add_child(player)
	return player


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = Toon.material(color, 0.015)
	parent.add_child(mi)


func _build_camera(player: Player) -> CameraRig:
	var rig: CameraRig = CAMERA_SCRIPT.new()
	var arm := SpringArm3D.new()
	arm.name = "SpringArm3D"
	arm.margin = 0.2
	var probe := SphereShape3D.new()
	probe.radius = 0.25
	arm.shape = probe
	arm.add_excluded_object(player.get_rid())
	var cam := Camera3D.new()
	cam.fov = 60.0
	arm.add_child(cam)
	rig.add_child(arm)
	rig.target = player
	rig.position = player.position + Vector3(0, 1.4, 0)
	add_child(rig)
	return rig


func _build_ui() -> TouchJoystick:
	var layer := CanvasLayer.new()
	add_child(layer)

	var joystick := TouchJoystick.new()
	joystick.anchor_right = 0.45
	joystick.anchor_bottom = 1.0
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(joystick)

	overlay = DebugOverlay.new()
	overlay.position = Vector2(16, 16)
	overlay.preset_selected.connect(_apply_preset)
	layer.add_child(overlay)

	var chip := Label.new()
	chip.text = "নানাবাড়ির উঠান · শরৎ"
	chip.add_theme_font_override("font", BOLD_FONT)
	chip.add_theme_font_size_override("font_size", 26)
	chip.add_theme_color_override("font_color", Color("2f2a1c"))
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 0.98, 0.93, 0.92)
	bg.set_corner_radius_all(22)
	bg.content_margin_left = 18
	bg.content_margin_right = 18
	bg.content_margin_top = 4
	bg.content_margin_bottom = 6
	chip.add_theme_stylebox_override("normal", bg)
	chip.anchor_left = 1.0
	chip.anchor_right = 1.0
	chip.offset_left = -330
	chip.offset_right = -16
	chip.offset_top = 16
	chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(chip)
	return joystick


func _apply_preset(preset: Quality.Preset) -> void:
	Quality.apply(preset, get_viewport(), sun)
	overlay.set_preset_name(Quality.NAMES[preset])
