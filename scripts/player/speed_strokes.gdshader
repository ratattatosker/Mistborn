shader_type spatial;
render_mode unshaded, blend_premul_alpha, skip_vertex_transform, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// Air drawn as strokes when you fly or fall fast. They hang still in the world, wrapped in a box
// around the camera, so they stream past; each one is as long as your speed. No script per stroke.

global uniform vec3 paint_sky;
uniform sampler2D strokes : filter_linear_mipmap, repeat_disable;
uniform vec3 velocity;
uniform float amount = 0.0;

const vec3 BOX = vec3(26.0, 18.0, 26.0);

varying flat float opacity;

vec3 hash3(float n) {
	return fract(sin(vec3(n * 12.9898, n * 78.233 + 1.3, n * 39.425 + 2.1)) * 43758.5453);
}

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 seed = hash3(id + 3.0);
	vec3 more = hash3(id + 211.0);
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	float speed = max(length(velocity), 0.1);
	vec3 way = velocity / speed;
	vec3 at = mod(seed * BOX - eye, BOX) - BOX * 0.5;
	vec3 rim = abs(at) / BOX;
	vec3 seen = (VIEW_MATRIX * vec4(at, 0.0)).xyz;
	// Out of the middle of the picture, where you aim, and never against the lens.
	vec2 spot = seen.xy * vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]) / max(-seen.z, 0.1);
	float shown = smoothstep(0.60, 1.05, length(spot)) + step(0.0, seen.z);
	shown *= smoothstep(1.6, 3.4, length(at)) * (1.0 - smoothstep(0.38, 0.5, max(rim.x, max(rim.y, rim.z))));
	opacity = clamp(shown, 0.0, 1.0) * amount * (0.25 + 0.45 * more.x);
	vec3 side = normalize(cross(way, at) + vec3(0.0, 0.00001, 0.0));
	float reach = speed * (0.05 + 0.07 * more.y);
	float body = 0.02 + 0.035 * more.z * more.z;
	vec3 view = (VIEW_MATRIX * vec4(eye + at - way * VERTEX.x * reach + side * VERTEX.y * body, 1.0)).xyz;
	VERTEX = opacity > 0.01 ? view : vec3(0.0, 0.0, 1.0);
	UV.y = (clamp(UV.y, 0.03, 0.97) + 2.0 + floor(more.x * 3.99)) / 8.0;
}

void fragment() {
	vec4 paint = texture(strokes, UV);
	float solid = paint.a * opacity;
	ALBEDO = color_out((paint_sky * 2.6 + 0.10) * paint.r) * solid;
	ALPHA = solid * 0.7;
}
