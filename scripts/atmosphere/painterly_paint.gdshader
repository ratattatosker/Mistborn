shader_type spatial;

// Director 2026-12-16 (Arcane), step 1 of 3: paint the solid scene. Full-screen quad drawn
// first among transparents (render_priority -120): it reads the opaque image and writes it
// back as flat, sharp-edged strokes (weighted Kuwahara over a hand-wobbled sample grid).
// The ink lines (-110) and the mist (-100) are drawn over it, so lines stay crisp.

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, blend_mix;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float radius_px = 6.0;
uniform float warp_px = 4.0;
uniform float sharpness = 8.0;

float luma(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.0, 1.0);
}

void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	// Keep strokes the same size on screen whatever the resolution (tuned at 720p).
	float k = VIEWPORT_SIZE.y / 720.0;
	float r = radius_px * k;
	vec2 sp = FRAGCOORD.xy / k;
	vec2 warp = (vec2(vnoise(sp * 0.02), vnoise(sp * 0.02 + 17.3)) - 0.5) * warp_px * k;
	vec2 uv = SCREEN_UV + warp * px;
	vec3 acc = vec3(0.0);
	float wsum = 0.0;
	for (int q = 0; q < 4; q++) {
		vec2 dir = vec2(q == 1 || q == 3 ? 1.0 : -1.0, q >= 2 ? 1.0 : -1.0);
		vec3 m = vec3(0.0);
		vec3 m2 = vec3(0.0);
		// 2x2 bilinear taps per quadrant (16 in all, was 36): each tap already
		// averages its neighbourhood, so the quadrant mean barely changes.
		for (int y = 0; y < 2; y++) {
			for (int x = 0; x < 2; x++) {
				vec2 o = (vec2(float(x), float(y)) * 0.5 + 0.25) * r * dir;
				vec3 c = texture(screen_tex, uv + o * px).rgb;
				m += c;
				m2 += c * c;
			}
		}
		m *= 0.25;
		vec3 v = abs(m2 * 0.25 - m * m);
		float w = 1.0 / (1.0 + pow((v.r + v.g + v.b) * 1000.0, sharpness * 0.125));
		acc += m * w;
		wsum += w;
	}
	vec3 col = acc / max(wsum, 1e-5);
	// Lights go on last, on top of the stroke: a brighter source pixel keeps its glow.
	vec3 src = texture(screen_tex, SCREEN_UV).rgb;
	col = mix(col, max(col, src), smoothstep(0.03, 0.15, luma(src) - luma(col)));
	ALBEDO = col;
	ALPHA = 1.0;
}
