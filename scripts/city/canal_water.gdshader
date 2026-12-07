shader_type spatial;
render_mode specular_schlick_ggx;

// Pass 18 — ash-laden canal water. Opaque (no refraction / screen reads: cheap on
// integrated GPUs). Slow ripples come from two scrolling noise lookups.

uniform sampler2D ripple_noise : filter_linear_mipmap, repeat_enable;
uniform vec4 deep_color : source_color = vec4(0.10, 0.095, 0.085, 1.0);
uniform vec4 sky_color : source_color = vec4(0.55, 0.36, 0.26, 1.0);
uniform float ripple_scale = 0.045;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * ripple_scale;
	float a = texture(ripple_noise, uv + vec2(TIME * 0.006, TIME * 0.002)).r;
	float b = texture(ripple_noise, uv * 1.7 - vec2(TIME * 0.004, -TIME * 0.007)).r;
	float ripple = a * 0.6 + b * 0.4;
	vec3 n = normalize(vec3((a - 0.5) * 0.35, 1.0, (b - 0.5) * 0.35));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = mix(deep_color.rgb, deep_color.rgb * 1.5, ripple);
	EMISSION = sky_color.rgb * fres * 0.45;
	ROUGHNESS = 0.18;
	METALLIC = 0.0;
	SPECULAR = 0.6;
}
