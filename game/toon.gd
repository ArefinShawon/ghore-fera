class_name Toon
extends RefCounted
## Builds toon materials with an optional outline pass.

const TOON_SHADER := preload("res://shaders/toon.gdshader")
const OUTLINE_SHADER := preload("res://shaders/outline.gdshader")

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
