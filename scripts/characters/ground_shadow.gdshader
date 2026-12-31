shader_type spatial;
// Takes from the ground the light that a body stops: three cards for each body, one under its feet
// (the sky does not get there), one away from the lamps and one away from the sun or the moon.
// They are laid on whatever the depth buffer says is there, so that they follow kerbs and do not
// hang over the edge of a roof.
render_mode unshaded, blend_mul, skip_vertex_transform, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, cull_disabled;
#include "res://scripts/characters/people_light.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;

const float TALL = 1.8;
const float LONGEST = 5.0;

uniform int real_lamps = 0;   // luthadel_district.gd _share_lamps
uniform vec4 real_lamp[4];

varying flat vec3 feet;
varying flat vec3 up;
varying flat vec3 along;  // on the ground, away from the light
varying flat vec3 left;   // of the light of the ground, inside the shadow
varying flat vec4 shape;  // m to the shadow of the head, m to that of the feet, cloak, 0 or the size under the feet
varying flat float strength;

void vertex() {
	// ground_shadows.gd: INSTANCE_CUSTOM = how strong, 1 with a cloak, m over the ground.
	feet = MODEL_MATRIX[3].xyz;
	up = normalize(MODEL_MATRIX[1].xyz);
	strength = INSTANCE_CUSTOM.r;
	float high = INSTANCE_CUSTOM.b;
	vec4 lamp = lamps_at(feet + vec3(0.0, 0.9, 0.0));
	float facing = dot(up, paint_sun_dir);
	float sun = smoothstep(0.0, 0.16, facing) * 0.55 + smoothstep(0.42, 0.58, facing) * 0.45;
	vec3 indoors = step(paint_room_from, feet) * step(feet, paint_room_to);
	sun *= smoothstep(-1.2, 1.2, feet.y - paint_sunline) * (1.0 - indoors.x * indoors.y * indoors.z);
	vec3 by_lamp = paint_lamp * lamp.w * smoothstep(0.0, 0.5, dot(up, normalize(lamp.xyz + vec3(0.0, 0.01, 0.0))));
	// The sun casts his real shadow, and the glow of the mist none; the nearest lanterns, real ones too.
	vec3 by_sun = vec3(0.0);
	float taken = 0.0;
	for (int i = 0; i < real_lamps; i++) {
		taken = max(taken, real_lamp[i].w * step(distance(real_lamp[i].xz, feet.xz + lamp.xz), 4.0));
	}
	by_lamp *= 1.0 - taken;
	vec3 all = mix(paint_ground, paint_sky, up.y * 0.4 + 0.6) * 1.35 + by_lamp + by_sun + 0.0001;

	float kind = UV2.x;
	vec3 way = kind < 1.5 ? vec3(-lamp.x, min(0.9 - lamp.y, -0.35), -lamp.z) : -paint_sun_dir;
	left = kind < 0.5 ? vec3(0.30, 0.33, 0.42) : (kind < 1.5 ? all - by_lamp : all - by_sun) / all;
	// Where the shadow of his head falls on this ground.
	vec3 tip = way * dot(vec3(0.0, TALL, 0.0), up) / max(-dot(way, up), 0.05) + vec3(0.0, TALL, 0.0);
	tip -= up * dot(tip, up);
	float reach = min(length(tip), LONGEST);
	along = reach > 0.05 ? tip / length(tip) : normalize(cross(up, vec3(1.0, 0.0, 0.0)));
	float size = 0.7 + high * 0.05;  // from high up, the mark of where he will land
	shape = vec4(reach, reach * high / TALL, INSTANCE_CUSTOM.g, kind < 0.5 ? size : 0.0);
	vec2 card = kind < 0.5 ? (UV - 0.5) * 2.0 * size : vec2((UV.x - 0.5) * 1.5, mix(-0.4, reach + 0.4, UV.y) + shape.y);
	if (kind > 0.5 && min(left.r, min(left.g, left.b)) > 0.96) {
		card = vec2(0.0);
	}
	VERTEX = (VIEW_MATRIX * vec4(feet + cross(up, along) * card.x + along * card.y + up * 0.03, 1.0)).xyz;
}

void fragment() {
	float raw = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	raw = raw * 2.0 - 1.0;
#endif
	vec4 seen = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	vec3 there = (INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 1.0)).xyz;
	vec3 at = there - feet;
	float tone = texture(brush, there.xz * 0.35).r - 0.5;
	float a = dot(at, along);
	float b = abs(dot(at, cross(up, along)));
	float dark;
	if (shape.w > 0.0) {
		dark = 1.0 - smoothstep(0.15, 0.9, length(vec2(a, b)) / shape.w + tone * 0.2);
	} else {
		float u = (a - shape.y) / max(shape.x, 0.3);
		float body = mix(mix(0.15, 0.34, shape.z), 0.27, smoothstep(0.0, 0.75, u)) * (1.0 - smoothstep(0.76, 0.88, u));
		float head = 0.13 * sqrt(max(1.0 - pow((u - 0.92) / 0.08, 2.0), 0.0));
		float soft = mix(0.03, 0.13, clamp(u, 0.0, 1.0));
		dark = 1.0 - smoothstep(-soft, soft, b - max(body, head) + tone * 0.12);
		dark *= smoothstep(-0.12, 0.02, u) * (1.0 - smoothstep(0.98, 1.05, u)) * mix(1.0, 0.7, clamp(u, 0.0, 1.0));
	}
	dark *= 1.0 - smoothstep(0.12, 0.3, abs(dot(at, up)));
	ALBEDO = color_out(mix(vec3(1.0), left, dark * strength));
}
