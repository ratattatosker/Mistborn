shader_type canvas_item;

// Director 2026-12-16: standing still with Tin burning is listening. The world loses
// some colour and the edges darken a little (reference: The Last of Us Part II), so the
// warm echoes behind walls read better and the player knows the mode is on.
// Drawn on a CanvasLayer below the HUD: only the 3D image is touched.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	vec2 d = (UV - 0.5) * vec2(1.6, 1.0);
	float edge = smoothstep(0.3, 0.85, length(d));
	vec3 o = mix(c, vec3(l) * vec3(0.94, 0.97, 1.04), amount * 0.5);
	o *= 1.0 - edge * amount * 0.4;
	COLOR = vec4(o, 1.0);
}
