shader_type spatial;

// Pass 15 — Allomantic Sight threads, book style.
// Thin, translucent, slightly luminous blue lines from the chest to each metal source.
// Per-line brightness comes from the vertex colour alpha (mass, distance, occlusion).
// Temporally stable: no noise, no flicker. A very slow, faint pulse travels toward the
// metal so the eye reads the direction without visual noise.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 sight_color : source_color = vec4(0.30, 0.62, 1.0, 1.0);
uniform float glow_strength = 1.6;
uniform float pulse_amount = 0.12;

void fragment() {
	float across = abs(UV.y - 0.5) * 2.0;
	float core = 1.0 - smoothstep(0.0, 0.45, across);
	float halo = 1.0 - smoothstep(0.25, 1.0, across);
	// Fade in from the chest so the thread never paints over the character.
	float start_fade = smoothstep(0.0, 0.10, UV.x);
	float pulse = 1.0 + pulse_amount * sin((UV.x * 6.0 - TIME * 1.4) * 3.14159);
	float strength = (core * 0.85 + halo * 0.30) * start_fade * pulse;
	vec3 rgb = mix(sight_color.rgb, vec3(0.86, 0.95, 1.0), core * 0.55) * COLOR.rgb;
	ALBEDO = rgb * glow_strength;
	ALPHA = clamp(strength * COLOR.a * sight_color.a, 0.0, 1.0);
}
