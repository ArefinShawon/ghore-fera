// Pond water: deep centre, lighter shallows near the bank, drifting ripple
// streaks and a bright rim at grazing angles. Opaque for mobile.
shader_type spatial;

uniform vec4 deep : source_color = vec4(0.13, 0.4, 0.45, 1.0);
uniform vec4 shallow : source_color = vec4(0.36, 0.62, 0.58, 1.0);
uniform vec4 streak : source_color = vec4(0.78, 0.9, 0.88, 1.0);
uniform vec2 center = vec2(0.0);
uniform float radius = 6.0;

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	float edge = clamp(length(p - center) / radius, 0.0, 1.0);
	vec3 col = mix(deep.rgb, shallow.rgb, smoothstep(0.55, 1.0, edge));
	float n = noise(p * 0.9 + vec2(TIME * 0.12, TIME * 0.05))
		+ 0.5 * noise(p * 2.3 - vec2(TIME * 0.2, -TIME * 0.1));
	float streaks = smoothstep(1.05, 1.18, n);
	col = mix(col, streak.rgb, streaks * 0.55);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	col = mix(col, streak.rgb, fres * 0.35);
	ALBEDO = col;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}

#include "res://shaders/toon_light.gdshaderinc"
