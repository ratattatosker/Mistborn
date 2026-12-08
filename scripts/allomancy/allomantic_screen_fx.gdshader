shader_type canvas_item;

// Pass 15 — full-screen grade for Allomantic Sight and Focus.
//  sight_amount: world dims and drains towards cold grey so the blue threads pop (books:
//                the lines are what you notice, the world recedes).
//  focus_amount: bullet-time. Strong desaturation, cool tint, heavy vignette and a soft
//                radial "time ripple" on entry (ripple_t goes 0→1 once).
// Works on Forward+ and Compatibility (uses only the screen texture).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float sight_amount : hint_range(0.0, 1.0) = 0.0;
uniform float focus_amount : hint_range(0.0, 1.0) = 0.0;
uniform float ripple_t : hint_range(0.0, 1.0) = 1.0;
uniform vec4 sight_tint : source_color = vec4(0.62, 0.72, 0.86, 1.0);
uniform vec4 focus_tint : source_color = vec4(0.70, 0.84, 1.0, 1.0);
// Pass 24 (bible S-PE-02 / S-ES-03):
//  drag_amount: Pewter drag — blurred edges, drained colour, a slow heavy pulse.
//  stun_white:  Tin overload by light — the screen burns white, then fades.
//  stun_double: Tin overload by noise — doubled, swimming image.
uniform float drag_amount : hint_range(0.0, 1.0) = 0.0;
uniform float stun_white : hint_range(0.0, 1.0) = 0.0;
uniform float stun_double : hint_range(0.0, 1.0) = 0.0;
uniform float fx_time = 0.0;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - 0.5;
	float r = length(centered * vec2(1.6, 1.0));

	// Entry ripple: a thin ring expanding from the centre that slightly bends the image.
	float ring = 0.0;
	if (ripple_t < 1.0) {
		float radius = ripple_t * 1.2;
		ring = (1.0 - smoothstep(0.0, 0.07, abs(r - radius))) * (1.0 - ripple_t);
		uv += normalize(centered + 0.0001) * ring * 0.012;
	}

	vec3 col = texture(screen_tex, uv).rgb;
	// Pewter drag: a soft blur that grows towards the edges (tired eyes), 6 taps.
	if (drag_amount > 0.001) {
		float blur = drag_amount * 0.0065 * (0.35 + 1.6 * r);
		vec3 acc = col;
		for (int k = 0; k < 6; k++) {
			float a = 6.2831853 * float(k) / 6.0 + 0.4;
			acc += texture(screen_tex, uv + vec2(cos(a), sin(a)) * blur).rgb;
		}
		col = acc / 7.0;
	}
	// Tin noise overload: a doubled image that swims sideways.
	if (stun_double > 0.001) {
		vec2 off = vec2(0.012 * sin(fx_time * 9.0), 0.004 * cos(fx_time * 7.0)) * stun_double;
		col = mix(col, (texture(screen_tex, uv + off).rgb + texture(screen_tex, uv - off).rgb) * 0.5, 0.65 * stun_double);
	}
	// Allomantic blue (the Sight threads/outlines) is protected from the grade so the
	// lines stay vivid while everything else recedes.
	float allomantic_blue = smoothstep(0.12, 0.38, col.b - max(col.r, col.g) * 0.80);
	vec3 original = col;
	float l = luma(col);

	// Sight: desaturate ~55%, dim ~25%, cool grey.
	vec3 sight_col = mix(col, vec3(l) * sight_tint.rgb * 1.05, 0.55) * 0.78;
	col = mix(col, sight_col, sight_amount);

	// Focus: near monochrome, cool, raised blacks slightly for a "held breath" look.
	l = luma(col);
	vec3 focus_col = mix(col, vec3(l) * focus_tint.rgb, 0.82);
	focus_col = focus_col * 0.92 + vec3(0.012, 0.018, 0.03);
	col = mix(col, focus_col, focus_amount);
	col = mix(col, original * (1.0 + 0.25 * max(sight_amount, focus_amount)), allomantic_blue * max(sight_amount, focus_amount));

	// Vignette (always a touch, more in Sight/Focus).
	float vig_strength = 0.18 + 0.22 * sight_amount + 0.45 * focus_amount;
	float vig = smoothstep(0.45, 1.15, r);
	col *= 1.0 - vig * vig_strength;

	col += vec3(0.45, 0.70, 1.0) * ring * 0.25;
	// Pewter drag: colour drains and the edges darken with a slow, heavy pulse.
	if (drag_amount > 0.001) {
		float pulse = 0.5 + 0.5 * sin(fx_time * 1.7);
		col = mix(col, vec3(luma(col)) * vec3(1.0, 0.94, 0.88), 0.35 * drag_amount);
		col *= 1.0 - vig * drag_amount * (0.30 + 0.20 * pulse);
	}
	// Tin light overload: white burn-out.
	col = mix(col, vec3(1.0, 0.98, 0.94), clamp(stun_white, 0.0, 1.0));
	COLOR = vec4(col, 1.0);
}
