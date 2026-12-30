shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://scripts/characters/people_light.gdshaderinc"

// A dagger of black glass in the light of the street: dark flats that catch the lamps and a bright
// edge. Vertex colour: R = the edge of the blade, G = the grip.
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;

varying vec3 world_pos;
varying vec3 world_n;
varying vec4 lamp;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = MODEL_NORMAL_MATRIX * NORMAL;
	lamp = lamps_at(world_pos);
}

void fragment() {
	vec3 eye = normalize(CAMERA_POSITION_WORLD - world_pos);
	vec3 n = normalize(world_n);
	n *= dot(n, eye) < 0.0 ? -1.0 : 1.0;
	float tone = texture(brush, UV).r - 0.5;
	float glass = 1.0 - COLOR.g;
	vec3 base = mix(vec3(0.020, 0.025, 0.036), vec3(0.11, 0.072, 0.050), COLOR.g);
	vec3 color = light_person(base, n, world_pos, eye, lamp, tone, glass, 1.0);
	float edge = smoothstep(0.62, 0.90, COLOR.r + tone * 0.12) * glass;
	color += edge * (paint_sky * 2.6 + paint_sun * 0.5 + paint_lamp * lamp.w * 0.7);
	ALBEDO = color_out(color);
}
