shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "map_paper.gdshaderinc"

// Every piece of metal in the city, alight while Steel or Iron burn. CUSTOM: how wide, how bright.

uniform float relief = 0.0;  // 1 = the small map: only its green channel is metal (minimap.gdshader)
uniform float glow = 1.0;
uniform float reach = 62.0;  // on the small map: how far you can take hold of ordinary metal
varying float k;

void vertex() {
	vec3 foot = MODEL_MATRIX[3].xyz;
	vec3 c = relief > 0.5 ? foot : lift(foot);
	float far = distance(c, INV_VIEW_MATRIX[3].xyz);
	float wide = relief > 0.5 ? INSTANCE_CUSTOM.x * px * 1.9 : INSTANCE_CUSTOM.x * (0.55 + far * 0.0052);
	k = INSTANCE_CUSTOM.y * glow * (relief > 0.5 ? 1.0 : (0.16 + 0.84 * exp(-max(far - 200.0, 0.0) / 360.0)) * steel_at(foot.xz));
	VERTEX = (VIEW_MATRIX * vec4(c, 1.0)).xyz + vec3(VERTEX.xy * wide, 0.0);
	if (relief > 0.5) {
		k *= mix(0.07, 1.0, smoothstep(reach, reach * 0.8, distance(foot, you) / INSTANCE_CUSTOM.z));
	}
}

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float g = exp(-r * r * 9.0) * 0.55 + exp(-r * r * 90.0) * 1.2;
	ALBEDO = mix(vec3(0.36, 0.74, 1.0), vec3(0.0, 0.8, 0.0), relief) * g * k * smoothstep(1.0, 0.7, r);
}
