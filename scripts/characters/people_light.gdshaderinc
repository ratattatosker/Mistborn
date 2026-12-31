// The light of the city (lamp map, moon or sun, sky) on people and on the Mistborn's cloak,
// in the same two tones with a brushed border as city_painted.gdshader.
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

const vec2 LAMP_CENTER = vec2(-358.0, -98.0);
const float LAMP_SPAN = 1704.0;
const float LAMP_REACH = 10.0;

global uniform vec3 paint_sun_dir;
global uniform vec3 paint_sun;
global uniform vec3 paint_sky;
global uniform vec3 paint_ground;
global uniform vec3 paint_lamp;
global uniform float paint_sunline;
global uniform vec3 paint_wave;
global uniform vec3 paint_room_from;
global uniform vec3 paint_room_to;
global uniform sampler2D lamp_map : filter_linear, repeat_disable;

// 1 in the room the camera is in: no sun nor moon there, and the candles burn at any hour.
float in_the_room(vec3 pos) {
	vec3 within = step(paint_room_from, pos) * step(pos, paint_room_to);
	return within.x * within.y * within.z;
}

#ifdef SUN_IN_LIGHT
// The sun with its shadows, as in city_painted.gdshader: the fragment leaves the rest in EMISSION.
global uniform float paint_sun_reach;
varying float sunned;
varying float grain;
varying float edge_light;

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float facing = dot(NORMAL, LIGHT) + grain * 0.30;
		float lit = smoothstep(0.0, 0.16, facing) * 0.55 + smoothstep(0.42, 0.58, facing) * 0.45;
		float graze = 1.0 - max(dot(NORMAL, VIEW), 0.0);
		float rim = smoothstep(0.64, 0.86, graze + grain * 0.22) * edge_light;
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * (lit * ATTENUATION * sunned * (1.0 + rim * 0.9));
	}
}
#endif

// Vertex shader: xyz = way to the lamps around, w = how much of their light arrives.
vec4 lamps_at(vec3 pos) {
	vec4 lm = textureLod(lamp_map, (pos.xz - LAMP_CENTER) / LAMP_SPAN + 0.5, 0.0);
	vec3 way = vec3((lm.gb * 2.0 - 1.0) * LAMP_REACH, lm.a * 64.0 - pos.y).xzy;
	float awake = max(in_the_room(pos), 1.0 - smoothstep(paint_wave.z - 14.0, paint_wave.z, distance(pos.xz, paint_wave.xy)));
	return vec4(way, lm.r * 1.5 * exp(-way.y * way.y * 0.02) * awake);
}

vec3 light_person(vec3 base, vec3 n, vec3 pos, vec3 eye, vec4 lamp, float tone, float steel, float rim_strength) {
#ifdef SUN_IN_LIGHT
	vec3 sun = vec3(0.0);
#else
	vec3 sun = paint_sun;
#endif
	vec3 lamp_dir = normalize(lamp.xyz + vec3(0.0, 0.01, 0.0));
	float facing = dot(n, paint_sun_dir) + tone * 0.30;
	float lit = smoothstep(0.0, 0.16, facing) * 0.55 + smoothstep(0.42, 0.58, facing) * 0.45;
	lit *= smoothstep(-1.2, 1.2, pos.y - paint_sunline);
	lit *= 1.0 - in_the_room(pos);
	float near_lamp = dot(n, lamp_dir) + tone * 0.40;
	float pool = lamp.w * (smoothstep(-0.15, 0.2, near_lamp) * 0.45 + smoothstep(0.35, 0.6, near_lamp) * 0.55);
	vec3 light = mix(paint_ground, paint_sky, n.y * 0.4 + 0.6) * 1.35 + sun * lit + paint_lamp * pool;
	// Painted rim: cool from the sky, warm on the side of the lamp.
	float graze = 1.0 - max(dot(n, eye), 0.0);
	float rim = smoothstep(0.64, 0.86, graze + tone * 0.22) * rim_strength;
	vec3 rim_light = paint_sky * (1.2 + n.y) + paint_lamp * lamp.w * max(near_lamp, 0.0) + sun * lit;
	vec3 color = base * light + (base * 0.9 + 0.03) * rim_light * rim;
	if (steel > 0.0) {
		float mirror = pow(max(dot(n, normalize(lamp_dir + eye)), 0.0), 22.0) * lamp.w;
		float moon = pow(max(dot(n, normalize(paint_sun_dir + eye)), 0.0), 36.0);
		color += (paint_lamp * mirror * 0.9 + sun * moon * 1.2 + paint_sky * graze * graze) * steel * (0.6 + tone);
	}
	return color;
}

// In the dark the Mistborn is ink: black, with a thin cold edge. It climbs from his feet as the light
// leaves him, so his own body tells how well he is hidden (mist_cloak.gd). `over`: m above the ink.
vec3 inked(vec3 color, vec3 n, vec3 eye, float tone, float over) {
	float graze = 1.0 - max(dot(n, eye), 0.0);
	float thin = smoothstep(0.50, 0.84, graze + tone * 0.26) * (0.8 + 0.6 * n.y);
	return mix(paint_sky * (0.10 + thin * 2.6), color, smoothstep(-0.04, 0.04, over + tone * 0.35));
}

// How much of the light on him the ink of the dark leaves: the same border as inked().
float over_the_ink(float tone, float over) {
	return smoothstep(-0.04, 0.04, over + tone * 0.35);
}
