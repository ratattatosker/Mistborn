shader_type spatial;
// Multiplies the ground: a soft blot, cool like the shadows of the city.
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;

varying float strength;

void vertex() {
	strength = INSTANCE_CUSTOM.r;
}

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float dark = (1.0 - smoothstep(0.15, 1.0, r)) * strength;
	ALBEDO = mix(vec3(1.0), vec3(0.22, 0.25, 0.33), dark * 0.85);
}
