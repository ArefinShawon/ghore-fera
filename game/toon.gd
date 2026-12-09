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
