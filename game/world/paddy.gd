class_name Paddy
extends Node3D
## A flooded rice paddy: mud bunds around shallow water with rows of young rice.
## The rice is one MultiMesh, so the whole field costs a single draw.

const SIZE := Vector2(14.0, 10.0)
const SPACING := 0.55
const MUD := Color("8a6a45")
const WATER := Color("86b3a6")


func _ready() -> void:
	_build_water()
	_build_bunds()
	_build_rice()
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(SIZE.x, 1.0, SIZE.y)
	shape.shape = box
	shape.position.y = 0.5
	body.add_child(shape)
	add_child(body)


func _build_water() -> void:
	_box(Vector3(SIZE.x, 0.05, SIZE.y), Vector3(0, 0.025, 0), MUD, 0.0)
	_box(Vector3(SIZE.x - 0.2, 0.02, SIZE.y - 0.2), Vector3(0, 0.07, 0), WATER, 0.0)


func _build_bunds() -> void:
	var w := 0.4
	var h := 0.2
	for z: float in [-SIZE.y / 2.0, SIZE.y / 2.0]:
		_box(Vector3(SIZE.x + w, h, w), Vector3(0, h / 2.0, z), MUD, 0.01)
	for x: float in [-SIZE.x / 2.0, SIZE.x / 2.0]:
		_box(Vector3(w, h, SIZE.y), Vector3(x, h / 2.0, 0), MUD, 0.01)


func _build_rice() -> void:
	add_child(rice_field(SIZE - Vector2(1.0, 1.0), false, 21))


## Rows of rice clumps filling a rectangle centred on the origin, as one MultiMesh.
## Ripe rice is golden and a little taller.
static func rice_field(size: Vector2, ripe: bool, seed_value: int) -> MultiMeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var spots: Array[Transform3D] = []
	var height := 1.4 if ripe else 1.0
	var x := -size.x / 2.0
	while x < size.x / 2.0:
		var z := -size.y / 2.0
		while z < size.y / 2.0:
			var jitter := Vector3(rng.randf_range(-0.12, 0.12), 0.06, rng.randf_range(-0.12, 0.12))
			var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(
				Vector3(1.0, height, 1.0) * rng.randf_range(0.8, 1.2)
			)
			spots.append(Transform3D(basis, Vector3(x, 0, z) + jitter))
			z += SPACING
		x += SPACING
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = clump_mesh(ripe)
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = Toon.vertex_color_material(0.0)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mmi


## Five leaning blades, darker at the foot and lighter at the tip.
static func clump_mesh(ripe := false) -> ArrayMesh:
	var parts: Array = []
	for i in 5:
		var yaw := TAU * i / 5.0
		var blade := CylinderMesh.new()
		blade.top_radius = 0.0
		blade.bottom_radius = 0.018
		blade.height = 0.5
		blade.radial_segments = 3
		blade.rings = 1
		blade.cap_top = false
		blade.cap_bottom = false
		var lean := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.28)
		var tint := (
			Color("c9a23a").lerp(Color("ecd27a"), float(i % 3) / 3.0)
			if ripe
			else Color("78b648").lerp(Color("b4d96a"), float(i % 3) / 3.0)
		)
		parts.append([blade, Transform3D(lean, lean * Vector3(0, 0.25, 0)), tint])
	return Toon.merge(parts)


func _box(size: Vector3, pos: Vector3, color: Color, outline: float) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = Toon.material(color, outline)
	mi.position = pos
	add_child(mi)
