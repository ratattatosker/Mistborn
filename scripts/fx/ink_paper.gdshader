shader_type spatial;
// The ground of a painted frame (ink_frame.gd): one colour, with strokes of a dry brush in another that come
// in from the edges towards the blow.
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform vec2 at = vec2(0.5);  // the blow, on the screen
uniform float seed = 0.0;
uniform vec3 ground = vec3(0.007, 0.009, 0.022);
uniform vec3 stroke = vec3(0.72, 0.78, 0.86);
uniform vec3 blood = vec3(0.50, 0.014, 0.008);

float dice(float n) {
	return fract(sin(n * 91.7 + seed * 3.1) * 43758.5453);
}

float strokes(vec2 p, float many, float turn) {
	float r = length(p);
	float k = (atan(p.y, p.x) / TAU + 0.5) * many + turn;
	float c = mod(floor(k), many);
	float across = fract(k) - 0.5;
	float from = 0.34 + 0.15 * abs(sin(c / many * TAU * 2.5 + 1.0)) + 0.30 * dice(c) * dice(c + 5.0);
	float hairs = texture(brush, vec2(r * 0.6 + dice(c), across * 0.9 + c * 0.37)).r - 0.5;
	float wide = mix(0.12, 0.38, dice(c + 11.0)) * smoothstep(from - 0.02, from + 0.55, r);
	return smoothstep(0.02, -0.02, abs(across) - wide + hairs * 0.22) * step(from, r + hairs * 0.10);
}

// The crown of the blow: short strokes around it, one in blood and one not.
vec2 crown(vec2 p) {
	float r = length(p);
	float k = (atan(p.y, p.x) / TAU + 0.5) * 26.0;
	float c = floor(k);
	float t = (r - 0.075 - 0.03 * dice(c + 2.0)) / (0.05 + 0.13 * dice(c + 7.0));
	float wide = 0.0105 * pow(max(sin(clamp(t, 0.0, 1.0) * PI), 0.0), 0.7) * (0.7 + 0.6 * dice(c + 4.0));
	float hairs = texture(brush, vec2(r * 2.2, c * 0.37)).r - 0.5;
	float across = (fract(k) - 0.5 + 0.3 * (dice(c + 9.0) - 0.5)) * r * TAU / 26.0;
	return vec2(smoothstep(0.0012, -0.0012, abs(across) - wide + hairs * 0.006) * step(0.001, wide), mod(c, 2.0));
}

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

void fragment() {
	vec2 p = (SCREEN_UV - at) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float ink = max(strokes(p, 57.0, 0.0), strokes(p, 83.0, 0.37));
	vec3 paper = ground * (0.80 + 0.40 * texture(brush, SCREEN_UV * vec2(1.1, 0.7)).r);
	vec2 blow = crown(p);
	ALBEDO = color_out(mix(mix(paper, stroke, ink), blow.y > 0.5 ? blood : stroke, blow.x));
	ALPHA = 1.0;
}
