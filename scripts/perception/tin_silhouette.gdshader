shader_type spatial;

// Pass 20 — Tin body silhouettes (DEC-008, P-06).
// Used as `material_overlay` on the real, animated meshes of a detectable body,
// so the silhouette always has the body's current pose (no proxy capsules).
// Per fragment: drawn ONLY where the scene depth says something opaque is in
// front of the body (the hidden parts). Where the body is directly visible the
// fragment is discarded, so there is no blue double layer over it.
// Fill colour is exactly #008CFF (0, 140, 255); `exposure_compensation` undoes
// the night-vision exposure so the displayed colour stays that value.

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, blend_mix, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec4 tin_color : source_color = vec4(0.0, 0.5490196, 1.0, 1.0);
uniform float fill_alpha = 1.0;
uniform float exposure_compensation = 1.0;
uniform float depth_bias = 0.08;

float scene_view_z(vec2 uv, mat4 inv_proj) {
	float raw = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv * 2.0 - 1.0, raw * 2.0 - 1.0);
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, raw);
#endif
	vec4 v = inv_proj * vec4(ndc, 1.0);
	return v.z / v.w;
}

void fragment() {
	float scene_z = scene_view_z(SCREEN_UV, INV_PROJECTION_MATRIX);
	// View space looks down -Z: a more negative z is farther away.
	if (VERTEX.z > scene_z - depth_bias) {
		discard;
	}
	ALBEDO = tin_color.rgb / max(exposure_compensation, 0.001);
	ALPHA = fill_alpha;
}
