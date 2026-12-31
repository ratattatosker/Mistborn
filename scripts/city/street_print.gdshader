shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

// Prints (street_touch.gd). In the ash nobody sweeps the sole sinks: a dark print with a pale rim.
// On clean stone it leaves a faint pale one, of the ash it carries.

uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform sampler2D ground : filter_linear;
uniform float clock = 0.0;
global uniform float paint_wet;
#include "res://scripts/characters/people_light.gdshaderinc"

varying vec3 world_pos;
varying flat float left;
varying flat vec3 around;
const float LASTS = 120.0;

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
	float tone = texture(brush, world_pos.xz * 0.2, -0.7).r - 0.5;
	float deep = world_pos.y < 0.6 ? smoothstep(0.35, 0.7, texture(ground, (world_pos.xz - LAMP_CENTER) / LAMP_SPAN + 0.5).g) : 0.6;
	// Sole and heel, with the narrow waist between them.
	vec2 p = (UV - 0.5) * 2.0;
	float sole = length((p - vec2(0.0, -0.38)) / vec2(0.70, 0.50));
	float heel = length((p - vec2(0.0, 0.62)) / vec2(0.52, 0.30));
	float far = min(sole, heel) + tone * 0.25;
	float pressed = 1.0 - smoothstep(0.88, 1.10, far);
	float rim = (1.0 - smoothstep(1.12, 1.40, far)) * (1.0 - pressed);
	vec3 pale = vec3(0.50, 0.485, 0.49) * around * (1.0 + tone);
	ALBEDO = color_out(mix(pale, mix(pale * 1.25, vec3(0.10, 0.095, 0.10) * around, pressed), deep));
	ALPHA = mix(pressed * 0.30, max(pressed * 0.72, rim * 0.6), deep) * left;
}
