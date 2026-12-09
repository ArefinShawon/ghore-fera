class_name Courtyard
extends Node3D
## The nanabari courtyard. House, pond and yard props are built here from
## primitives; plants come from CC0 model packs (see ASSETS.md).

const GROUND_SHADER := preload("res://shaders/ground.gdshader")
const WATER_SHADER := preload("res://shaders/water.gdshader")
const MUD_WALL := Color("cf9560")
const TIN := Color("a7b2b9")
const WOOD := Color("6b4a2e")
const LEAF := Color("3f7d3c")
const LEAF_LIGHT := Color("5f9c47")
const BRICK := Color("c0664a")


func _ready() -> void:
	_build_ground()
	_build_house(Vector3(0, 0, -9))
	_build_haystack(Vector3(-7.5, 0, -5.5))
	for p: Vector3 in [Vector3(3.3, 0.5, -6.9), Vector3(3.9, 0.5, -7.2), Vector3(3.6, 0.5, -6.4)]:
		_build_pot(p)
	_build_pond(Vector3(11, 0, 5))
	_build_mango_tree(Vector3(-10, 0, 3), 6.5, 0.4)
	_build_mango_tree(Vector3(-16, 0, -12), 7.5, 2.1)
	_build_mango_tree(Vector3(15, 0, -14), 7.0, 4.0)
	for p in [Vector3(7, 0, -11), Vector3(9, 0, -9), Vector3(-6, 0, 10)]:
		_build_banana(p)
	_build_palms()
	_build_bushes()
	_build_fence()
	_merge_static_parts()


func _build_ground() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	plane.subdivide_width = 1
	plane.subdivide_depth = 1
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	var mat := ShaderMaterial.new()
	mat.shader = GROUND_SHADER
	mat.set_shader_parameter("rim_strength", 0.0)
	mi.material_override = mat
	add_child(mi)
	var shape := BoxShape3D.new()
	shape.size = Vector3(120, 0.2, 120)
	_add_collider(shape, Vector3(0, -0.1, 0))


## Mud house on a raised plinth: corrugated tin gable roof, open veranda
## (baranda) on wooden posts at the front.
func _build_house(at: Vector3) -> void:
	_add_box(Vector3(10, 0.5, 6.6), at + Vector3(0, 0.25, 0), Color("b9845a"), true)
	_add_box(Vector3(10.04, 0.08, 6.64), at + Vector3(0, 0.46, 0), Color("a3714b"), false, 0.0)
	var wall_c := at + Vector3(0, 1.8, -0.9)
	_add_box(Vector3(9, 2.6, 4.4), wall_c, MUD_WALL, true)
	# Darker hand-plastered band along the foot of the walls.
	_add_box(Vector3(9.04, 0.45, 4.44), at + Vector3(0, 0.72, -0.9), Color("b27a4c"), false, 0.0)
	for side: float in [-1.0, 1.0]:
		var gable := MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(4.4, 1.3, 0.25)
		gable.mesh = prism
		gable.material_override = Toon.material(MUD_WALL, 0.02)
		gable.position = at + Vector3(side * 4.4, 3.75, -0.9)
		gable.rotation.y = PI / 2.0
		add_child(gable)

	# Door with frame, barred window with shutters.
	var front := at.z + 1.3
	_add_box(
		Vector3(1.4, 2.2, 0.12), Vector3(at.x - 1.0, at.y + 1.6, front + 0.04), WOOD, false, 0.012
	)
	_add_box(
		Vector3(1.1, 1.95, 0.1),
		Vector3(at.x - 1.0, at.y + 1.5, front + 0.08),
		Color("4a3020"),
		false,
		0.0
	)
	_add_box(
		Vector3(0.04, 1.9, 0.04), Vector3(at.x - 1.0, at.y + 1.5, front + 0.14), WOOD, false, 0.0
	)
	_add_box(
		Vector3(1.4, 1.0, 0.1),
		Vector3(at.x + 2.5, at.y + 2.0, front + 0.04),
		Color("2e2018"),
		false,
		0.012
	)
	for i in 5:
		var x := at.x + 2.5 - 0.5 + i * 0.25
		_add_box(Vector3(0.05, 0.95, 0.05), Vector3(x, at.y + 2.0, front + 0.1), WOOD, false, 0.0)
	for side: float in [-1.0, 1.0]:
		var shutter := _add_box(
			Vector3(0.65, 1.0, 0.06),
			Vector3(at.x + 2.5 + side * 1.05, at.y + 2.0, front + 0.3),
			Color("3d6b8a"),
			false,
			0.01
		)
		shutter.rotation.y = side * -0.6

	# Veranda posts along the front edge of the plinth.
	for x: float in [-4.6, -1.6, 1.6, 4.6]:
		_add_cylinder(0.09, 0.11, 2.5, at + Vector3(x, 1.75, 3.0), WOOD, true, 0.012)

	_build_tin_roof(at + Vector3(0, 0, -0.1))


