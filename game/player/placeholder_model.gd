class_name PlaceholderModel
extends RefCounted
## Toon-shaded stand-in figure for the boy or girl until the VRoid models arrive.
## Faces +Z.

const SKIN := Color("e8b48e")
const HAIR := Color("241a2c")


static func build(gender: String, outfit: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "Model"
	if gender == "boy":
		_part(root, _capsule(0.27, 0.62), Vector3(0, 0.95, 0), outfit)
		_part(root, _capsule(0.12, 0.62), Vector3(-0.12, 0.33, 0), Color("e9dcc0"))
		_part(root, _capsule(0.12, 0.62), Vector3(0.12, 0.33, 0), Color("e9dcc0"))
		_part(root, _sphere(0.22), Vector3(0, 1.45, 0), SKIN)
		_part(root, _sphere(0.235, 0.75), Vector3(0, 1.52, -0.04), HAIR)
	else:
		_part(root, _capsule(0.3, 1.0), Vector3(0, 0.75, 0), outfit)
		_part(root, _capsule(0.1, 0.5), Vector3(-0.1, 0.22, 0), Color("f4e6c8"))
		_part(root, _capsule(0.1, 0.5), Vector3(0.1, 0.22, 0), Color("f4e6c8"))
		_part(root, _sphere(0.22), Vector3(0, 1.43, 0), SKIN)
		_part(root, _sphere(0.24), Vector3(0, 1.46, -0.05), HAIR)
		_part(root, _capsule(0.06, 0.55), Vector3(0, 1.08, -0.25), HAIR)
		_part(root, _sphere(0.05), Vector3(0, 0.82, -0.26), Color("d33b3b"))
	return root


static func _capsule(r: float, h: float) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = 16
	m.rings = 6
	return m


static func _sphere(r: float, h_scale := 1.0) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0 * h_scale
	m.radial_segments = 16
	m.rings = 8
	return m


static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, tilt := 0.0) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.z = tilt
	mi.material_override = Toon.material(color, 0.015)
	parent.add_child(mi)
