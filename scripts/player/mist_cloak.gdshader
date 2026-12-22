shader_type spatial;
// Mistcloak: every vertex sits on a sheet spanned by the simulated guide chains of
// mist_cloak.gd. UV = (guide, node) on that sheet; UV2 = (strip seed, depth below the sheet).
render_mode cull_disabled, world_vertex_coords, specular_disabled;

const int GUIDES = 14;
const int NODES = 7;
uniform vec3 points[98];
uniform vec4 cloth : source_color = vec4(0.29, 0.30, 0.33, 1.0);
uniform vec4 edge : source_color = vec4(0.49, 0.51, 0.56, 1.0);
uniform float flutter = 0.0;
uniform float clock = 0.0;
uniform vec3 carry = vec3(0.0);
varying float seed;
varying float along;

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
	vec3 p = sheet(UV.x, UV.y);
	float s0 = clamp(UV.x, 0.4, float(GUIDES) - 1.4);
	vec3 across = sheet(s0 + 0.4, UV.y) - sheet(s0 - 0.4, UV.y);
	float t0 = clamp(UV.y, 0.15, float(NODES) - 1.15);
	vec3 down = sheet(UV.x, t0 + 0.15) - sheet(UV.x, t0 - 0.15);
	vec3 n = cross(across, down);
	n = length(n) > 0.00001 ? normalize(n) : vec3(0.0, 1.0, 0.0);
	seed = UV2.x;
	along = UV.y / float(NODES - 1);
	float loose = along * along;
	p += n * (UV2.y + loose * (0.02 + flutter * 0.07) * sin(clock * (3.0 + flutter * 9.0) + seed * 40.0 - UV.y * 1.7));
	VERTEX = p + carry;
	NORMAL = n;
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	float weave = 0.85 + 0.15 * sin(UV.x * 90.0 + seed * 20.0);
	ALBEDO = mix(cloth.rgb, edge.rgb, (0.25 + 0.75 * fract(seed * 7.3)) * smoothstep(0.35, 1.0, along)) * weave;
	ROUGHNESS = 1.0;
}