func _build_tin_roof(at: Vector3) -> void:
	var run := 3.5
	var drop := 1.9
	var ridge_y := 4.95
	var angle := atan2(drop, run)
	var length := sqrt(run * run + drop * drop) + 0.15
	var mat := Toon.material(Color.WHITE, 0.0).duplicate() as ShaderMaterial
	mat.set_shader_parameter("albedo_texture", _corrugation_texture())
	mat.set_shader_parameter("albedo", TIN)
	for side: float in [-1.0, 1.0]:
		var slope := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(10.8, 0.06, length)
		slope.mesh = box
		slope.material_override = mat
		slope.rotation.x = side * angle
		slope.position = at + Vector3(0, ridge_y - drop / 2.0, side * run / 2.0)
		add_child(slope)
	_add_box(
		Vector3(10.9, 0.12, 0.3), at + Vector3(0, ridge_y + 0.04, 0), Color("8d979d"), false, 0.015
	)


## Light/dark stripes for corrugated sheet, plus faint rust streaks.
func _corrugation_texture() -> ImageTexture:
	var w := 384
	var h := 32
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	for x in w:
		var wave := 0.5 + 0.5 * sin(x * TAU / 6.0)
		for y in h:
			var rust := 0.0
			if (x * 7 + 3) % 53 < 4:
				rust = 0.18 * (float(y) / h)
			var v := 0.82 + 0.18 * wave
			img.set_pixel(x, y, Color(v, v - rust * 0.6, v - rust))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _build_haystack(at: Vector3) -> void:
	var straw := Color("d8b45a")
	_add_cylinder(0.1, 0.12, 4.2, at + Vector3(0, 2.1, 0), Color("8a6a3e"), true, 0.0)
	_add_cylinder(1.25, 1.5, 1.6, at + Vector3(0, 0.8, 0), straw, false, 0.025)
	var cap := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.05
	cone.bottom_radius = 1.4
	cone.height = 1.5
	cone.radial_segments = 24
	cap.mesh = cone
	cap.material_override = Toon.material(straw.darkened(0.06), 0.025)
	cap.position = at + Vector3(0, 2.35, 0)
	add_child(cap)


## Clay kolshi (water pot).
func _build_pot(at: Vector3) -> void:
	var clay := Color("b5553a")
	_add_sphere(0.28, at + Vector3(0, 0.26, 0), clay, 0.012)
	_add_cylinder(0.11, 0.14, 0.14, at + Vector3(0, 0.56, 0), clay.darkened(0.08), false, 0.01)


func _build_pond(at: Vector3) -> void:
	# Muddy bank, then water a touch lower.
	_add_cylinder(6.8, 7.2, 0.1, at + Vector3(0, 0.0, 0), Color("a88a5c"), false, 0.0)
	var water := CylinderMesh.new()
	water.top_radius = 6.0
	water.bottom_radius = 6.0
	water.height = 0.12
	water.radial_segments = 48
	var mi := MeshInstance3D.new()
	mi.mesh = water
	var mat := ShaderMaterial.new()
	mat.shader = WATER_SHADER
	mat.set_shader_parameter("center", Vector2(at.x, at.z))
	mat.set_shader_parameter("rim_strength", 0.0)
	mi.material_override = mat
	mi.position = at + Vector3(0, 0.0, 0)
	add_child(mi)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 5.6
	cyl.height = 2.0
	shape.shape = cyl
	body.add_child(shape)
	body.position = at
	add_child(body)
	# Brick ghat: steps going down into the water on the yard side.
	for i in 4:
		var x := -6.9 + i * 0.5
		_add_box(
			Vector3(0.5, 0.26 - i * 0.06, 2.4),
			at + Vector3(x, (0.26 - i * 0.06) / 2.0, 0),
			BRICK,
			false,
			0.01
		)
	for side: float in [-1.0, 1.0]:
		_add_box(
			Vector3(2.2, 0.4, 0.3),
			at + Vector3(-6.0, 0.2, side * 1.35),
			BRICK.darkened(0.1),
			false,
			0.01
		)


func _build_mango_tree(at: Vector3, height: float, yaw: float) -> void:
	var tree := Props.spawn("tree_round", height, 0.03)
	tree.position = at
	tree.rotation.y = yaw
	add_child(tree)
	var trunk := CylinderShape3D.new()
	trunk.radius = 0.4
	trunk.height = 3.0
	_add_collider(trunk, at + Vector3(0, 1.5, 0))


