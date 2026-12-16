shader_type canvas_item;

// Director 2026-12-16: painted look in the spirit of Arcane, step 3 of 3. Step 1 paints the
// solid scene (painterly_paint.gdshader), step 2 draws the ink (ink_outline.gdshader). This
// pass sits on a CanvasLayer under the HUD, over the finished 3D image (mist included):
//   colour script (cool teal/violet shadows, warm lights, more saturation, night contrast),
//   canvas grain in broad diagonal strokes, and a frame grade (cool top, warm horizon, vignette).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 shadow_tint : source_color = vec3(0.22, 0.42, 0.48);
uniform vec3 shadow_tint_b : source_color = vec3(0.46, 0.24, 0.50);
uniform vec3 light_tint : source_color = vec3(1.0, 0.62, 0.44);
uniform float tint_amount = 0.45;
uniform float saturation = 1.4;
uniform float contrast = 1.22;
uniform float shadow_crush = 0.04;
uniform float grain_amount = 0.045;
uniform vec3 top_tint : source_color = vec3(0.78, 0.86, 1.0);
uniform vec3 low_tint : source_color = vec3(1.08, 0.96, 0.9);
uniform float vignette = 0.35;

float luma(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 sp = FRAGCOORD.xy;
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	// Colour script.
	float y0 = luma(col);
	float patch = vnoise(sp * 0.006 + 3.1);
	vec3 shade = mix(shadow_tint, shadow_tint_b, patch);
	vec3 tint = mix(shade, light_tint, smoothstep(0.08, 0.55, y0));
	// Hue shift that keeps the brightness: toning, not darkening.
	vec3 toned = tint / max(luma(tint), 0.05) * y0;
	col = mix(col, toned, tint_amount);
	float y1 = luma(col);
	col = mix(vec3(y1), col, saturation);
	// Contrast around a night mid-grey (0.22), not 0.5: most of a night frame sits below 0.5.
	col = (col - 0.22) * contrast + 0.22;
	// Chiaroscuro: deeper darks (Arcane keeps big dark shapes behind its lights).
	col = max(col - shadow_crush, vec3(0.0)) / (1.0 - shadow_crush);
	// Canvas: round paint dabs at two sizes, no direction (directional streaks read as rain),
	// and a slight warm/cool jitter between dabs (paint is never one flat colour).
	float stroke = vnoise(sp * 0.06) * 0.6 + vnoise(sp * 0.22 + 7.7) * 0.4;
	col *= 1.0 + (stroke - 0.5) * grain_amount * 2.0;
	col.r *= 1.0 + (stroke - 0.5) * 0.04;
	col.b *= 1.0 - (stroke - 0.5) * 0.04;
	// Frame grade: cool and darker towards the top, warm near the horizon, soft vignette.
	col *= mix(top_tint, low_tint, smoothstep(0.0, 0.75, SCREEN_UV.y));
	vec2 vd = (SCREEN_UV - 0.5) * vec2(1.3, 1.0);
	col *= 1.0 - vignette * smoothstep(0.35, 0.95, length(vd));
	COLOR = vec4(max(col, vec3(0.0)), 1.0);
}
