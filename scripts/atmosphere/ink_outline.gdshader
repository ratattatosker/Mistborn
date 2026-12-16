shader_type spatial;

// Director 2026-12-16 (Arcane): forms are drawn with a coloured ink line. Full-screen quad
// drawn before the mist (render_priority -110), so the mist softens far lines on its own.
// Lines come from geometry, not brightness: silhouettes from a jump in depth and creases
// from a jump in the normal (Forward+ only; Compatibility gets silhouettes alone).

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, blend_mix;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
uniform sampler2D nr_tex : hint_normal_roughness_texture, filter_nearest;
#endif
uniform vec4 ink_color : source_color = vec4(0.10, 0.06, 0.16, 1.0);
uniform float width_px = 2.4;
uniform float depth_threshold = 0.035;
uniform float normal_threshold = 0.75;
uniform float strength = 0.8;
uniform float fade_start = 12.0;
uniform float fade_end = 60.0;

float view_depth(vec2 uv, mat4 inv_proj) {
	float raw = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv * 2.0 - 1.0, raw * 2.0 - 1.0);
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, raw);
#endif
	vec4 v = inv_proj * vec4(ndc, 1.0);
	return -v.z / v.w;
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.0, 1.0);
}

void fragment() {
	vec2 px = width_px / VIEWPORT_SIZE;
	float dc = view_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	if (dc > fade_end) {
		discard;  // past the fade the line is zero: skip the other seven taps (sky, far city)
	}
	float d1 = view_depth(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float d2 = view_depth(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float d3 = view_depth(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float d4 = view_depth(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	// Silhouette: this pixel is in front of a neighbour by a clear jump.
	float jump = max(max(d1, d2), max(d3, d4)) - dc;
	float line = smoothstep(depth_threshold, depth_threshold * 2.5, jump / max(dc, 0.1));
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	vec3 nc = texture(nr_tex, SCREEN_UV).xyz * 2.0 - 1.0;
	vec3 n1 = texture(nr_tex, SCREEN_UV + vec2(px.x, 0.0)).xyz * 2.0 - 1.0;
	vec3 n3 = texture(nr_tex, SCREEN_UV + vec2(0.0, px.y)).xyz * 2.0 - 1.0;
	float crease = max(1.0 - dot(nc, n1), 1.0 - dot(nc, n3));
	// Creases only near the camera: far away they would fill small bodies with ink.
	line = max(line, smoothstep(normal_threshold, normal_threshold * 1.6, crease) * 0.45 * (1.0 - smoothstep(4.0, 14.0, dc)));
#endif
	float fade = 1.0 - smoothstep(fade_start, fade_end, dc);
	ALBEDO = ink_color.rgb;
	ALPHA = line * strength * fade * step(dc, 3000.0);
}
