// Toon (cel) shading: hard-edged light/shadow split plus a soft rim light.
// The shadow side is lit only by the environment's ambient light, which sets
// its tint. Works in the Mobile and Compatibility renderers.
shader_type spatial;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
// Merged meshes carry each part's colour per vertex.
uniform bool use_vertex_color = false;

void fragment() {
	ALBEDO = albedo.rgb * texture(albedo_texture, UV).rgb;
	if (use_vertex_color) {
		ALBEDO *= COLOR.rgb;
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}

#include "res://shaders/toon_light.gdshaderinc"
