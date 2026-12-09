// Ground: swept packed-earth courtyard fading into grass, with worn patches
// and tone variation from world-space noise. One mesh, no textures.
// Lighting matches toon.gdshader so the ground sits with the props.
shader_type spatial;

uniform vec4 earth : source_color = vec4(0.85, 0.72, 0.53, 1.0);
uniform vec4 earth_dark : source_color = vec4(0.76, 0.6, 0.42, 1.0);
uniform vec4 grass : source_color = vec4(0.52, 0.71, 0.33, 1.0);
uniform vec4 grass_dark : source_color = vec4(0.38, 0.58, 0.26, 1.0);
uniform vec4 grass_dry : source_color = vec4(0.7, 0.72, 0.4, 1.0);
uniform vec2 yard_center = vec2(0.0, -1.0);
uniform float yard_radius = 12.5;
uniform float edge_noise = 3.0;
uniform float edge_soft = 1.2;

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

float fbm(vec2 p) {
	return noise(p) * 0.55 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.3 + 1.7) * 0.15;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	float d = length(p - yard_center) + (fbm(p * 0.25) - 0.5) * 2.0 * edge_noise;
	float grassy = smoothstep(yard_radius - edge_soft, yard_radius + edge_soft, d);
	// Tufts poking into the yard edge.
	grassy = max(grassy, step(0.78, noise(p * 1.7)) * smoothstep(yard_radius - 3.0, yard_radius, d));

	float wear = smoothstep(0.45, 0.75, fbm(p * 0.35 + 3.0));
	vec3 yard = mix(earth.rgb, earth_dark.rgb, wear * 0.7);
	yard *= 0.96 + 0.08 * noise(p * 6.0);

	float tone = fbm(p * 0.18 + 11.0);
	vec3 field = mix(grass_dark.rgb, grass.rgb, smoothstep(0.3, 0.7, tone));
	field = mix(field, grass_dry.rgb, smoothstep(0.62, 0.85, fbm(p * 0.09 + 5.0)) * 0.6);
	field *= 0.94 + 0.12 * noise(p * 5.0);

	ALBEDO = mix(yard, field, grassy);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}

#include "res://shaders/toon_light.gdshaderinc"
