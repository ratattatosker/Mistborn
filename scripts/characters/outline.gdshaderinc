// The black line around people: their own body, a little larger and seen from inside. Heavier than the
// line of the houses, so that they come forward (director 2026-12-31).
render_mode unshaded, cull_front, shadows_disabled;

uniform float width = 0.014;  // m, from close; it widens with distance so as not to vanish

#ifdef CROWD
#include "res://scripts/characters/crowd_steps.gdshaderinc"
#endif

void vertex() {
#ifdef CROWD
	take_step(VERTEX, NORMAL, BONE_INDICES, BONE_WEIGHTS);
#endif
	float away = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	VERTEX += normalize(NORMAL) * width * (0.8 + min(away, 45.0) * 0.17);
}

void fragment() {
	ALBEDO = vec3(0.004, 0.004, 0.007);
}
