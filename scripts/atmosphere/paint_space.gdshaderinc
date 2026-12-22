// The painted shaders light themselves in linear colour, as Forward+ does. Compatibility hands
// `source_color` over, and expects ALBEDO, in sRGB: without this the city comes out almost black.
vec3 color_in(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return pow(c, vec3(2.2));
#else
	return c;
#endif
}

vec3 color_out(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return max(1.055 * pow(max(c, vec3(0.0)), vec3(0.416667)) - 0.055, vec3(0.0));
#else
	return c;
#endif
}
