shader_type spatial;

// Pass 20 — listening echo: where a sound SEEMS to come from (an estimate).
// Expanding rings on a horizontal disc. Warm off-white, so it never reads as
// Tin's blue body fill or Sight's blue metal threads. Seen through walls on
// purpose (it is hearing), drawn above the mist.
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform vec4 echo_color : source_color = vec4(0.95, 0.88, 0.75, 1.0);
uniform float age = 0.0;        // 0..1 over the trace's life
uniform float strength = 1.0;   // how clearly it was heard
uniform float uncertainty = 0.3; // 0 = precise, 1 = vague (wider, softer rings)

void fragment() {
	vec2 c = UV - 0.5;
	float r = length(c) * 2.0;
	float t = fract(TIME * 0.9);
	float ring = 0.0;
	for (int i = 0; i < 2; i++) {
		float rr = fract(t + float(i) * 0.5);
		float w = mix(0.035, 0.12, uncertainty);
		ring += (1.0 - smoothstep(0.0, w, abs(r - rr))) * (1.0 - rr);
	}
	float core = (1.0 - smoothstep(0.0, mix(0.10, 0.30, uncertainty), r)) * 0.9;
	float fade = (1.0 - age) * clamp(strength * 1.4, 0.25, 1.0);
	float a = (ring + core) * fade * (1.0 - smoothstep(0.9, 1.0, r));
	ALBEDO = echo_color.rgb * a * 2.8;
	ALPHA = a;
}
