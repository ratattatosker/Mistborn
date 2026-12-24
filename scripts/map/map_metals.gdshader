shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "map_paper.gdshaderinc"

// Every piece of metal in the city, alight while Steel or Iron burn. CUSTOM: how wide, how bright.

uniform float relief = 0.0;  // 1 = the small map: only its green channel is metal (minimap.gdshader)
uniform float glow = 1.0;
varying float k;

void vertex() {
	vec3 foot = MODEL_MATRIX[3].xyz;
	vec3 c = relief > 0.5 ? foot : lift(foot);
	float far = distance(c, INV_VIEW_MATRIX[3].xyz);
	float reach = relief > 0.5 ? INSTANCE_CUSTOM.x * px * 1.5 : INSTANCE_CUSTOM.x * (0.55 + far * 0.0052);
	k = INSTANCE_CUSTOM.y * glow * (relief > 0.5 ? 1.0 : (0.30 + 0.70 * exp(-max(far - 160.0, 0.0) / 330.0)) * steel_at(foot.xz));
	VERTEX = (VIEW_MATRIX * vec4(c, 1.0)).xyz + vec3(VERTEX.xy * reach, 0.0);
}

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float g = exp(-r * r * 9.0) * 0.55 + exp(-r * r * 90.0) * 1.2;
	ALBEDO = mix(vec3(0.36, 0.74, 1.0), vec3(0.0, 0.8, 0.0), relief) * g * k * smoothstep(1.0, 0.7, r);
}
