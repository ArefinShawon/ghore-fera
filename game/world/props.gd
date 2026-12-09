class_name Props
extends RefCounted
## Spawns CC0 models from assets/models/quaternius with toon materials,
## scaled to a target height, standing on y = 0 and centred on x/z.

const DIR := "res://assets/models/quaternius/"

static var _fit_cache: Dictionary = {}


## outline: outline width in metres after scaling (0 for none).
static func spawn(model: String, height: float, outline := 0.0) -> Node3D:
	var scene: PackedScene = load(DIR + model + ".glb")
	var inner: Node3D = scene.instantiate()
	var fit: Array = _fit(model, inner)
	var aabb: AABB = fit[0]
	var s := height / aabb.size.y
	inner.scale = Vector3.ONE * s
	var base := aabb.get_center()
	base.y = aabb.position.y
	inner.position = -base * s
	for mi: MeshInstance3D in inner.find_children("*", "MeshInstance3D", true, false):
		# Outline width is in mesh space, so undo every scale above the mesh.
		var mesh_scale := _chain(mi, inner).basis.get_scale().x * s
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i) as BaseMaterial3D
			if src:
				mi.set_surface_override_material(i, Toon.from_standard(src, outline / mesh_scale))
	var root := Node3D.new()
	root.name = model
	root.add_child(inner)
	return root


## Size of a model once spawned at `height`.
static func size_of(model: String, height: float) -> Vector3:
	var inner: Node3D = (load(DIR + model + ".glb") as PackedScene).instantiate()
	var aabb: AABB = _fit(model, inner)[0]
	inner.free()
	return aabb.size * (height / aabb.size.y)


## Unscaled bounds of a model, from node transforms (works outside the tree).
static func _fit(model: String, inner: Node3D) -> Array:
	if _fit_cache.has(model):
		return _fit_cache[model]
	var aabb := AABB()
	var first := true
	for mi: MeshInstance3D in inner.find_children("*", "MeshInstance3D", true, false):
		var b := _chain(mi, inner) * mi.mesh.get_aabb()
		aabb = b if first else aabb.merge(b)
		first = false
	_fit_cache[model] = [aabb]
	return _fit_cache[model]


## Transform of `node` relative to `top`.
static func _chain(node: Node3D, top: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != top:
		xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


## Many copies of one model as MultiMesh (one draw per surface).
## Each transform places a copy that `spawn` would have built at that spot.
static func scatter(
	model: String, height: float, placements: Array[Transform3D], shadows := true
) -> Node3D:
	var template := spawn(model, height)
	var inner: Node3D = template.get_child(0)
	var root := Node3D.new()
	root.name = model + "_scatter"
	for mi: MeshInstance3D in inner.find_children("*", "MeshInstance3D", true, false):
		var local := inner.transform * _chain(mi, inner)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.instance_count = placements.size()
		for i in placements.size():
			mm.set_instance_transform(i, placements[i] * local)
		# MultiMesh has no per-surface override, so bake materials into a copy.
		var mesh := mi.mesh.duplicate() as Mesh
		for s in mesh.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat:
				mesh.surface_set_material(s, mat)
		mm.mesh = mesh
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		if not shadows:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mmi)
	template.free()
	return root
