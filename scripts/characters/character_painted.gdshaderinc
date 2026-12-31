// People and what they carry: one painted texture shared by every look (tools/personajes).
// Vertex colour: R = cloth that takes `dye` (glass of a lantern: glows), G = steel, B = how loose
// the cloth hangs, A = shade (lining).
render_mode ambient_light_disabled;
#define SUN_IN_LIGHT
#include "res://scripts/characters/people_light.gdshaderinc"
#ifdef CROWD
#include "res://scripts/characters/crowd_steps.gdshaderinc"
#endif

uniform sampler2D paint : source_color, filter_linear_mipmap;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
// Fixed slots: 0 and 1 are `echo` and `since` of tin_silhouette.gdshader, on the same meshes.
instance uniform vec3 dye : source_color, instance_index(2) = vec3(1.0);
instance uniform float steel : instance_index(3) = 1.0;  // 0 = the same armour in painted leather
instance uniform float gust : instance_index(4) = 0.0;   // 0..1, how much loose cloth flies
instance uniform float glow : instance_index(5) = 0.0;   // lanterns
instance uniform float rim : instance_index(6) = 1.0;    // painted edge of light; more on the player
instance uniform float ink : instance_index(7) = -10000.0;  // height the dark has climbed to
instance uniform float felt : instance_index(8) = 0.0;  // his steel shines: Steel or Iron would take it

varying vec3 world_pos;
varying vec3 world_n;
varying vec4 lamp;

void vertex() {
#ifdef CROWD
	take_step(VERTEX, NORMAL, BONE_INDICES, BONE_WEIGHTS);
#endif
	float loose = COLOR.b;
	float t = TIME * (2.0 + gust * 7.0) + NODE_POSITION_WORLD.x * 3.0;
	VERTEX += NORMAL * sin(t + VERTEX.y * 6.0 + VERTEX.x * 9.0) * loose * (0.008 + gust * 0.045);
	VERTEX.yz += vec2(0.10, -0.30) * loose * gust;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = MODEL_NORMAL_MATRIX * NORMAL;
	lamp = lamps_at(world_pos);
}

void fragment() {
	vec3 base = color_in(texture(paint, UV).rgb) * COLOR.a;
	float tone = texture(brush, UV * 6.0).r - 0.5;
	base *= mix(vec3(1.0), color_in(dye), COLOR.r) * mix(vec3(1.0), mix(vec3(0.42, 0.30, 0.22), vec3(0.78), steel), COLOR.g);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - world_pos);
	vec3 color = light_person(base, normalize(world_n), world_pos, eye, lamp, tone, COLOR.g * steel, rim);
	color = inked(color, normalize(world_n), eye, tone, world_pos.y - ink);
	color += base * COLOR.r * glow;
	// The same edge of light as allomantic_sight.gdshader.
	float edge = pow(1.0 - abs(dot(normalize(world_n), eye)), 1.7);
	color += mix(vec3(0.16, 0.50, 1.0), vec3(0.72, 0.90, 1.0), edge) * (0.30 + 1.5 * edge) * clamp(0.10 + edge, 0.0, 1.0) * COLOR.g * felt;
	EMISSION = color_out(color);
	ALBEDO = color_out(base * over_the_ink(tone, world_pos.y - ink));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);
	sunned = (1.0 - in_the_room(world_pos)) * sun_reaches(world_pos.y, length(VERTEX), paint_sunline, paint_sun_reach);
	grain = tone;
	edge_light = rim;
}