func _build_banana(at: Vector3) -> void:
	_add_cylinder(0.14, 0.22, 2.2, at + Vector3(0, 1.1, 0), Color("9db56a"), true, 0.01)
	var leaf_mesh := SphereMesh.new()
	leaf_mesh.radius = 1.0
	leaf_mesh.height = 2.0
	leaf_mesh.radial_segments = 12
	leaf_mesh.rings = 6
	# yaw, droop (rad), length: arching leaves plus one young upright leaf.
	var leaves := [
		[0.3, 0.55, 1.25],
		[1.5, 0.7, 1.15],
		[2.6, 0.45, 1.3],
		[3.7, 0.8, 1.1],
		[4.9, 0.6, 1.2],
		[0.9, -0.9, 0.7]
	]
	for spec: Array in leaves:
		var pivot := Node3D.new()
		pivot.position = at + Vector3(0, 2.15, 0)
		pivot.rotation = Vector3(spec[1], spec[0], 0)
		add_child(pivot)
		var leaf := MeshInstance3D.new()
		leaf.mesh = leaf_mesh
		leaf.material_override = Toon.material(Color("5a9c3f"), 0.0)
		leaf.scale = Vector3(0.42, 0.03, spec[2])
		leaf.position = Vector3(0, 0, spec[2] * 0.95)
		pivot.add_child(leaf)


func _build_palms() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var spots: Array[Transform3D] = []
	for i in 10:
		var a := TAU * i / 10.0 + rng.randf_range(-0.12, 0.12)
		var r := rng.randf_range(28.0, 36.0)
		spots.append(_placement(Vector3(cos(a) * r, 0, sin(a) * r), rng, 0.8, 1.2))
	for p: Vector3 in [Vector3(18.5, 0, 1.0), Vector3(17.0, 0, 11.5), Vector3(6.5, 0, 13.0)]:
		spots.append(_placement(p, rng, 0.9, 1.1))
	add_child(Props.scatter("palm", 8.0, spots))
	for i in range(10, spots.size()):
		var trunk := CylinderShape3D.new()
		trunk.radius = 0.35
		trunk.height = 3.0
		_add_collider(trunk, spots[i].origin + Vector3(0, 1.5, 0))


## Shrubs along the edge of the swept yard, flowering bushes by the house.
func _build_bushes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var spots: Array[Transform3D] = []
	for i in 22:
		var a := rng.randf_range(0.0, TAU)
		var r := rng.randf_range(13.5, 17.0)
		var p := Vector3(cos(a) * r, 0, sin(a) * r - 1.0)
		if p.distance_to(Vector3(11, 0, 5)) < 7.5:
			continue  # keep the pond bank clear
		spots.append(_placement(p, rng, 0.7, 1.4))
	add_child(Props.scatter("bushes", 0.9, spots, false))
	var flowers: Array[Transform3D] = []
	for p: Vector3 in [Vector3(-5.6, 0, -5.2), Vector3(5.8, 0, -5.0), Vector3(-6.8, 0, 7.2)]:
		flowers.append(_placement(p, rng, 0.9, 1.1))
	add_child(Props.scatter("bush_flowers", 1.3, flowers, false))


## Rail fence behind the house.
func _build_fence() -> void:
	var spots: Array[Transform3D] = []
	var length := Props.size_of("fence_rail", 1.1).x
	var x := -18.0
	while x < 18.0:
		spots.append(Transform3D(Basis.IDENTITY, Vector3(x + length / 2.0, 0, -17.5)))
		x += length
	add_child(Props.scatter("fence_rail", 1.1, spots))


func _placement(at: Vector3, rng: RandomNumberGenerator, min_s: float, max_s: float) -> Transform3D:
	var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(
		Vector3.ONE * rng.randf_range(min_s, max_s)
	)
	return Transform3D(basis, at)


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
	mesh.radial_segments = 12
	mesh.rings = 6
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


## Folds the many small flat-coloured parts (house, ghat, pots, haystack) into
## one vertex-coloured mesh per outline width, so they draw in a few calls.
## Textured, animated or scripted parts keep their own nodes.
func _merge_static_parts() -> void:
	var groups := {}
	for child in get_children():
		var mi := child as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var mat := mi.material_override as ShaderMaterial
		if mat == null or mat.shader != Toon.TOON_SHADER:
			continue
		if mat.get_shader_parameter("albedo_texture") != null:
			continue
		var outline := 0.0
		if mat.next_pass is ShaderMaterial:
			outline = (mat.next_pass as ShaderMaterial).get_shader_parameter("outline_width")
		var key := str(outline)
		if not groups.has(key):
			groups[key] = {"outline": outline, "parts": [], "nodes": []}
		groups[key]["parts"].append([mi.mesh, mi.transform, mat.get_shader_parameter("albedo")])
		groups[key]["nodes"].append(mi)
	for key: String in groups:
		var g: Dictionary = groups[key]
		var merged := MeshInstance3D.new()
		merged.name = "Merged_" + key
		merged.mesh = Toon.merge(g["parts"])
		merged.material_override = Toon.vertex_color_material(g["outline"])
		add_child(merged)
		for node: MeshInstance3D in g["nodes"]:
			node.queue_free()
