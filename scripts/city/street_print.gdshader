shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

// Prints in the ash (street_touch.gd): only where city_painted.gdshader lays ash, with its same sums.

uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform float clock = 0.0;
global uniform float paint_wet;
#include "res://scripts/characters/people_light.gdshaderinc"

varying vec3 world_pos;
varying flat float left;
varying flat vec3 around;
const float LASTS = 45.0;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float age = clock - INSTANCE_CUSTOM.x;
	left = 1.0 - smoothstep(LASTS * 0.6, LASTS, age);
	// The paving of the squares is painted a few cm over the ground you stand on: slide the print
	// towards the eye, to the same place on the screen.
	vec3 eye = INV_VIEW_MATRIX[3].xyz - world_pos;
	VERTEX += transpose(mat3(MODEL_MATRIX)) * eye * min(0.12 / max(eye.y, 0.3), 0.3);
	VERTEX *= step(0.001, left);
	around = paint_sky + paint_lamp * lamps_at(world_pos).w * 0.9 + paint_sun * 0.15;
}

void fragment() {
	vec2 sheet = world_pos.xz + 2.0 * vec2(sin(world_pos.y * 1.7), cos(world_pos.y * 2.3));
	vec4 b = texture(brush, sheet * 0.2, -0.7);
	float big = texture(brush, sheet * 0.031 + 0.37).a;
	float tone = b.r - 0.5;
	float ash = world_pos.y < 0.6
		? smoothstep(0.50, 0.40, big + tone * 0.16) * mix(0.75, 0.40, paint_wet)
		: smoothstep(0.46, 0.56, big * 0.6 + b.a * 0.4 + tone * 0.10);
	// Sole and heel, with the narrow waist between them.
	vec2 p = (UV - 0.5) * 2.0;
	float sole = length((p - vec2(0.0, -0.38)) / vec2(0.70, 0.50));
	float heel = length((p - vec2(0.0, 0.62)) / vec2(0.52, 0.30));
	float far = min(sole, heel) + tone * 0.25;
	// The cobbles are darker than the ash the sole presses on them: a pale print, paler at the edge.
	float pressed = 1.0 - smoothstep(0.88, 1.10, far);
	ALBEDO = color_out(vec3(0.50, 0.485, 0.49) * around * (1.0 + 0.35 * smoothstep(0.45, 0.95, far)) * (0.9 + tone));
	ALPHA = pressed * max(ash, 0.45) * left;
}
