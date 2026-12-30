shader_type spatial;
// A person drawn over ink_paper.gdshader: one dark, the light cut out of it with a knife, and his red cloth in
// red. With `chalk` it is only a trembling line of light around a body that is about to fall.
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

uniform sampler2D paint : source_color, filter_linear_mipmap, hint_default_white;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform float red = 0.0;
uniform float chalk = 0.0;
uniform vec3 dark = vec3(0.007, 0.009, 0.022);
uniform vec3 pale = vec3(0.72, 0.78, 0.86);
uniform vec3 blood = vec3(0.50, 0.014, 0.008);
uniform float rim = 1.0;  // how much of the edge is light: a dark body over a dark ground

void vertex() {
	// A finger closer to the eye than the painted body, whose loose cloth moves.
	vec3 seen = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(seen * (1.0 - 0.035 / max(length(seen), 0.5)), 1.0);
}

void fragment() {
	float grain = texture(brush, UV * 5.0).r - 0.5;
	float facing = dot(normalize(NORMAL), normalize(VIEW));
	if (chalk > 0.0) {
		float line = smoothstep(0.30, 0.12, facing + grain * 0.5);
		ALBEDO = color_out(vec3(0.80, 0.78, 0.70));
		ALPHA = line * chalk * (0.55 + grain);
	} else {
		vec3 worn = texture(paint, UV).rgb;
		float light = smoothstep(0.03, -0.03, 0.60 + grain * 0.34 - dot(normalize(NORMAL), normalize(vec3(-0.50, 0.72, 0.42))));
		light = max(light, rim * smoothstep(0.02, -0.02, facing - 0.26 + grain * 0.22));
		float cloth = red * smoothstep(0.015, 0.05, worn.r - 1.9 * max(worn.g, worn.b)) * step(-0.18, grain);
		ALBEDO = color_out(mix(mix(dark, blood, cloth), pale, light * (1.0 - 0.75 * cloth)));
		ALPHA = 1.0;
	}
}
