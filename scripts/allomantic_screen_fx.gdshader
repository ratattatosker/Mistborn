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
	COLOR = vec4(col, 1.0);
}
