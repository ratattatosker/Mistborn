shader_type spatial;
render_mode unshaded, skip_vertex_transform, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// Ash falling around the camera. Every flake wraps inside one of three boxes (at arm's reach,
// the street, the block), sways like a leaf and tumbles: all in here, one draw call.

global uniform vec3 paint_sun_dir;
global uniform vec3 paint_sun;
global uniform vec3 paint_sky;
global uniform float paint_sunline;
global uniform vec3 paint_room_from;  // no ash nor mist under a roof
global uniform vec3 paint_room_to;
uniform sampler2D flakes : filter_linear_mipmap;  // 2 x 2 flakes: R tone · G opacity
uniform float world_time = 0.0;
uniform float amount = 1.0;
uniform vec2 wind = vec2(0.55, 0.25);

varying float sunlit;

vec3 hash3(float n) {
	return fract(sin(vec3(n * 12.9898, n * 78.233 + 1.3, n * 39.425 + 2.1)) * 43758.5453);
}

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 a = hash3(id + 1.0);
	vec3 b = hash3(id + 501.0);
	float shell = mod(id, 3.0);
	float box = shell < 0.5 ? 8.0 : (shell < 1.5 ? 24.0 : 72.0);
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 p = a * box + vec3(wind.x * (0.6 + b.x), -0.5 - b.y * 0.6, wind.y) * world_time;
	p.xz += vec2(sin(world_time * (0.7 + b.x) + b.z * 6.3), cos(world_time * (0.5 + b.y) + b.x * 6.3)) * 0.3;
	p = mod(p - cam, box) - box * 0.5;
	float size = (0.036 + 0.05 * b.z) * (shell < 0.5 ? 1.0 : (shell < 1.5 ? 2.0 : 4.6));
	vec3 out_of = abs(p) / box;
	size *= smoothstep(0.4, 1.6, length(p)) * (1.0 - smoothstep(0.40, 0.5, max(out_of.x, max(out_of.y, out_of.z)))) * smoothstep(b.y, b.y + 0.05, amount * 1.05);
	float s = world_time * (0.6 + a.x * 1.4) + a.y * 6.3;
	float t = world_time * (0.4 + a.z) + b.y * 6.3;
	vec3 right = vec3(cos(s), 0.0, sin(s));
	vec3 up = vec3(-sin(s) * sin(t), cos(t), cos(s) * sin(t));
	vec3 indoors = step(paint_room_from, cam + p) * step(cam + p, paint_room_to);
	size *= 1.0 - indoors.x * indoors.y * indoors.z;
	vec3 world = cam + p + (right * VERTEX.x + up * VERTEX.y) * size;
	// A flake flashes red each time it turns its face to the sun.
	sunlit = smoothstep(0.3, 1.0, abs(dot(cross(right, up), paint_sun_dir))) * smoothstep(-2.0, 2.0, world.y - paint_sunline);
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	UV = (UV + vec2(mod(id, 2.0), floor(mod(id, 4.0) * 0.5))) * 0.5;
}

void fragment() {
	vec2 flake = texture(flakes, UV).rg;
	ALBEDO = color_out((paint_sky * 1.5 + paint_sun * sunlit * 0.5) * (0.35 + flake.r));
	ALPHA = flake.g;
}
