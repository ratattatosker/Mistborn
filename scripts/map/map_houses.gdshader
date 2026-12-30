shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, world_vertex_coords;
#include "map_paper.gdshaderinc"

// The city's own walls and roofs on the big map (director 2026-12-24): where Steel has lit them, blue glass
// standing in the mist. On the paper they are an engraving (map_sheet.gdshader). UV says how far a face's
// edges are, in metres; COLOR is the paint of the real house, and its alpha what it is made of (CityMeshBuilder).

varying vec3 at;
varying vec3 nn;
varying vec2 face;
varying vec2 half_face;

void vertex() {
	at = VERTEX;
	nn = NORMAL;
	face = UV;
	half_face = abs(UV);
	VERTEX = lift(VERTEX);
}

void fragment() {
	float lit_up = steel_at(at.xz);
	if (lit_up < 0.5 || drawn_at(at.xz) < 0.5) {
		discard;
	}
	vec4 b = texture(brush, at.xz * 0.011 + at.y * 0.013);
	vec4 b2 = texture(brush, at.xz * 0.05 + at.y * 0.07);
	vec2 e = half_face - abs(face);
	float d = min(e.x, e.y);
	bool ground = nn.y > 0.9 && at.y < 0.8;
	bool metal = COLOR.a > 0.5 && COLOR.a < 0.8;
	bool glow = COLOR.a > 0.2 && COLOR.a < 0.5;
	bool palace = distance(at.xz, known[0].xy) < known[0].z;
	float small = min(half_face.x, half_face.y);
	float far = distance(at, CAMERA_POSITION_WORLD);
	float m = (fwidth(at.x) + fwidth(at.y) + fwidth(at.z)) * 0.75;
	float w = max(0.09, 0.75 * m);
	float edge = 1.0 - smoothstep(w * 0.35, w * 1.35, d + (b2.r - 0.5) * w * 0.8);
	float fine = smoothstep(2.5, 9.0, 2.0 * small / max(m, 0.0001));
	float halo = exp(-max(d, 0.0) / 0.8);
	float lit = dot(nn, normalize(vec3(-0.55, 0.62, 0.30))) * 0.5 + 0.5;
	float high = smoothstep(1.0, 24.0, at.y);
	vec3 C = mix(vec3(0.028, 0.060, 0.120), vec3(0.110, 0.270, 0.460), high * lit * lit * 1.25) * (0.78 + 0.62 * (b.r - 0.3));
	float close = exp(-max(far - 150.0, 0.0) / 420.0);
	C += vec3(0.34, 0.68, 0.96) * (edge * 0.80 * fine + halo * 0.15) * (0.18 + 0.82 * high) * mix(0.55, 1.05, b.r) * mix(0.35, 1.0, close);
	if (glow) {
		C = mix(C, COLOR.rgb * vec3(0.95, 0.80, 0.70), 0.55);
	}
	if (metal && !ground) {
		C = vec3(0.62, 0.88, 1.0) * mix(0.75, 1.0, b.r);
	}
	if (ground) {
		C = vec3(0.030, 0.062, 0.115) * (0.8 + 0.6 * (b.r - 0.4)) + vec3(0.10, 0.22, 0.34) * edge * 0.35 * fine;
	}
	vec3 mist = mix(vec3(0.085, 0.150, 0.235), vec3(0.120, 0.190, 0.275), smoothstep(200.0, 1100.0, far));
	C = mix(C, mist * (0.72 + 0.75 * (b.r - 0.3)), exp(-max(at.y, 0.0) / 5.0) * 0.72 * (metal ? 0.3 : 1.0));
	C = mix(C, mist, (1.0 - exp(-max(far - 200.0, 0.0) / 700.0)) * (metal ? 0.6 : 0.92));
	if (palace && !ground) {
		// Its spires are steel from foot to tip: the brightest thing there is.
		float side = dot(nn, normalize(vec3(-0.70, 0.30, 0.45))) * 0.5 + 0.5;
		C = mix(vec3(0.050, 0.125, 0.220), vec3(0.60, 0.86, 1.0), side * side * 0.85) * mix(0.8, 1.05, b.r);
		C = mix(mist, C, mix(0.30, 0.95, smoothstep(4.0, 60.0, at.y)));
	}
	float front = 4.0 * lit_up * (1.0 - lit_up);
	ALBEDO = lin(mix(C, vec3(0.55, 0.85, 1.0), front * front * 0.30));
}
