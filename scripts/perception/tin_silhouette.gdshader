shader_type spatial;

// Pass 20 — Tin body silhouettes (DEC-008, P-06).
// Used as `material_overlay` on the real, animated meshes of a detectable body,
// so the silhouette always has the body's current pose (no proxy capsules).
// Per fragment: where the scene depth says something opaque is in front of the
// body (the hidden parts) it is filled solid. Pass 25 (beta feedback): where the
// body is in view it gets a blue OUTLINE (rim) and a faint tint instead, so people
// read inside the mist too and Tin is more than clearing the fog.
// Fill colour is exactly #008CFF (0, 140, 255); `exposure_compensation` undoes
// the night-vision exposure so the displayed colour stays that value.

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, blend_mix, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec4 tin_color : source_color = vec4(0.0, 0.5490196, 1.0, 1.0);
uniform float fill_alpha = 1.0;
uniform float exposure_compensation = 1.0;
// m of him along one ray: clothes, the arm behind his chest. What he hides of himself is not drawn,
// or a man in armour a step away is a white ghost and you do not see his blow coming (2026-12-29).
uniform float himself = 0.6;
// You do not hide him either: what is behind your own back stays behind it.
uniform vec3 you = vec3(0.0, -1000.0, 0.0);
uniform float outline_alpha = 1.0;
uniform float visible_tint_alpha = 0.18;
// Director 2026-12-16: behind walls Tin shows only what it HEARS. `echo` (1 = just heard,
// 0 = forgotten) fades the ghost; `since` (s since the sound) runs a bright band up the body.
instance uniform float echo : instance_index(0) = 0.0;
instance uniform float since : instance_index(1) = 99.0;
uniform float pulse_rise_seconds = 0.45;
uniform float body_height = 1.9;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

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
	float behind = scene_z - VERTEX.z;
	vec3 there = (INV_VIEW_MATRIX * vec4(VERTEX * (scene_z / VERTEX.z), 1.0)).xyz - you;
	// View space looks down -Z: a more negative z is farther away.
	ALBEDO = tin_color.rgb / max(exposure_compensation, 0.001);
	if (behind < 0.015 - 0.001 * VERTEX.z) {
		float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
		// Close by you see him with your own eyes: what is left is his edge.
		float far = smoothstep(4.0, 14.0, -VERTEX.z);
		ALPHA = max(smoothstep(mix(0.75, 0.55, far), 0.95 - 0.05 * far, rim) * outline_alpha * mix(0.7, 1.0, far), visible_tint_alpha * far);
	} else if (behind < himself || dot(there.xz, there.xz) < 0.3 && abs(there.y - 1.0) < 1.1) {
		ALPHA = 0.0;
	} else {
		float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
		float e = echo * echo;
		// Ghost: a soft body with a glowing edge (no fine detail: it would shimmer at distance).
		float ghost = e * (0.34 + 0.4 * pow(rim, 1.6));
		// Pulse: a band that climbs the body as the sound arrives, then is gone.
		float h = (world_pos.y - NODE_POSITION_WORLD.y) / body_height;
		float t = since / pulse_rise_seconds;
		float bd = (h - t) * 7.0;  // squared by hand: pow() of a negative base is NaN in GLSL
		float band = exp(-bd * bd) * (1.0 - smoothstep(0.7, 1.2, t));
		float flash = (1.0 - smoothstep(0.0, 0.25, since)) * 0.35;
		ALPHA = clamp(ghost + (band * 0.8 + flash) * step(since, 2.0) * echo, 0.0, 1.0) * fill_alpha;
		ALBEDO = mix(ALBEDO, vec3(1.0), clamp(band + flash, 0.0, 1.0) * 0.6) / max(exposure_compensation, 0.001);
	}
}
