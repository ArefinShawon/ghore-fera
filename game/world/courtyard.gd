class_name Courtyard
extends Node3D
## Week-1 greybox of the nanabari courtyard, built from primitives.
## Replaced by real assets in week 3.

const EARTH := Color("d9b886")
const GRASS := Color("8dbb5a")
const MUD_WALL := Color("cf9560")
const TIN := Color("a7b2b9")
const WOOD := Color("6b4a2e")
const LEAF := Color("3f7d3c")
const LEAF_LIGHT := Color("5f9c47")
const WATER := Color("3f8fb5")
const BRICK := Color("c0664a")


func _ready() -> void:
	_add_box(Vector3(120, 0.2, 120), Vector3(0, -0.12, 0), GRASS, true, 0.0)
	_add_cylinder(14.0, 14.0, 0.06, Vector3(0, -0.01, 0), EARTH, false, 0.0)
	_build_house(Vector3(0, 0, -9))
	_build_pond(Vector3(11, 0, 5))
	_build_mango_tree(Vector3(-10, 0, 3))
	_build_mango_tree(Vector3(-16, 0, -12))
	for p in [Vector3(7, 0, -11), Vector3(9, 0, -9), Vector3(-6, 0, 10)]:
		_build_banana(p)
	_build_vegetable_plot(Vector3(-3, 0, 9))
	for i in 8:
		var a := TAU * i / 8.0
		_build_palm(Vector3(cos(a) * 34.0, 0, sin(a) * 34.0))


func _build_house(at: Vector3) -> void:
	_add_box(Vector3(10, 0.5, 6.5), at + Vector3(0, 0.25, 0), Color("b9845a"), true)
	_add_box(Vector3(9, 2.8, 5.0), at + Vector3(0, 1.9, -0.4), MUD_WALL, true)
	_add_box(Vector3(1.1, 2.0, 0.1), at + Vector3(-1.0, 1.5, 2.12), WOOD, false, 0.01)
	_add_box(Vector3(1.3, 0.9, 0.1), at + Vector3(2.5, 2.0, 2.12), Color("3e2a1c"), false, 0.01)
	var roof := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(10.5, 1.8, 6.8)
	roof.mesh = prism
	roof.material_override = Toon.material(TIN, 0.03)
	roof.position = at + Vector3(0, 4.2, -0.4)
	add_child(roof)


func _build_pond(at: Vector3) -> void:
	_add_cylinder(6.6, 6.6, 0.1, at + Vector3(0, 0.0, 0), Color("7fb257"), false, 0.0)
	_add_cylinder(6.0, 6.0, 0.12, at + Vector3(0, 0.02, 0), WATER, false, 0.0)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 5.6
	cyl.height = 2.0
	shape.shape = cyl
	body.add_child(shape)
	body.position = at
	add_child(body)
	for i in 3:
		_add_box(
			Vector3(2.4, 0.2, 0.7),
			at + Vector3(-6.2 + i * 0.5, 0.1 + i * 0.0, -0.8 + i * 0.7),
			BRICK,
			false
		)


func _build_mango_tree(at: Vector3) -> void:
	_add_cylinder(0.3, 0.45, 3.6, at + Vector3(0, 1.8, 0), WOOD, true)
	_add_sphere(2.8, at + Vector3(0, 4.8, 0), LEAF)
	_add_sphere(2.0, at + Vector3(1.8, 4.2, 0.8), LEAF)
	_add_sphere(1.8, at + Vector3(-1.6, 4.4, -0.6), LEAF_LIGHT)


func _build_banana(at: Vector3) -> void:
	_add_cylinder(0.18, 0.25, 2.4, at + Vector3(0, 1.2, 0), Color("9db56a"), true)
	for i in 4:
		var leaf := _add_box(
			Vector3(0.5, 0.05, 2.2), at + Vector3(0, 2.5, 0), Color("5fa04a"), false, 0.01
		)
		leaf.rotation = Vector3(deg_to_rad(-25), TAU * i / 4.0, 0)
		leaf.position += leaf.basis.z * 0.9


func _build_vegetable_plot(at: Vector3) -> void:
	for row in 3:
		var z := row * 1.2
		_add_box(Vector3(5, 0.3, 0.7), at + Vector3(0, 0.15, z), Color("8b5e3c"), false)
		for c in 6:
			_add_sphere(0.28, at + Vector3(-2.1 + c * 0.84, 0.45, z), Color("5fa548"), 0.0)


func _build_palm(at: Vector3) -> void:
	_add_cylinder(0.25, 0.35, 9.0, at + Vector3(0, 4.5, 0), Color("8a7a5a"), false, 0.0)
	_add_sphere(2.2, at + Vector3(0, 9.4, 0), Color("6f9e5a"), 0.0)


func _add_box(
	size: Vector3, pos: Vector3, color: Color, collide: bool, outline := 0.02
) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := _add_mesh(mesh, pos, color, outline)
	if collide:
		var shape := BoxShape3D.new()
		shape.size = size
		_add_collider(shape, pos)
	return mi


func _add_cylinder(
	top: float,
	bottom: float,
	height: float,
	pos: Vector3,
	color: Color,
	collide: bool,
	outline := 0.02
) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 24
	_add_mesh(mesh, pos, color, outline)
	if collide:
		var shape := CylinderShape3D.new()
		shape.radius = maxf(top, bottom)
		shape.height = height
		_add_collider(shape, pos)


func _add_sphere(r: float, pos: Vector3, color: Color, outline := 0.03) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = 20
	mesh.rings = 10
	_add_mesh(mesh, pos, color, outline)


func _add_mesh(mesh: Mesh, pos: Vector3, color: Color, outline: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = Toon.material(color, outline)
	mi.position = pos
	add_child(mi)
	return mi


func _add_collider(shape: Shape3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	body.position = pos
	add_child(body)
