// Toon (cel) shading: hard-edged light/shadow split plus a soft rim light.
// The shadow side is lit only by the environment's ambient light, which sets
// its tint. Works in the Mobile and Compatibility renderers.
shader_type spatial;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
uniform float shade_threshold : hint_range(-1.0, 1.0) = 0.05;
uniform float shade_softness : hint_range(0.0, 0.5) = 0.03;
uniform vec4 rim_color : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.35;
uniform float rim_width : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	ALBEDO = albedo.rgb * texture(albedo_texture, UV).rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float lit = smoothstep(shade_threshold - shade_softness, shade_threshold + shade_softness, ndotl);
	// ATTENUATION carries shadows; step it too so shadow edges stay crisp.
	float shadow = smoothstep(0.45, 0.55, ATTENUATION);
	lit *= shadow;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit;

	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim_mask = smoothstep(1.0 - rim_width - 0.02, 1.0 - rim_width + 0.02, rim) * lit;
	SPECULAR_LIGHT += rim_color.rgb * LIGHT_COLOR / PI * rim_mask * rim_strength;
}
