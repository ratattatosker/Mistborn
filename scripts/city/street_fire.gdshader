shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// The fire of the braziers (street_touch.gd): three flat tones with a brushed border, as Fortiche
// paints flames. One upright card per fire, one draw call for all of them.

uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform float always = 0.0;           // 1: burns before the lamps are lit too (refuges)
global uniform vec3 paint_wave;

varying float seed;
varying float awake;

void vertex() {
	vec3 place = MODEL_MATRIX[3].xyz;
	vec3 eye = INV_VIEW_MATRIX[3].xyz - place;
	vec3 right = normalize(vec3(eye.z, 0.0, -eye.x) + vec3(0.0001, 0.0, 0.0));
	seed = fract(dot(place, vec3(0.37, 0.11, 0.73)));
	awake = max(always, 1.0 - smoothstep(paint_wave.z - 14.0, paint_wave.z, distance(place.xz, paint_wave.xy)));
	float up = UV.y < 0.5 ? 1.0 : 0.0;
	vec3 lean = vec3(sin(TIME * 1.3 + seed * 9.0), 0.0, cos(TIME * 1.1 + seed * 5.0)) * 0.12 * up;
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 world = place + (right * (UV.x - 0.5) * 1.7 + vec3(0.0, (1.0 - UV.y) * 2.3 - 0.15, 0.0) + lean) * size;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
}

void fragment() {
	float h = 1.0 - UV.y;
	// Drawn on twos, twelve pictures a second: a flame painted by hand does not flow.
	float t = floor(TIME * 12.0) / 12.0 + seed * 17.0;
	float wide = texture(brush, vec2(UV.x * 0.22 + seed, h * 0.20 - t * 0.21)).r - 0.5;
	float fine = texture(brush, vec2(UV.x * 0.34 - seed, h * 0.30 - t * 0.46)).b - 0.5;
	float x = (UV.x - 0.5) * 2.0 + (wide * 1.3 + fine * 0.5) * h * 1.2;
	float body = 0.62 * (1.0 - pow(h, 1.5)) * smoothstep(-0.04, 0.16, h);
	float heat = body - abs(x) + (fine * 0.45 + wide * 0.35) * h - h * 0.05;
	float soft = 0.035;
	float out_tone = smoothstep(0.0, soft, heat);
	float mid = smoothstep(0.17, 0.17 + soft, heat - h * 0.10);
	float core = smoothstep(0.33, 0.33 + soft, heat - h * 0.22);
	vec3 tone = mix(vec3(0.62, 0.075, 0.012), vec3(1.9, 0.52, 0.06), mid);
	tone = mix(tone, vec3(3.4, 1.9, 0.62), core);
	float cover = out_tone * mix(0.82, 1.0, mid) * awake;
	ALBEDO = color_out(tone) * cover;
	ALPHA = cover * 0.9;
}
