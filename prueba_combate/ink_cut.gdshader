shader_type spatial;
// The ground of the three drawings of the last blow (ink_cut.gd): heavy speed lines that run into the blow, one
// cut from side to side of the picture and what flies off it.
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform float seed = 0.0;
uniform float tilt = 0.4;     // rad, of the cut
uniform float wide = 0.05;    // of the cut, in screen heights
uniform float hollow = 0.36;  // where the lines stop, from the blow
uniform vec3 ground = vec3(0.007, 0.009, 0.022);
uniform vec3 stroke = vec3(0.72, 0.78, 0.86);
uniform vec3 blood = vec3(0.50, 0.014, 0.008);

float dice(float n) {
	return fract(sin(n * 91.7 + seed * 3.1) * 43758.5453);
}

float lines(vec2 p, float many, float turn) {
	float r = length(p * vec2(0.80, 1.0));
	float k = (atan(p.y, p.x) / TAU + 0.5) * many + turn;
	float c = mod(floor(k), many);
	float from = hollow * (0.75 + 0.9 * dice(c));
	float hairs = texture(brush, vec2(r * 0.5 + dice(c), fract(k) * 0.9 + c * 0.37)).r - 0.5;
	float fat = mix(0.16, 0.52, dice(c + 11.0)) * smoothstep(from, from + 0.45, r) * step(0.30, dice(c + 3.0));
	return smoothstep(0.02, -0.02, abs(fract(k) - 0.5) - fat + hairs * 0.20) * step(from, r);
}

// Along x the cut, thin at both ends and torn where the brush runs dry.
float cut(vec2 q) {
	float along = clamp(q.x / 1.05 * 0.5 + 0.5, 0.0, 1.0);
	float hairs = texture(brush, vec2(q.x * 0.55 + seed * 0.13, q.y * 5.0)).r - 0.5;
	float fat = wide * pow(sin(along * PI), 0.55) * (1.0 - 0.45 * along);
	return smoothstep(0.004, -0.004, abs(q.y + 0.05 * q.x * q.x) - fat + hairs * wide * 0.9);
}

float drops(vec2 q) {
	float got = 0.0;
	for (int i = 0; i < 26; i++) {
		float n = float(i) + 40.0;
		float far = 0.10 + 0.85 * dice(n) * dice(n + 60.0);
		float turn = (dice(n + 20.0) - 0.5) * 1.5;
		vec2 at = vec2(cos(turn), sin(turn)) * far;
		vec2 d = q - at;
		d = vec2(dot(d, normalize(at)) * 0.42, dot(d, normalize(vec2(-at.y, at.x))));  // drawn out the way they fly
		got = max(got, step(length(d), 0.004 + 0.016 * dice(n + 80.0) * (1.2 - far)));
	}
	return got;
}

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

void fragment() {
	vec2 p = (SCREEN_UV - vec2(0.5)) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, -1.0);
	vec2 q = vec2(cos(tilt) * p.x + sin(tilt) * p.y, cos(tilt) * p.y - sin(tilt) * p.x);
	vec3 paper = ground * (0.86 + 0.28 * texture(brush, SCREEN_UV * vec2(1.1, 0.7)).r);
	vec3 c = mix(paper, stroke, max(lines(p, 41.0, 0.0), lines(p, 67.0, 0.37)));
	ALBEDO = color_out(mix(c, blood, max(cut(q), drops(q))));
	ALPHA = 1.0;
}
