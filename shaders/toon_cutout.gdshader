// Toon shading for leaf and grass cards: alpha-scissored, double-sided.
shader_type spatial;
render_mode cull_disabled;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	vec4 c = texture(albedo_texture, UV);
	ALBEDO = albedo.rgb * c.rgb;
	ALPHA = c.a * albedo.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	// Cards are lit from both faces; flip the normal on the back face.
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}

#include "res://shaders/toon_light.gdshaderinc"
