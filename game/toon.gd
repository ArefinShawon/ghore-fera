class_name Toon
extends RefCounted
## Builds toon materials with an optional outline pass.

const TOON_SHADER := preload("res://shaders/toon.gdshader")
const OUTLINE_SHADER := preload("res://shaders/outline.gdshader")
const CUTOUT_SHADER := preload("res://shaders/toon_cutout.gdshader")

static var _cache: Dictionary = {}


static func material(color: Color, outline_width: float = 0.02) -> ShaderMaterial:
	var key := "%s|%s" % [color.to_html(), outline_width]
	if _cache.has(key):
		return _cache[key]
	var mat := ShaderMaterial.new()
	mat.shader = TOON_SHADER
	mat.set_shader_parameter("albedo", color)
	if outline_width > 0.0:
		var outline := ShaderMaterial.new()
		outline.shader = OUTLINE_SHADER
		outline.set_shader_parameter("outline_width", outline_width)
		mat.next_pass = outline
	_cache[key] = mat
	return mat


## Toon version of an imported model's material: keeps its colour and texture.
## Materials with any transparency become alpha-cutout cards without outline.
static func from_standard(src: BaseMaterial3D, outline_width: float = 0.0) -> ShaderMaterial:
	var key := "std|%d|%s" % [src.get_instance_id(), outline_width]
	if _cache.has(key):
		return _cache[key]
	var cutout := src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
	var mat := ShaderMaterial.new()
	mat.shader = CUTOUT_SHADER if cutout else TOON_SHADER
	mat.set_shader_parameter("albedo", src.albedo_color)
	if src.albedo_texture:
		mat.set_shader_parameter("albedo_texture", src.albedo_texture)
	if outline_width > 0.0 and not cutout:
		var outline := ShaderMaterial.new()
		outline.shader = OUTLINE_SHADER
		outline.set_shader_parameter("outline_width", outline_width)
		mat.next_pass = outline
	_cache[key] = mat
	return mat


## White toon material that takes its colour from the mesh's vertex colours.
static func vertex_color_material(outline_width: float = 0.02) -> ShaderMaterial:
	var key := "vc|%s" % outline_width
	if _cache.has(key):
		return _cache[key]
	var mat := material(Color.WHITE, outline_width).duplicate() as ShaderMaterial
	mat.set_shader_parameter("use_vertex_color", true)
	_cache[key] = mat
	return mat


## Merges primitive parts into one mesh with per-vertex colours, so a figure
## made of many parts draws in one call (plus one outline pass).
## parts: [[mesh: Mesh, transform: Transform3D, color: Color], ...]
static func merge(parts: Array) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for p: Array in parts:
		var arr: Array = (p[0] as Mesh).surface_get_arrays(0)
		var xf: Transform3D = p[1]
		var base := verts.size()
		var nb := xf.basis.inverse().transposed()
		for v: Vector3 in arr[Mesh.ARRAY_VERTEX]:
			verts.append(xf * v)
			# Shaders read vertex colours as linear; part colours are authored in sRGB.
			colors.append((p[2] as Color).srgb_to_linear())
		for n: Vector3 in arr[Mesh.ARRAY_NORMAL]:
			norms.append((nb * n).normalized())
		for i: int in arr[Mesh.ARRAY_INDEX]:
			indices.append(base + i)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = norms
	out[Mesh.ARRAY_COLOR] = colors
	out[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return mesh
