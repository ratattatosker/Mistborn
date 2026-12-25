shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, world_vertex_coords;

// The city on the small map, standing up out of its stain of ink (director 2026-12-24). It does not
// give colours but what minimap.gdshader needs to paint them: red = how light the stroke is, green =
// forbidden ground (and metal, map_metals.gdshader), blue = whether its foot is inside the stain,
// so that towers rise out of it whole.

uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D washes : repeat_enable, filter_linear;
uniform sampler2D field : filter_linear, repeat_disable;
uniform float px = 1.0;    // metres in a pixel where you stand
uniform float lens = 0.3;  // tangent of half the camera's angle
uniform float sheet = 0.0; // 1 = the ground
const int MOST = 16;
uniform int zones = 0;
uniform vec4 forbidden[MOST];
varying vec3 at;
varying vec3 nn;
varying vec2 face;
varying vec2 half_face;
varying vec3 foot;  // where it stands on the ground, as the camera sees it

// sRGB to light without its three powers: a cubic that strays five levels of 256 at most, in the darkest ink.
vec3 lin(vec3 c) { return c * (c * (c * 0.305306 + 0.682171) + 0.012523); }
float mottle(vec3 p) { return smoothstep(0.30, 0.75, textureLod(brush, p.xz / 190.0 + vec2(0.3, 0.1), 0.0).r); }
float streaks(vec3 p) { return textureLod(brush, p.xz / 70.0 + p.y * 0.02, 0.0).r; }
float pen(float d, float w) { return 1.0 - smoothstep(w - px * 0.5, w + px * 0.6, d); }

void vertex() {
	at = VERTEX;
	nn = NORMAL;
	face = UV;
	half_face = abs(UV);
	foot = (VIEW_MATRIX * vec4(at.x, 0.0, at.z, 1.0)).xyz;
}

void fragment() {
	vec2 uv = foot.xy / (-foot.z * lens) * vec2(0.5, -0.5) + 0.5;
	vec2 on_wash = clamp((uv - vec2(0.5, 0.56)) * 1.10 + 0.5, 0.03, 0.97);
	float stain = smoothstep(0.04, 0.70, texture(washes, on_wash * vec2(0.5, 1.0)).a) * step(0.01, -foot.z);
	float tone = 0.0;
	float red = 0.0;
	if (sheet > 0.5 || (nn.y > 0.9 && at.y < 0.8)) {
		float haze = mottle(at);
		if (sheet < 0.5) {
			tone = 0.10 + 0.13 * haze + 0.16 * pen(min(half_face.x - abs(face.x), half_face.y - abs(face.y)), 0.4 * px) * step(0.5, half_face.x);
		} else {
			float bank = texture(field, (at.xz - vec2(-2100.0, -1000.0)) / vec2(3500.0, 1800.0)).g * 64.0 - 10.0;
			tone = 0.05 + 0.13 * haze;
			tone = mix(tone, 0.015 + 0.05 * haze, smoothstep(-1.0, 1.0, bank));
			float ripple = abs(fract(sqrt(max(bank, 0.0) * 1.1)) - 0.5) / max(fwidth(sqrt(max(bank, 0.0) * 1.1)), 0.0001);
			tone += step(1.0, bank) * 0.16 * (1.0 - smoothstep(0.4, 1.2, ripple)) + 0.30 * pen(abs(bank), 0.6 * px);
			for (int i = 0; i < zones; i++) {
				vec2 p = at.xz - forbidden[i].xy;
				vec2 s = forbidden[i].zw;
				if (all(greaterThan(p, vec2(0.0))) && all(lessThan(p, s))) {
					vec2 rim = min(p, s - p);
					red = max(pen(abs(fract((p.x + p.y) / 9.0) - 0.5) * 6.4, 0.5 * px) * 0.45, pen(min(rim.x, rim.y), 0.9 * px) * 0.8);
				}
			}
		}
	} else {
		float h = at.y;
		float lit = clamp(dot(nn, normalize(vec3(-0.62, 0.55, -0.42))), -1.0, 1.0) * 0.5 + 0.5;
		vec2 e = half_face - abs(face);
		float seen = smoothstep(2.5, 7.0, 2.0 * min(half_face.x, half_face.y) / px);
		float rim = pen(min(e.x, e.y), 0.45 * px) * seen;
		if (nn.y > 0.15) {
			tone = (0.30 + 0.46 * smoothstep(6.0, 26.0, h) + 0.22 * smoothstep(28.0, 60.0, h)) * mix(0.62, 1.0, lit) * mix(0.78, 1.12, streaks(at));
			tone = max(tone, rim * mix(0.62, 0.98, smoothstep(5.0, 26.0, h)));
		} else {
			float hatch = mix(1.0, smoothstep(0.35, 0.65, abs(fract(h / 3.4) - 0.5) * 2.0), smoothstep(1.6, 0.8, px));
			tone = (0.05 + 0.34 * lit * lit) * mix(0.50, 1.0, hatch) + (h < 9.0 ? 0.10 * mottle(at) * (1.0 - smoothstep(0.0, 9.0, h)) : 0.0);
			tone = max(tone, rim * 0.55);
		}
		if (half_face.x < 0.01) {
			// A round tower or a spire: one side catches the light.
			tone = mix(0.10, 0.86, smoothstep(0.42, 0.95, lit)) * mix(0.85, 1.1, streaks(at));
		}
	}
	ALBEDO = lin(clamp(vec3(tone, red, stain), 0.0, 1.0));
}
