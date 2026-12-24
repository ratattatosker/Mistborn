shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, world_vertex_coords;
#include "map_paper.gdshaderinc"

// With Steel burning you see through the houses around you: the far edges of each one, over it.

varying vec3 at;
varying vec3 nn;
varying vec2 face;
varying vec2 half_face;

void vertex() {
	at = VERTEX;
	nn = NORMAL;
	face = UV;
	half_face = abs(UV);
	VERTEX = lift(VERTEX);
}

void fragment() {
	if ((nn.y > 0.9 && at.y < 0.8) || COLOR.a < 0.9 || half_face.x < 0.01 || drawn_at(at.xz) < 0.5) {
		discard;
	}
	vec2 e = half_face - abs(face);
	float m = (fwidth(at.x) + fwidth(at.y) + fwidth(at.z)) * 0.75;
	float w = max(0.09, 0.6 * m);
	float edge = 1.0 - smoothstep(w * 0.35, w * 1.35, min(e.x, e.y));
	float k = exp(-max(distance(at.xz, you.xz) - 60.0, 0.0) / 130.0) * smoothstep(2.0, 8.0, at.y) * steel_at(at.xz);
	ALBEDO = lin(vec3(0.12, 0.34, 0.55)) * (edge * 0.9 + 0.10) * k;
}
