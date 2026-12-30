shader_type spatial;
// The coin: struck copper that mirrors the painted city, sky above and streets below, with the
// sun and the lamps as broad strokes of light. `paint`: colour, alpha = how dull. `relief`: normals.
render_mode unshaded, shadows_disabled;
#include "res://scripts/characters/people_light.gdshaderinc"

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : filter_linear_mipmap_anisotropic;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform vec3 glow = vec3(0.0);
uniform float shade = 1.0;
uniform vec3 warm = vec3(1.0);

varying vec3 world_pos;
varying vec4 lamp;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lamp = lamps_at(world_pos);
}

float lobe(vec3 r, vec3 to, float dull) {
	float sharp = mix(420.0, 9.0, dull);
	return pow(max(dot(r, to), 0.0), sharp) * mix(4.5, 0.55, dull);
}

void fragment() {
	vec4 p = texture(paint, UV);
	vec3 base = color_in(p.rgb);
	vec3 m = texture(relief, UV).xyz * 2.0 - 1.0;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(normalize(TANGENT * m.x + BINORMAL * m.y + NORMAL * m.z), 0.0)).xyz);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - world_pos);
	float tone = texture(brush, UV * 5.0).r - 0.5;
	vec3 r = reflect(-eye, n);
	vec3 lamp_dir = normalize(lamp.xyz + vec3(0.0, 0.01, 0.0));
	vec3 around = mix(paint_ground * 0.8, paint_sky * 2.6, smoothstep(-0.30, 0.45, r.y + tone * 0.12));
	around += (paint_sun * 0.10 + paint_lamp * 0.035) * exp(-r.y * r.y * 9.0);
	around += paint_sun * (lobe(r, paint_sun_dir, p.a) + 0.22 * max(dot(n, paint_sun_dir), 0.0));
	around += paint_lamp * lamp.w * (lobe(r, lamp_dir, p.a) + 0.30 * max(dot(n, lamp_dir), 0.0));
	float graze = pow(1.0 - max(dot(n, eye), 0.0), 4.0);
	ALBEDO = color_out(mix(base * 1.9, vec3(1.0), graze * 0.5) * around * shade * warm + base * 0.02 + glow);
}
