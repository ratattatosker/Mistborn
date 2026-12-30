shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://scripts/characters/people_light.gdshaderinc"

// Where a dagger has just passed: a dry brush of the light of the street, brightest along the point.
// UV: x = how long ago (0 now, 1 gone), y = from the hand (0) to the point (1). COLOR.a = how fast it went.
uniform sampler2D bristles : filter_linear_mipmap, repeat_enable;

void fragment() {
	float hair = clamp((texture(bristles, vec2(UV.x * 0.4, UV.y * 0.8)).r - 0.80) * 5.0, 0.0, 1.0);
	float left = 1.0 - UV.x;
	float edge = smoothstep(0.80, 0.97, UV.y + (hair - 0.5) * 0.10);
	// It dries from the hand outwards and from its oldest part on.
	float body = smoothstep(0.0, 0.35, hair * 0.5 + UV.y * 0.7 + left * 0.8 - 1.0) * (0.18 + 0.42 * UV.y);
	vec3 street = paint_sky * 1.5 + paint_sun * 0.6;
	ALBEDO = color_out(mix(street * (0.5 + 0.5 * hair), street * 1.7 + vec3(0.16), edge));
	ALPHA = max(body, edge * smoothstep(0.0, 0.45, left)) * COLOR.a;
}
