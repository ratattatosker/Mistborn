shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, world_vertex_coords;

// The city on the small map, standing up out of its stain of ink like a scratchboard: black walls with their
// edges scratched light, pale roofs hatched on the side away from the light (director 2026-12-30: drawn, and
// in relief). When you fly the houses sink to faint blocks and only the river, the wall, the avenues and what
// towers over the roofs are left. It does not give colours but what minimap.gdshader needs to paint them:
// red = how light the stroke is, green = forbidden ground (and metal, map_metals.gdshader), blue = whether
// its foot is inside the stain, so that towers rise out of it whole.

uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D washes : repeat_enable, filter_linear;
uniform sampler2D field : filter_linear, repeat_disable;
uniform float px = 1.0;    // metres in a pixel where you stand
uniform float lens = 0.3;  // tangent of half the camera's angle
uniform float sheet = 0.0; // 1 = the ground
uniform float flight = 0.0; // 1 = you are flying
uniform vec3 light = vec3(-0.62, 0.55, -0.42); // from your left, however you turn
const int MOST = 16;
uniform int zones = 0;
uniform vec4 forbidden[MOST];
varying vec3 at;
varying vec3 nn;
varying vec2 face;
varying vec2 half_face;
varying vec3 foot;  // where it stands on the ground, as the camera sees it

// sRGB to light without its three powers: a cubic that strays five levels of 256 at most, in the darkest ink.
// Compatibility keeps what it is given in a picture apart.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 lin(vec3 c) { return c; }
#else
vec3 lin(vec3 c) { return c * (c * (c * 0.305306 + 0.682171) + 0.012523); }
#endif
float mottle(vec3 p) { return smoothstep(0.30, 0.75, textureLod(brush, p.xz / 190.0 + vec2(0.3, 0.1), 0.0).r); }
// What still stands when you fly: 0 a house, 1 a tower.
float towers_over(float h) { return smoothstep(23.0, 26.0, h); }
// Strokes every `apart` metres, `share` of them ink.
float hatch(float d, float apart, float share) {
	return 1.0 - smoothstep(share * 0.5 * apart - 0.6 * px, share * 0.5 * apart + 0.6 * px, abs(fract(d / apart) - 0.5) * apart);
}
float pen(float d, float w) { return 1.0 - smoothstep(w - px * 0.5, w + px * 0.6, d); }

void vertex() {
	at = VERTEX;
	nn = NORMAL;
	face = UV;
	half_face = abs(UV);
	VERTEX.y *= mix(1.0, max(towers_over(at.y), 0.06), flight);
	foot = (VIEW_MATRIX * vec4(at.x, 0.0, at.z, 1.0)).xyz;
}

void fragment() {
	vec2 uv = foot.xy / (-foot.z * lens) * vec2(0.5, -0.5) + 0.5;
	vec2 on_wash = clamp((uv - vec2(0.5, 0.56)) * 1.10 + 0.5, 0.03, 0.97);
	float stain = smoothstep(0.04, 0.70, texture(washes, on_wash * vec2(0.5, 1.0)).a) * step(0.01, -foot.z);
	float tone = 0.0;
	float red = 0.0;
	float h = at.y;
	float shaky = sin(dot(at, vec3(0.23, 0.6, 0.31))) * 0.45 * px;  // the hand
	if (sheet > 0.5 || (nn.y > 0.9 && h < 0.8)) {
		float haze = mottle(at);
		vec4 where_ = texture(field, (at.xz - vec2(-2100.0, -1000.0)) / vec2(3500.0, 1800.0));
		float road = smoothstep(-0.5, 0.5, (where_.a - 0.5) * 16.0);
		tone = 0.07 + 0.11 * haze + 0.13 * road * (0.6 + 0.4 * flight);
		if (sheet > 0.5) {
			float bank = where_.g * 64.0 - 10.0;
			float out_city = where_.r * where_.r * 900.0;
			tone = mix(tone, 0.015 + 0.05 * haze, smoothstep(-1.0, 1.0, bank));
			float ripple = abs(fract(sqrt(max(bank, 0.0) * 1.1)) - 0.5) / max(fwidth(sqrt(max(bank, 0.0) * 1.1)), 0.0001);
			tone += step(1.0, bank) * 0.20 * (1.0 - smoothstep(0.4, 1.2, ripple)) + (0.30 + 0.30 * flight) * pen(abs(bank + shaky), 0.7 * px);
			tone = max(tone, flight * 0.75 * pen(abs(out_city - 5.0 + shaky), 1.1 * px));
		}
		for (int i = 0; i < zones; i++) {
			vec2 p = at.xz - forbidden[i].xy;
			vec2 s = forbidden[i].zw;
			if (all(greaterThan(p, vec2(0.0))) && all(lessThan(p, s))) {
				vec2 rim = min(p, s - p);
				red = max(red, max(0.42 * hatch(p.x + p.y, 8.0, 0.45), 0.95 * pen(min(rim.x, rim.y), 1.6 * px)));
			}
		}
	} else {
		float lit = dot(nn, light) * 0.5 + 0.5;
		vec2 e = half_face - abs(face);
		float seen = smoothstep(2.5, 7.0, 2.0 * min(half_face.x, half_face.y) / px);
		float rim = pen(min(e.x, e.y) + shaky, 0.8 * px) * seen;
		if (half_face.x < 0.01) {
			// A round tower or a spire: one side catches the light.
			tone = mix(0.06, 0.88, smoothstep(0.50, 0.62, lit + shaky * 0.05));
		} else if (nn.y > 0.15) {
			tone = 0.62 + 0.18 * smoothstep(6.0, 26.0, h) + 0.16 * smoothstep(28.0, 60.0, h);
			float away = smoothstep(0.74, 0.60, lit);
			tone *= 1.0 - 0.85 * away * hatch(face.x + shaky, max(2.4, 4.0 * px), 0.55) * mix(0.6, 1.0, seen);
			tone = mix(tone, 0.03, rim);
			tone = mix(tone, 0.10 + 0.13 * rim, flight * (1.0 - towers_over(h)));
		} else {
			tone = max(0.04 + 0.10 * lit * lit, rim * 0.50);
		}
	}
	ALBEDO = lin(clamp(vec3(tone, red, stain), 0.0, 1.0));
}
