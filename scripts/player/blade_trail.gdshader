shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://scripts/characters/people_light.gdshaderinc"

// Where a dagger has just passed: one stroke of white with its line of ink, that thins and breaks into
// bristles as it dries (director 2026-12-31).
// UV: x = how long ago (0 now, 1 gone), y = from the hand (0) to a little beyond the point (1).
// COLOR.a = how fast it went.
uniform sampler2D bristles : filter_linear_mipmap, repeat_enable;

const float POINT = 0.84;  // where the point is, in UV.y (glass_daggers.gd: BEYOND)

void fragment() {
	float hair = clamp((texture(bristles, vec2(UV.x * 0.5, UV.y * 1.2)).r - 0.80) * 5.0, 0.0, 1.0);
	float old = UV.x;
	float half_width = mix(0.21, 0.015, pow(old, 0.8)) * smoothstep(0.0, 0.35, COLOR.a);
	float middle = POINT - half_width * 0.75;
	float far = abs(UV.y - middle) - half_width + (hair - 0.5) * 0.05 * (0.4 + old);
	float px = fwidth(far) + 0.004;
	float body = 1.0 - smoothstep(-px, px, far);
	float ink = 1.0 - smoothstep(-px, px, far - mix(0.055, 0.02, old));
	// It breaks from its oldest part on.
	float whole = smoothstep(old * 1.5 - 0.75, old * 1.5 - 0.45, hair);
	vec3 street = paint_sky * 0.9 + paint_sun * 0.3;
	ALBEDO = color_out(mix(vec3(0.004), vec3(0.62) + street * 0.5, body * (0.75 + 0.25 * hair)));
	ALPHA = ink * whole * smoothstep(0.0, 0.25, COLOR.a);
}
