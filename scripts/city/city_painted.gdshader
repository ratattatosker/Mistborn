shader_type spatial;

// Pass 18 — the one material of the city (Compatibility-friendly).
//
//  * Colour comes from the vertex colour (sRGB). Alpha is the surface kind:
//      1.0 paint · 0.66 usable metal · 0.33 warm glow (windows, lanterns).
//  * "Brush" variation: two world-space noise lookups (triplanar on walls, planar
//    on floors) modulate the colour, so flat walls read as painted, not as boxes.
//  * Light is painted in two soft bands with a wrapped terminator; shadows are
//    cooled by the blue sky fill light. Usable metal gets a cold rim + highlight
//    so it is recognisable WITHOUT Allomantic Sight.

uniform sampler2D brush_noise : filter_linear_mipmap, repeat_enable;
uniform float brush_scale = 0.11;
uniform float brush_strength = 0.30;
uniform float glow_energy = 2.6;
uniform vec4 metal_glint : source_color = vec4(0.55, 0.72, 1.0, 1.0);
uniform float metal_glint_strength = 0.55;
uniform float band_softness : hint_range(0.01, 0.5) = 0.16;
uniform float wrap_amount : hint_range(0.0, 1.0) = 0.35;
// Director 2026-12-16 (Arcane): painted weathering. Large warm/cool colour patches,
// soot streaks running down the walls and a darker, cooler base where the ash settles.
uniform vec3 patch_warm : source_color = vec3(1.08, 0.96, 0.84);
uniform vec3 patch_cool : source_color = vec3(0.86, 0.96, 1.08);
uniform float patch_strength = 0.8;
uniform float streak_strength = 0.35;
uniform float base_grime = 0.35;

varying vec3 world_pos;
varying vec3 world_nrm;

vec3 to_linear(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float kind = COLOR.a;
	bool is_glow = kind < 0.5;
	bool is_metal = kind >= 0.5 && kind < 0.85;

	vec3 an = abs(world_nrm);
	vec2 uv_floor = world_pos.xz * brush_scale * 2.6;
	vec2 uv_wall = (an.x > an.z ? world_pos.zy : world_pos.xy) * brush_scale;
	float up_w = smoothstep(0.55, 0.8, an.y);
	vec2 uv = mix(uv_wall, uv_floor, up_w);
	float n1 = texture(brush_noise, uv).r;
	// Stretched second lookup: long horizontal strokes on walls.
	float n2 = texture(brush_noise, uv * vec2(0.35, 2.6) + vec2(0.37, 0.11)).r;
	float stroke = (n1 * 0.65 + n2 * 0.35) - 0.5;

	vec3 base = to_linear(COLOR.rgb);
	base *= 1.0 + stroke * brush_strength * mix(1.0, 0.32, up_w);
	if (kind > 0.85) {
		// Colour patches, a few metres across.
		float pn = texture(brush_noise, world_pos.xz * 0.012 + world_pos.y * 0.004).r;
		base *= mix(vec3(1.0), mix(patch_cool, patch_warm, smoothstep(0.3, 0.7, pn)), patch_strength);
		// Soot streaks: noise stretched along the vertical on walls.
		float sk = texture(brush_noise, vec2((an.x > an.z ? world_pos.z : world_pos.x) * 0.9, world_pos.y * 0.035)).r;
		float streak = smoothstep(0.55, 0.85, sk) * (1.0 - up_w);
		base *= 1.0 - streak * streak_strength;
		// Ash at the foot of the walls.
		float foot = (1.0 - smoothstep(0.0, 2.2, world_pos.y)) * (1.0 - up_w);
		base = mix(base, base * vec3(0.62, 0.66, 0.74), foot * base_grime * 2.0);
	}


	ALBEDO = base;
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
	SPECULAR = 0.25;

	if (is_metal) {
		ALBEDO = base * 1.25 + vec3(0.02, 0.025, 0.035);
		ROUGHNESS = 0.38;
		METALLIC = 0.2;
		float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		EMISSION = to_linear(metal_glint.rgb) * fres * metal_glint_strength;
	}
	if (is_glow) {
		ALBEDO = base * 0.3;
		EMISSION = base * glow_energy * (0.85 + n1 * 0.3);
	}
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float wrapped = (ndl + wrap_amount) / (1.0 + wrap_amount);
	// Two painted tones: shadow side, half-tone and lit side.
	float band = smoothstep(0.0, band_softness, wrapped) * 0.55
		+ smoothstep(0.42, 0.42 + band_softness, wrapped) * 0.45;
	DIFFUSE_LIGHT += band * ATTENUATION * LIGHT_COLOR / PI;
	if (ROUGHNESS < 0.5) {
		vec3 h = normalize(LIGHT + VIEW);
		float spec = pow(clamp(dot(NORMAL, h), 0.0, 1.0), 48.0);
		SPECULAR_LIGHT += smoothstep(0.3, 0.6, spec) * ATTENUATION * LIGHT_COLOR * 0.6;
	}
}
