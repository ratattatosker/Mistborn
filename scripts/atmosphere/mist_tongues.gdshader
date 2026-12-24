shader_type spatial;
render_mode unshaded, skip_vertex_transform, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// Tongues of mist drawn by hand: they creep along the streets and lick the top of the sea,
// grow, curl and dissolve, and part around the player. All in the vertex shader, one draw call.

global uniform vec3 paint_lamp;
global uniform vec3 paint_wave;
global uniform float paint_mist;
global uniform vec3 paint_room_from;  // no ash nor mist under a roof
global uniform vec3 paint_room_to;
global uniform sampler2D lamp_map : filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D tongues : filter_linear_mipmap;  // four rows: R tone · G opacity
uniform float world_time = 0.0;
uniform float sea_level = 7.0;
uniform vec3 color = vec3(0.1);     // linear light of the mist
uniform vec2 wind = vec2(0.93, 0.36);
uniform vec4 wake = vec4(0.0);      // where the player has just been; w = how fast

varying vec3 light;
varying float strength;

const float SPAN = 70.0;

vec3 hash3(float n) {
	return fract(sin(vec3(n * 12.9898, n * 78.233 + 1.3, n * 39.425 + 2.1)) * 43758.5453);
}

void vertex() {
	float id = float(INSTANCE_ID);
	float turn = world_time * (0.05 + 0.03 * fract(id * 0.618)) + fract(id * 0.754);
	float life = fract(turn);
	vec3 a = hash3(id + floor(turn) * 31.0);
	vec3 b = hash3(id + floor(turn) * 31.0 + 501.0);
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec2 at = a.xz * SPAN + wind * world_time * (0.4 + b.x * 0.5);
	at = mod(at - cam.xz, SPAN) - SPAN * 0.5;
	bool high = mod(id, 5.0) < 2.0;    // two in five ride on top of the sea
	float wide = (high ? 15.0 : 9.0) + 7.0 * b.y;
	vec2 along = normalize(wind + (b.xz - 0.5) * 0.9);
	vec2 ground = cam.xz + at + along * (VERTEX.x * wide + (life - 0.5) * 3.0);
	float height = (high ? sea_level - 1.0 + a.y * 2.5 : -0.35) + (VERTEX.y + 0.5) * wide * 0.25 * (0.45 + 0.55 * smoothstep(0.0, 0.5, life));
	height += sin(VERTEX.x * 5.0 + world_time * 0.8 + a.x * 6.3) * 0.18;
	// The mist parts where you have just been and curls up at both sides.
	vec2 off = ground - wake.xz;
	float push = exp(-dot(off, off) / 7.0) * smoothstep(4.0, 1.5, abs(height - wake.y)) * wake.w;
	ground += normalize(off + 0.001) * push * 2.4;
	height += push * 0.5;
	vec3 world = vec3(ground.x, height, ground.y);
	vec2 to_eye = cam.xz - ground;
	float dist = distance(cam, world);
	// They show before the volume does, and Tin sees through them as it does through the mist.
	strength = min(paint_mist * 40.0, 1.0) * sin(3.1416 * life) * (1.0 - smoothstep(0.36, 0.5, max(abs(at.x), abs(at.y)) / SPAN));
	strength *= smoothstep(1.5, 6.0, dist) * exp(-dist * 0.022) * (1.0 - push * 0.6) * 1.35;
	strength *= smoothstep(0.08, 0.45, abs(dot(normalize(to_eye), vec2(-along.y, along.x))));
	vec3 indoors = step(paint_room_from, world) * step(world, paint_room_to);
	strength *= 1.0 - indoors.x * indoors.y * indoors.z;
	vec4 lamp = textureLod(lamp_map, (ground - vec2(-358.0, -98.0)) / 1704.0 + 0.5, 0.0);
	float dy = lamp.a * 64.0 - height;
	lamp.r *= 1.0 - smoothstep(paint_wave.z - 14.0, paint_wave.z, distance(ground, paint_wave.xy));
	light = color * mix(1.0, 2.2, smoothstep(1.0, 12.0, height)) + mix(vec3(dot(paint_lamp, vec3(0.333))), paint_lamp, 0.45) * lamp.r * exp(-dy * dy * 0.02) * 0.30;
	// Without mist the cards shrink to nothing: they stay in the scene so that their shader is
	// ready when the night comes.
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz * step(0.0001, paint_mist);
	UV = vec2(UV.x, (UV.y + mod(id, 4.0)) * 0.25);
}

void fragment() {
	float raw = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	raw = raw * 2.0 - 1.0;
#endif
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	vec2 mist = texture(tongues, UV).rg;
	ALBEDO = color_out(light * (0.45 + mist.r * 1.3));
	ALPHA = mist.g * strength * clamp((VERTEX.z - behind.z / behind.w) * 0.8, 0.0, 1.0);
}
