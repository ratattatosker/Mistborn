shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, world_vertex_coords;
#include "map_paper.gdshaderinc"

// The sheet under the houses: paper, the river's lines, the mist drawn with a pen outside the wall
// (tools/luthadel/bruma.py) and forbidden ground; where Steel has lit it, the mist itself.

const vec2 SHEET_AT = vec2(-2100.0, -1000.0);
const vec2 SHEET = vec2(3500.0, 1800.0);
uniform sampler2D mist : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;
uniform sampler2D field : filter_linear, repeat_disable;  // R out of the wall, G into the water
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
	vec3 where_ = texture(field, on_sheet).rgb;
	float out_city = max(where_.r * where_.r * 900.0 - 6.0, 0.0);
	float bank = where_.g * 64.0 - 10.0;
	float curls = texture(mist, on_sheet).r * (1.0 - smoothstep(-9.0, -3.0, bank));
	// ------------------------------------------------------------------ ink
	vec3 A = PAPER * (0.985 + 0.10 * (b.r - 0.5) + 0.05 * (b2.r - 0.5));
	A = mix(A, PAPER * vec3(0.76, 0.785, 0.83) * (1.0 + 0.16 * (b.r - 0.5)), smoothstep(0.0, 70.0, out_city) * (0.92 - 0.30 * smoothstep(250.0, 900.0, out_city)));
	A *= 1.0 - 0.10 * exp(-abs(out_city - 14.0) / 16.0) * step(0.01, out_city);
	float line = curls * 0.80;
	if (bank > 0.0) {
		A = mix(PAPER * vec3(0.58, 0.64, 0.70), PAPER * vec3(0.80, 0.84, 0.87), smoothstep(0.0, 9.0, bank)) * (0.98 + 0.1 * (b2.r - 0.5));
		float k = sqrt(bank * 1.9) + (vn(at.xz * 0.06) - 0.5) * 0.7;  // closer together by the bank
		float g = abs(fract(k) - 0.5) / max(fwidth(k), 0.0001) * px;
		line = pen(g, 0.30 * px) * 0.65 * smoothstep(0.30, 0.55, vn(at.xz * 0.035 + 9.0) + 0.10) * smoothstep(2.2, 1.1, px);
		line = max(line, pen(bank, 0.9 * px));
	}
	for (int i = 0; i < zones; i++) {
		vec2 p = at.xz - forbidden[i].xy;
		vec2 s = forbidden[i].zw;
		if (all(greaterThan(p, vec2(0.0))) && all(lessThan(p, s))) {
			float g = abs(fract((p.x + p.y) / 7.0) - 0.5) * 7.0 * 0.7071;
			vec2 rim = min(p, s - p);
			A = mix(A, vec3(0.62, 0.13, 0.10), max(pen(g, 0.5 * px) * 0.55, pen(min(rim.x, rim.y), 1.1 * px) * 0.8));
		}
	}
	// Where a quarter has not been drawn yet: the pencil's ruled lines, waiting.
	float bare = (1.0 - drawn_at(at.xz)) * step(out_city, 0.01) * step(bank, 0.0);
	vec2 rule = abs(fract(at.xz / 40.0) - 0.5) * 40.0;
	A = mix(A, PAPER * vec3(1.035, 1.03, 1.02), bare * 0.8);
	line = max(line, bare * 0.13 * max(pen(20.0 - rule.x, 0.3 * px), pen(20.0 - rule.y, 0.3 * px)));
	A = mix(A, INK, line);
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
