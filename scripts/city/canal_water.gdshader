shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// The Channerel: black water under rafts of ash that drift down it, and in it, in brush strokes, the sky,
// the houses of its banks with their windows lit, and the lamps (director 2026-12-31). Opaque and without
// screen reads: the ripples are two scrolling noise lookups, and what it mirrors is looked up in the maps
// of the houses and of the light, where the mirrored ray reaches each height.

global uniform vec3 paint_sun_dir;
global uniform vec3 paint_sun;
global uniform vec3 paint_sky;
global uniform vec3 paint_ground;
global uniform vec3 paint_lamp;
global uniform vec3 paint_wave;
global uniform sampler2D lamp_map : filter_linear, repeat_disable;

uniform sampler2D ripple_noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D ground : filter_linear, repeat_disable;  // A = m to the nearest house / 6 (tools/luthadel/suelos.py)
uniform vec4 deep_color : source_color = vec4(0.045, 0.045, 0.055, 1.0);
uniform vec4 ash_color : source_color = vec4(0.36, 0.345, 0.345, 1.0);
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
	float dist = length(VERTEX);
	float stroke = mix(0.45, smoothstep(0.42, 0.64, ripple), 1.0 / (1.0 + dist * 0.012));
	vec3 back = reflect(-eye, normalize(vec3(n.x * 0.6, 1.0, n.z * 0.6)));
	vec2 per_metre = back.xz / max(back.y, 0.06);
	float awake = 1.0 - smoothstep(paint_wave.z - 14.0, paint_wave.z, distance(world_pos.xz, paint_wave.xy));
	// What the mirrored ray meets first: a house, a storey at a time, or the sky.
	vec3 seen = paint_sky * (0.75 + stroke * 0.5) + paint_sun * 0.10;
	for (int i = 0; i < 5; i++) {
		float high = 1.5 + float(i) * 2.6;
		vec2 at = world_pos.xz + per_metre * high;
		if (texture(ground, (at - LAMP_CENTER) / LAMP_SPAN + 0.5).a < 0.05) {
			vec2 room = floor(vec2(dot(at, vec2(0.83, 0.56)) / 3.2, float(i)));
			float lit = step(0.74, fract(sin(dot(room, vec2(12.9898, 78.233))) * 43758.5453)) * awake;
			float pane = smoothstep(0.30, 0.20, abs(fract(dot(at, vec2(0.83, 0.56)) / 3.2) - 0.5));
			seen = paint_sky * 0.16 + vec3(1.0, 0.52, 0.20) * lit * pane * (0.35 + stroke * 0.9);
			break;
		}
	}
	vec3 color = color_in(deep_color.rgb) * (paint_sky + paint_sun * 0.25) * (0.8 + stroke * 0.5);
	color += seen * mix(0.16, 0.75, graze) * (0.55 + stroke * 0.6);
	color += paint_sun * pow(max(dot(n, normalize(paint_sun_dir + eye)), 0.0), 90.0) * (0.3 + stroke);
	// A lamp is a long broken stroke down to you: it is looked for at several heights.
	float flame = 0.0;
	for (int i = 0; i < 3; i++) {
		vec4 lm = texture(lamp_map, (world_pos.xz + per_metre * (LAMP_HEIGHT - 1.8 + float(i) * 1.8) - LAMP_CENTER) / LAMP_SPAN + 0.5);
		flame = max(flame, smoothstep(2.6, 0.5, length((lm.gb * 2.0 - 1.0) * LAMP_REACH)) * step(0.02, lm.r));
	}
	vec4 here = texture(lamp_map, (world_pos.xz - LAMP_CENTER) / LAMP_SPAN + 0.5);
	color += paint_lamp * awake * (flame * smoothstep(0.40, 0.62, ripple + 0.08) * 0.9 + here.r * 0.05);
	// Rafts of ash, slower than the ripples, with their line of ink.
	vec2 drift = world_pos.xz * 0.021 + vec2(TIME * 0.0016, -TIME * 0.0011);
	float raft = texture(ripple_noise, drift).r * 0.62 + texture(ripple_noise, drift * 4.3 + 0.3).r * 0.26 + b * 0.12;
	float px = fwidth(raft) + 0.004;
	// Thin at its rim and broken by its own grain: with a hard edge all round it was camouflage.
	float ash = smoothstep(0.57 - px, 0.74 + px, raft + (texture(ripple_noise, drift * 17.0).r - 0.5) * 0.16);
	float ink = smoothstep(0.030 + px, 0.012, abs(raft - 0.585)) * smoothstep(90.0, 25.0, dist) * 0.25;
	vec3 dust = color_in(ash_color.rgb) * (paint_sky * 1.3 + paint_ground * 0.4 + paint_sun * 0.25 + paint_lamp * here.r * awake) * (0.7 + 0.6 * texture(ripple_noise, drift * 9.0).r);
	color = mix(color, dust, ash);
	color *= 1.0 - ink * 0.85;
	ALBEDO = color_out(color);
}
