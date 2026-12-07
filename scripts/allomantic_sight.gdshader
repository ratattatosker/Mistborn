shader_type spatial;

// Pass 15 — Allomantic Sight outline for the highlighted metal only.
// A calm blue rim on the object's real surface. No interior noise, no flicker.
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 sight_color : source_color = vec4(0.30, 0.66, 1.0, 0.7);
uniform float pulse_speed = 1.6;
uniform float glow_strength = 2.2;

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float rim = pow(clamp(1.0 - abs(dot(n, v)), 0.0, 1.0), 2.4);
	float pulse = 0.88 + 0.12 * sin(TIME * pulse_speed);
	float energy = (0.10 + rim * 0.90) * pulse;
	vec3 rgb = mix(sight_color.rgb, vec3(0.88, 0.96, 1.0), rim * 0.6);
	ALBEDO = rgb * glow_strength;
	ALPHA = clamp(sight_color.a * energy, 0.0, 1.0);
}
