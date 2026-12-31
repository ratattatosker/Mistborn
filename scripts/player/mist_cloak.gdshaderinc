// The body of mist_cloak.gdshader and of its ink version, mist_cloak_ink.gdshader.
#include "res://scripts/characters/people_light.gdshaderinc"

const int GUIDES = 14;
const int NODES = 7;
uniform vec3 points[98];
uniform vec4 cloth : source_color = vec4(0.15, 0.155, 0.18, 1.0);
uniform vec4 edge : source_color = vec4(0.38, 0.40, 0.46, 1.0);
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform float flutter = 0.0;
uniform float gathered = 0.0;  // thrown back over the shoulders, for a fight
uniform float ink = -10000.0;
uniform float clock = 0.0;
uniform vec3 carry = vec3(0.0);
varying float seed;
varying float along;
varying float side;  // -1..1 across a strip, 0 on the yoke
varying vec3 world_pos;
varying vec3 world_n;
varying vec3 world_across;
varying float strip;
varying vec4 lamp;

vec3 on_guide(int g, float t) {
	int i = clamp(int(floor(t)), 0, NODES - 2);
	float f = t - float(i);
	vec3 a = points[g * NODES + max(i - 1, 0)];
	vec3 b = points[g * NODES + i];
	vec3 c = points[g * NODES + i + 1];
	vec3 d = points[g * NODES + min(i + 2, NODES - 1)];
	return 0.5 * (2.0 * b + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f);
}

vec3 sheet(float s, float t) {
	int g = clamp(int(floor(s)), 0, GUIDES - 2);
	return mix(on_guide(g, t), on_guide(g + 1, t), s - float(g));
}

void vertex() {
	strip = step(0.0, UV2.x);
	side = strip * VERTEX.x;
	float wide = VERTEX.y * (1.0 - 0.5 * gathered);
	vec3 p = sheet(UV.x, UV.y);
	float s0 = clamp(UV.x, 0.4, float(GUIDES) - 1.4);
	vec3 across = sheet(s0 + 0.4, UV.y) - sheet(s0 - 0.4, UV.y);
	// Where the wind parts the guides the strips open with them, as one cloth; only the hem hangs loose.
	wide = max(wide, length(across) * 0.44 * strip * smoothstep(1.0, 2.2, UV.y) * (1.0 - 0.6 * smoothstep(3.6, 5.6, UV.y)) * (1.0 - 0.4 * gathered));
	float t0 = clamp(UV.y, 0.15, float(NODES) - 1.15);
	vec3 down = sheet(UV.x, t0 + 0.15) - sheet(UV.x, t0 - 0.15);
	down = normalize(down + vec3(0.0, -0.0001, 0.0));
	// A strip hangs flat from where it is sewn and turns on itself towards the hem.
	vec3 sewn = normalize(sheet(s0 + 0.4, 1.0) - sheet(s0 - 0.4, 1.0) + vec3(0.0001));
	vec3 flat_on = normalize(sewn - down * dot(sewn, down) + vec3(0.0001));
	float turned = (fract(UV2.x * 17.3) - 0.5) * 0.9 * UV.y / float(NODES - 1);
	across = mix(across, flat_on * cos(turned) + cross(down, flat_on) * sin(turned), strip);
	p += across * side * wide;
	vec3 n = cross(across, down);
	n = length(n) > 0.00001 ? normalize(n) : vec3(0.0, 1.0, 0.0);
	seed = UV2.x;
	along = UV.y / float(NODES - 1);
	float loose = along * along;
	across = normalize(across + vec3(0.0001));
	p += n * (UV2.y + loose * (0.02 + flutter * 0.10) * sin(clock * (3.0 + flutter * 9.0) + UV.x * 0.9 + seed * 2.0 - UV.y * 1.7));
	p += across * loose * (0.01 + flutter * 0.14) * sin(clock * (1.7 + flutter * 5.0) + UV.x * 0.6 + seed * 2.0 - UV.y * 1.2);
	VERTEX = p + carry;
	NORMAL = n;
	world_pos = VERTEX;
	world_n = n;
	world_across = across;
	lamp = lamps_at(VERTEX);
}

void fragment() {
	// Every strip is lit as a rounded ribbon with its own tilt, so the light parts them; from far
	// away or edge-on they melt together instead of flickering.
	float near = strip * clamp(1.4 - fwidth(side) * 1.2, 0.0, 1.0);
	vec3 n = normalize(world_n + world_across * (side * 0.75 + (fract(seed * 13.7) - 0.5) * 0.7) * near) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - world_pos);
	// Long strokes run down every strip; the lining and the root of each strip are darker.
	float stroke = texture(brush, vec2(UV.x * 0.55 + seed * 3.7, UV.y * 0.09 + seed * 5.1)).r;
	vec3 base = mix(color_in(cloth.rgb), color_in(edge.rgb), (0.2 + 0.8 * fract(seed * 7.3)) * smoothstep(0.30, 1.0, along));
	base *= (0.55 + 0.9 * stroke) * (FRONT_FACING ? 1.0 : 0.6) * mix(0.75, 1.0, smoothstep(0.0, 0.35, along)) * (1.0 - mix(0.15, 0.45 * side * side, near));
	vec3 color = light_person(base, n, world_pos, eye, lamp, stroke - 0.5, 0.0, 4.0);
#ifdef DRAWN
	// In ink, for a painted frame (ink_frame.gd): the light cut out along each strip.
	float light = smoothstep(0.62, 0.70, dot(n, normalize(vec3(-0.4, 0.75, 0.0) + eye * 0.5)) + (stroke - 0.5) * 0.5);
	ALBEDO = color_out(mix(dark, pale, light * along));
	ALPHA = 1.0;
#else
	EMISSION = color_out(inked(color, n, eye, stroke - 0.5, world_pos.y - ink));
	ALBEDO = color_out(base * over_the_ink(stroke - 0.5, world_pos.y - ink));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	sunned = (1.0 - in_the_room(world_pos)) * sun_reaches(world_pos.y, distance(CAMERA_POSITION_WORLD, world_pos), paint_sunline, paint_sun_reach);
	grain = stroke - 0.5;
	edge_light = 4.0;
#endif
}
