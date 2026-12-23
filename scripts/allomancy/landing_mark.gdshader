shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// Where you will land: a circle painted with one turn of the brush, and a second one that
// closes onto it when the landing is going to hurt (S-PE-03 timing).

uniform sampler2D strokes : filter_linear_mipmap, repeat_disable;
uniform vec4 color : source_color = vec4(1.0);
uniform vec4 timing : source_color = vec4(0.0);
uniform float timing_radius = 0.0;  // in rings; 0 = none
uniform float turn = 0.0;

const float SPAN = 4.2;  // half of the card, in rings

float circle(vec2 at, float radius, float width, float start, float row) {
	float r = length(at);
	float u = fract(atan(at.y, at.x) / TAU + start);
	float v = (r - radius * (1.0 + 0.06 * (u - 0.5))) / width + 0.5;
	// Explicit gradients: the seam of the circle would jump to the smallest mip.
	vec2 px = vec2(fwidth(r));
	float a = textureGrad(strokes, vec2(u, (clamp(v, 0.03, 0.97) + row) / 8.0), vec2(px.x / max(r, 0.05) / TAU, 0.0), vec2(0.0, px.y / width / 8.0)).a;
	return a * step(abs(v - 0.5), 0.5);
}

void fragment() {
	vec2 at = (UV - 0.5) * 2.0 * SPAN;
	float mark = circle(at, 1.0, 0.24, turn, 3.0) + circle(at, 0.42, 0.10, turn + 0.4, 1.0) * 0.8;
	vec4 ink = vec4(color_in(color.rgb), color.a) * clamp(mark, 0.0, 1.0);
	float closing = timing_radius > 0.0 ? circle(at, timing_radius, 0.13, turn + 0.7, 4.0) : 0.0;
	vec4 ring = vec4(color_in(timing.rgb), timing.a) * closing;
	float solid = clamp(ink.a + ring.a, 0.0, 1.0);
	vec3 paint = ink.a >= ring.a ? color_in(color.rgb) : color_in(timing.rgb);
	ALBEDO = color_out(paint) * solid * 0.9;
	ALPHA = solid * 0.8;
}
