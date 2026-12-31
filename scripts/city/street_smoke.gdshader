shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://scripts/characters/people_light.gdshaderinc"

// Smoke of the chimneys (street_touch.gd): the painted puffs of effects.png, that grow, drift and go.
// Each card lives in this vertex shader. It opens where you fly through it.

uniform sampler2D sheet : filter_linear_mipmap;
uniform vec4 path[8];
uniform bool path_open = false;
uniform float forges = 1.0;  // how hard they burn at this hour (street_ash.gd)

varying flat float cover;
varying flat vec3 around;
const vec3 WIND = vec3(1.15, 0.0, 0.45);

void vertex() {
	// INSTANCE_CUSTOM: phase, size, seconds of life, row of the sheet.
	vec3 mouth = MODEL_MATRIX[3].xyz;
	float size = INSTANCE_CUSTOM.y;
	float life = INSTANCE_CUSTOM.z;
	float age = fract(TIME / life + INSTANCE_CUSTOM.x);
	float turn = floor(TIME / life + INSTANCE_CUSTOM.x) * 2.4 + INSTANCE_CUSTOM.x * 40.0;
	float s = age * life;
	vec3 place = mouth + vec3(0.0, size * (0.75 * s - 0.018 * s * s), 0.0) + WIND * s * (0.25 + age) * (0.6 + size * 0.25);
	place += vec3(sin(turn), 0.0, cos(turn)) * size * age * 0.9;
	float open = 0.0;
	if (path_open) {
		for (int i = 0; i < 8; i++) {
			vec3 away = place - path[i].xyz;
			float g = path[i].w * exp(-dot(away, away) / (16.0 + size * size * 4.0));
			place += normalize(away + vec3(0.001)) * g * (1.5 + size);
			open = max(open, g);
		}
	}
	float grown = size * (1.7 + age * 5.0);
	float roll = turn * 0.3 + age * 0.8;
	vec2 corner = mat2(vec2(cos(roll), sin(roll)), vec2(-sin(roll), cos(roll))) * VERTEX.xy * grown;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(place + INV_VIEW_MATRIX[0].xyz * corner.x + INV_VIEW_MATRIX[1].xyz * corner.y, 1.0)).xyz;
	UV = (UV + vec2(2.0 + floor(age * 4.99), INSTANCE_CUSTOM.w)) / 8.0;
	cover = smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.45, 1.0, age)) * (1.0 - open * 0.8) * forges;
	around = paint_sky * 0.8 + paint_ground * 0.35 + paint_sun * 0.22;
}

void fragment() {
	vec3 drawn = texture(sheet, UV).rgb;
	float a = drawn.g * cover * 0.5;
	ALBEDO = color_out(vec3(0.62, 0.60, 0.61) * around * (0.45 + 0.9 * drawn.r)) * a;
	ALPHA = a;
}
