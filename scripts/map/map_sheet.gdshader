shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, world_vertex_coords;
#include "map_paper.gdshaderinc"

// The sheet (director 2026-12-30): the city engraved in ink as a bird sees it, house by house, every one with
// its walls, its roof and its lit windows (tools/luthadel/tinta.py); the mist drawn with a pen outside the wall
// (tools/luthadel/bruma.py) and forbidden ground. Where Steel has lit it, the mist itself. A quarter that has
// not been drawn shows no more than what anyone knows: its avenues, the river, the wall and what towers over it.

const vec2 SHEET_AT = vec2(-2100.0, -1000.0);
const vec2 SHEET = vec2(3500.0, 1800.0);
const vec2 CITY_AT = vec2(-1280.0, -760.0);
const vec2 CITY = vec2(1840.0, 1320.0);
const float GRAIN = 1840.0 / 5520.0;  // metres in a dot of the engraving
uniform sampler2D engraving : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;
uniform sampler2D mist : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;
uniform sampler2D field : filter_linear, repeat_disable;  // R out of the wall, G into the water, B what anyone knows, A into an avenue
uniform int zones = 0;
uniform vec4 forbidden[MOST];  // x, z, width, depth
varying vec3 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float lit_up = steel_at(at.xz);
	vec4 b = texture(brush, at.xz * 0.0040);
	vec4 b2 = texture(brush, at.xz * 0.017 + 0.3);
	vec2 on_sheet = (at.xz - SHEET_AT) / SHEET;
	vec4 where_ = texture(field, on_sheet);
	float out_city = max(where_.r * where_.r * 900.0 - 6.0, 0.0);
	float bank = where_.g * 64.0 - 10.0;
	float curls = texture(mist, on_sheet).r * (1.0 - smoothstep(-9.0, -3.0, bank));
	// ------------------------------------------------------------------ ink
	vec3 A = PAPER * (0.985 + 0.10 * (b.r - 0.5) + 0.05 * (b2.r - 0.5));
	A = mix(A, PAPER * vec3(0.76, 0.785, 0.83) * (1.0 + 0.16 * (b.r - 0.5)), smoothstep(0.0, 70.0, out_city) * (0.92 - 0.30 * smoothstep(250.0, 900.0, out_city)));
	A *= 1.0 - 0.10 * exp(-abs(out_city - 14.0) / 16.0) * step(0.01, out_city);
	A = mix(A, PAPER * vec3(0.77, 0.825, 0.865) * (0.98 + 0.12 * (b2.r - 0.5)), smoothstep(-0.8, 1.6, bank));
	float drawn = drawn_at(at.xz);
	float known_by_all = smoothstep(0.35, 0.65, where_.b);
	vec2 on_city = (at.xz - CITY_AT) / CITY;
	float cut = texture(engraving, on_city, -0.6).r * step(max(abs(on_city.x - 0.5), abs(on_city.y - 0.5)), 0.5);
	float soft = clamp(0.5 * px / GRAIN, 0.18, 0.5);  // near, the edge of the ink stays sharp
	cut = smoothstep(0.5 - soft, 0.5 + soft, cut) * max(drawn, known_by_all);
	float line = max(curls * 0.80 * (1.0 - smoothstep(-6.0, 6.0, -out_city + 4.0) * step(out_city, 0.01)), cut);
	for (int i = 0; i < zones; i++) {
		vec2 p = at.xz - forbidden[i].xy;
		vec2 s = forbidden[i].zw;
		if (all(greaterThan(p, vec2(0.0))) && all(lessThan(p, s))) {
			float apart = max(7.0, px * 7.0);
			float g = abs(fract((p.x + p.y) / apart) - 0.5) * apart * 0.7071;
			vec2 rim = min(p, s - p);
			A = mix(A, vec3(0.66, 0.13, 0.10), max(pen(g, 0.6 * px) * 0.65, pen(min(rim.x, rim.y), 1.2 * px)));
		}
	}
	// Where a quarter has not been drawn yet: its avenues, two lines each.
	float bare = (1.0 - drawn) * (1.0 - known_by_all) * step(out_city, 0.01) * step(bank, 0.0);
	line = max(line, bare * 0.62 * pen(abs(where_.a - 0.5) * 16.0 + (b2.g - 0.5) * px, 0.55 * px));
	A = mix(A, INK, line * mix(0.86, 1.0, smoothstep(0.2, 0.6, b2.r)));
	// It was folded in pockets for years.
	vec2 fold = (at.xz - vec2(-358.0, -98.0)) / vec2(640.0, 560.0);
	vec2 fd = (fold - floor(fold + 0.5)) * vec2(640.0, 560.0);
	A *= 1.0 + 0.030 * (smoothstep(-26.0, 0.0, fd.x) * step(fd.x, 0.0) - smoothstep(26.0, 0.0, fd.x) * step(0.0, fd.x))
			+ 0.026 * (smoothstep(-26.0, 0.0, fd.y) * step(fd.y, 0.0) - smoothstep(26.0, 0.0, fd.y) * step(0.0, fd.y));
	// ------------------------------------------------------------------ Steel
	float far = distance(at, CAMERA_POSITION_WORLD);
	vec3 fog = mix(vec3(0.085, 0.150, 0.235), vec3(0.120, 0.190, 0.275), smoothstep(200.0, 1100.0, far));
	vec3 C = fog * (0.72 + 0.85 * (b.r - 0.3) + 0.40 * (b2.r - 0.5));
	// The same curls, alight, run through the streets too.
	vec2 t = abs(fract((at.xz / vec2(800.0, 1100.0) + vec2(0.31, 0.62)) * 0.5) * 2.0 - 1.0);
	curls = mix(texture(mist, vec2(0.03 + 0.20 * t.x, 0.05 + 0.60 * t.y)).r, curls, smoothstep(0.0, 60.0, out_city));
	C += vec3(0.20, 0.38, 0.52) * curls * 0.62 * mix(0.55, 1.15, b.r);
	if (bank > 0.0) {
		C = vec3(0.030, 0.070, 0.125) + vec3(0.12, 0.25, 0.36) * pen(abs(fract(sqrt(bank * 1.9)) - 0.5), 0.05) * 0.4;
	}
	C = mix(C, fog, (1.0 - exp(-max(far - 200.0, 0.0) / 700.0)) * 0.92);
	float front = 4.0 * lit_up * (1.0 - lit_up);
	vec3 col = mix(A, C, smoothstep(0.35, 0.65, lit_up));
	col = mix(col, vec3(0.55, 0.85, 1.0), front * front * 0.45);
	ALBEDO = lin(col);
}
