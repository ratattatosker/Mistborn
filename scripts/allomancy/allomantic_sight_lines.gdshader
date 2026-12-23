shader_type spatial;
render_mode unshaded, blend_premul_alpha, skip_vertex_transform, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// Blue threads from your chest to every metal, painted with a brush (director 2026-12-22,
// "hilos azules a pincel"). Each ribbon is built here from two points: the script only says
// where it starts, where it ends and how thick, bright and alive it is.

uniform sampler2D strokes : filter_linear_mipmap, repeat_disable;  // one long brush stroke per row
uniform float clock = 0.0;

varying flat vec4 thread;  // opacity, row, way the light runs (+1 to the metal, -1 to you), length
varying float across;

void vertex() {
	// As metal_threads.gd writes it: [0] the way to the metal, [1] width, opacity, flow,
	// [2] seed, through walls, fades at the end (below 0: how loose your hold is), [3] the chest.
	vec3 way = MODEL_MATRIX[0].xyz;
	vec3 look = MODEL_MATRIX[1].xyz;
	vec3 more = MODEL_MATRIX[2].xyz;
	float far = max(length(way), 0.001);
	float t = VERTEX.x + 0.5;
	vec3 at = MODEL_MATRIX[3].xyz + way * t;
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	vec3 side = normalize(cross(way / far, eye - at) + vec3(0.0, 0.00001, 0.0));
	// Never quite straight, as anything drawn by hand; it goes taut when the metal is in use.
	float slack = sin(t * PI) * (sin(t * 5.0 + more.x + clock * 0.8) + 0.45 * sin(t * 12.0 + more.x * 3.0 - clock * 1.2));
	at += side * slack * min(far * 0.007, 0.09) * (look.z == 0.0 ? 1.0 : 0.15);
	// Barely within reach: it trembles, and calms down as you come closer.
	float loose = max(-more.z, 0.0);
	at += side * sin(t * PI) * sin(t * 21.0 + clock * 46.0) * sin(clock * 17.0 + more.x) * loose * 0.3;
	float depth = distance(eye, at);
	float pixel = depth * 2.0 / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	float body = max(look.x * (0.5 + 0.055 * depth), pixel * 2.2);
	at += side * VERTEX.y * body * (0.35 + 0.65 * smoothstep(0.0, 0.18, t));
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	// A metal behind a wall: the same line on screen, drawn in front of everything.
	VERTEX *= more.y > 0.5 ? 0.12 : 1.0;
	across = VERTEX.y;
	UV.y = (clamp(UV.y, 0.03, 0.97) + floor(mod(more.x, 6.0))) / 8.0;
	thread = vec4(look.y * (1.0 - 0.35 * loose) * (more.z > 0.5 ? 1.0 - smoothstep(0.3, 0.95, t) : 1.0), more.x, look.z, far);
}

void fragment() {
	vec4 paint = texture(strokes, vec2(UV.x * 0.97 + 0.015, UV.y));
	float alive = abs(thread.z);
	// Dabs of light run along the thread: out with Steel, in with Iron.
	float run = fract(UV.x * max(thread.w * 0.22, 1.0) - clock * thread.z * 3.2);
	run = thread.z < 0.0 ? 1.0 - run : run;
	float dab = smoothstep(0.35, 0.94, run) * smoothstep(1.0, 0.95, run) * alive;
	vec3 blue = mix(vec3(0.035, 0.17, 0.62), vec3(0.10, 0.36, 0.95), smoothstep(0.7, 1.0, paint.r));
	blue = mix(blue, vec3(0.16, 0.50, 1.0), alive * 0.7) + vec3(0.42, 0.62, 0.80) * dab;
	// It starts faint at your chest, or the lines pile up over the cloak.
	float solid = paint.a * thread.x * smoothstep(0.0, 0.7, UV.x * thread.w);
	ALBEDO = color_out(blue) * solid;
	ALPHA = solid * mix(0.75, 0.55, alive);
}
