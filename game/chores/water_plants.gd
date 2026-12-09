class_name WaterPlants
extends Chore
## Take the watering can from the vegetable plot, fill it at the pond ghat,
## then hold the button at the plot. The plants perk up and green.

const PLOT := Vector3(-3.0, 0.0, 9.0)
const CAN_HOME := Vector3(-6.4, 0.0, 9.6)
const GHAT := Vector3(5.3, 0.3, 5.0)
const DRY := Color("9aa456")
const FRESH := Color("3f9a3a")

var can: Node3D
var pick: Interactable
var fill: Interactable
var water: Interactable
var full := false
var _water_disc: MeshInstance3D
var _plants: Array[Node3D] = []
var _leaf_mat: ShaderMaterial
var _fresh := 0.0
var _pour: CPUParticles3D


func _ready() -> void:
	chore_id = "water_plants"
	_leaf_mat = Toon.material(DRY, 0.008).duplicate(true) as ShaderMaterial
	_build_plot()
	can = _build_can()
	can.position = CAN_HOME
	add_child(can)
	pick = make_interactable("ACTION_PICK_UP", CAN_HOME + Vector3(0, 0.3, 0), 1.6)
	pick.interacted.connect(func(_p: Player) -> void: player.hold(can))
	fill = make_interactable("ACTION_FILL", GHAT, 1.8, 1.0)
	fill.interacted.connect(_on_fill)
	fill.hold_started.connect(func() -> void: sfx("fill_water"))
	water = make_interactable("ACTION_WATER", PLOT + Vector3(0, 0.4, 1.2), 3.4, 1.5)
	water.interacted.connect(_on_water)
	water.hold_started.connect(_start_pour)
	water.hold_stopped.connect(_stop_pour)


## Plants look freshly watered once today's chore is done.
func set_fresh(amount: float) -> void:
	_fresh = clampf(amount, 0.0, 1.0)
	_leaf_mat.set_shader_parameter("albedo", DRY.lerp(FRESH, _fresh))
	for i in _plants.size():
		var p := _plants[i]
		p.scale = Vector3(1.0, lerpf(0.62, 1.0, _fresh), 1.0)
		p.rotation.z = lerpf(0.35 if i % 2 else -0.35, 0.0, _fresh)


func _process(_delta: float) -> void:
	if book and book.is_done(chore_id) and _fresh < 1.0:
		set_fresh(1.0)
	elif book and not book.is_done(chore_id) and _fresh > 0.0 and not is_active():
		set_fresh(0.0)
	var carrying := player != null and player.held == can
	pick.enabled = is_active() and player != null and player.held == null
	fill.enabled = is_active() and carrying and not full
	water.enabled = is_active() and carrying and full


func _on_fill(_p: Player) -> void:
	full = true
	_water_disc.visible = true
	burst(GHAT + Vector3(0.6, -0.2, 0), Vector3.UP, Color("8fd0e0"), 18, 1.8)


func _start_pour() -> void:
	sfx("water_pour")
	var spout := can.global_transform * Vector3(0, 0.2, 0.32)
	_pour = burst(spout, player.model.global_basis.z + Vector3.DOWN, Color("7cc4dc"), 30, 1.4)
	_pour.one_shot = false
	_pour.explosiveness = 0.0


func _stop_pour() -> void:
	if is_instance_valid(_pour):
		_pour.emitting = false
	_pour = null


func _on_water(_p: Player) -> void:
	_stop_pour()
	full = false
	_water_disc.visible = false
	player.release()
	add_child(can)
	can.position = CAN_HOME
	can.rotation = Vector3.ZERO
	var tw := create_tween()
	tw.tween_method(set_fresh, 0.0, 1.0, 1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(finish)


func _build_plot() -> void:
	var leaf := SphereMesh.new()
	leaf.radius = 0.16
	leaf.height = 0.32
	leaf.radial_segments = 8
	leaf.rings = 4
	for row in 3:
		var z := row * 1.2
		part(self, _box(Vector3(5, 0.3, 0.7)), PLOT + Vector3(0, 0.15, z), Color("7d5434"), 0.0)
		for c in 6:
			var plant := Node3D.new()
			plant.position = PLOT + Vector3(-2.1 + c * 0.84, 0.3, z)
			add_child(plant)
			for k in 3:
				var mi := MeshInstance3D.new()
				mi.mesh = leaf
				mi.material_override = _leaf_mat
				var a := TAU * k / 3.0 + row
				mi.position = Vector3(cos(a) * 0.1, 0.16, sin(a) * 0.1)
				mi.scale = Vector3(0.7, 1.3, 0.7)
				mi.rotation = Vector3(sin(a) * 0.5, 0, cos(a) * 0.5)
				plant.add_child(mi)
			_plants.append(plant)
	set_fresh(0.0)


func _build_can() -> Node3D:
	var c := Node3D.new()
	c.name = "WateringCan"
	var tin := Color("5f8f8a")
	part(c, cylinder(0.14, 0.15, 0.28), Vector3(0, 0.14, 0), tin)
	var spout := part(c, cylinder(0.025, 0.035, 0.36), Vector3(0, 0.2, 0.2), tin)
	spout.rotation.x = 1.0
	var handle := part(c, _torus(0.1, 0.018), Vector3(0, 0.3, -0.04), tin.darkened(0.2))
	handle.rotation.z = PI / 2.0
	_water_disc = part(c, cylinder(0.13, 0.13, 0.01), Vector3(0, 0.27, 0), Color("6fb8d0"), 0.0)
	_water_disc.visible = false
	return c


static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


static func _torus(r: float, thick: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = r - thick
	t.outer_radius = r + thick
	t.rings = 16
	t.ring_segments = 6
	return t
