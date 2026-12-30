shader_type spatial;

// Metal that Steel or Iron feels: a cold edge on the thing itself (targetable.gd light()). People show
// theirs in their own paint: keep these numbers the same as in character_painted.gdshader.
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;

instance uniform float lit : instance_index(9) = 0.0;

void fragment() {
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.7);
	ALBEDO = mix(vec3(0.16, 0.50, 1.0), vec3(0.72, 0.90, 1.0), edge) * (0.30 + 1.5 * edge) * lit;
	ALPHA = clamp(0.10 + edge, 0.0, 1.0);
}
