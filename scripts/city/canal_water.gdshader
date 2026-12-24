shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// The Channerel, painted like the rest of the city: ash-laden water that gives back the sky of the
// moment, the moon and the lamps on its banks. Opaque and without screen reads (cheap on integrated
// GPUs): the ripples are two scrolling noise lookups and the lamps one look at the map that lights
// the city, where the mirrored ray reaches their height.

global uniform vec3 paint_sun_dir;
global uniform vec3 paint_sun;
global uniform vec3 paint_sky;
global uniform vec3 paint_lamp;
global uniform vec3 paint_wave;
global uniform sampler2D lamp_map : filter_linear, repeat_disable;

uniform sampler2D ripple_noise : filter_linear_mipmap, repeat_enable;
uniform vec4 deep_color : source_color = vec4(0.115, 0.115, 0.12, 1.0);
uniform float ripple_scale = 0.045;

const vec2 LAMP_CENTER = vec2(-358.0, -98.0);
const float LAMP_SPAN = 1704.0;
const float LAMP_REACH = 10.0;
const float LAMP_HEIGHT = 5.0;  // of the street lamps, over the water

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * ripple_scale;
	float a = texture(ripple_noise, uv + vec2(TIME * 0.006, TIME * 0.002)).r;
	float b = texture(ripple_noise, uv * 1.7 - vec2(TIME * 0.004, -TIME * 0.007)).r;
	float ripple = a * 0.6 + b * 0.4;
	vec3 n = normalize(vec3((a - 0.5) * 0.35, 1.0, (b - 0.5) * 0.35));
	vec3 eye = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float graze = pow(1.0 - clamp(dot(n, eye), 0.0, 1.0), 3.0);
	// Strokes: the ripple cut in two tones; from afar they melt into one.
	float stroke = mix(0.45, smoothstep(0.50, 0.56, ripple), 1.0 / (1.0 + length(VERTEX) * 0.012));
	vec3 color = color_in(deep_color.rgb) * (paint_sky + paint_sun * 0.25) * (0.8 + stroke * 0.5);
	color += mix(paint_sky, paint_sun, 0.3) * graze * (0.45 + stroke * 0.35);
	color += paint_sun * pow(max(dot(n, normalize(paint_sun_dir + eye)), 0.0), 90.0) * (0.3 + stroke);
	vec3 back = reflect(-eye, n);
	vec2 over = world_pos.xz + back.xz / max(back.y, 0.1) * LAMP_HEIGHT;
	vec4 lm = texture(lamp_map, (over - LAMP_CENTER) / LAMP_SPAN + 0.5);
	float awake = 1.0 - smoothstep(paint_wave.z - 14.0, paint_wave.z, distance(over, paint_wave.xy));
	float flame = smoothstep(3.6, 0.6, length((lm.gb * 2.0 - 1.0) * LAMP_REACH)) * step(0.02, lm.r) * awake;
	color += paint_lamp * (flame * (0.35 + stroke * 0.5) + lm.r * awake * 0.06);
	ALBEDO = color_out(color);
}
