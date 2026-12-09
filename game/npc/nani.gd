class_name Nani
extends Node3D
## Nani (grandma). Placeholder figure until the VRoid model arrives.
## Turns to face the player when they come close; talks when asked.

signal talk_requested(lines: Array)

const LOOK_RANGE := 5.0
const TURN_SPEED := 4.0
const SARI := Color("f6f1e4")
const BORDER := Color("2e8b57")
const SKIN := Color("cf9a74")
const HAIR := Color("d9d5ce")

const LINES := [
	{"speaker": "NANI", "text": "NANI_HELLO_1"},
	{"speaker": "NANI", "text": "NANI_HELLO_2"},
	{"speaker": "NANI", "text": "NANI_HELLO_3"},
]

var player: Node3D
var book: ChoreBook
var _model: Node3D
var _t := 0.0


## What Nani says, given today's chores: greeting and chores, a reminder, or thanks.
static func lines_for(chores: ChoreBook) -> Array:
	if chores == null or not chores.assigned:
		var out := LINES.duplicate()
		for key in ["NANI_CHORES_1", "NANI_CHORES_2", "NANI_CHORES_3"]:
			out.append({"speaker": "NANI", "text": key})
		return out
	if chores.all_done():
		return [{"speaker": "NANI", "text": "NANI_THANKS"}]
	return [{"speaker": "NANI", "text": "NANI_REMIND"}]


func _ready() -> void:
	_model = _build_model()
	add_child(_model)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.4
	shape.shape = cap
	shape.position.y = 0.7
	body.add_child(shape)
	add_child(body)
	var talk := Interactable.new()
	talk.action_key = "ACTION_TALK"
	talk.pick_priority = 0.3
	talk.position.y = 0.8
	talk.interacted.connect(func(_p: Player) -> void: talk_requested.emit(lines_for(book)))
	add_child(talk)


func _process(delta: float) -> void:
	_t += delta
	_model.position.y = sin(_t * 1.6) * 0.008
	if player == null:
		return
	var to := player.global_position - global_position
	to.y = 0.0
	if to.length() < LOOK_RANGE and to.length() > 0.01:
		var yaw := atan2(to.x, to.z)
		_model.rotation.y = lerp_angle(_model.rotation.y, yaw, clampf(TURN_SPEED * delta, 0.0, 1.0))


func _build_model() -> Node3D:
	var m := Node3D.new()
	_part(m, _cyl(0.22, 0.36, 1.0), Vector3(0, 0.5, 0), SARI)
	_part(m, _cyl(0.365, 0.37, 0.1), Vector3(0, 0.05, 0), BORDER)
	_part(m, _capsule(0.21, 0.55), Vector3(0, 1.05, 0), SARI)
	_part(m, _box(Vector3(0.1, 0.62, 0.05)), Vector3(0.08, 1.0, 0.19), BORDER, Vector3(0, 0, 0.55))
	_part(m, _sphere(0.17), Vector3(0, 1.43, 0), SKIN)
	_part(m, _sphere(0.185, 0.85), Vector3(0, 1.48, -0.03), SARI)
	_part(m, _sphere(0.165, 0.6), Vector3(0, 1.5, 0.02), HAIR)
	_part(
		m, _torus(0.045, 0.006), Vector3(-0.055, 1.44, 0.16), Color("6b5a4a"), Vector3(PI / 2, 0, 0)
	)
	_part(
		m, _torus(0.045, 0.006), Vector3(0.055, 1.44, 0.16), Color("6b5a4a"), Vector3(PI / 2, 0, 0)
	)
	return m


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = Toon.material(color, 0.012)
	parent.add_child(mi)


func _cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = 16
	c.rings = 1
	return c


func _capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 16
	c.rings = 6
	return c


func _sphere(r: float, hs := 1.0) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0 * hs
	s.radial_segments = 16
	s.rings = 8
	return s


func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


func _torus(r: float, thick: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = r - thick
	t.outer_radius = r + thick
	t.rings = 16
	t.ring_segments = 6
	return t
