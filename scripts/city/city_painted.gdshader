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
// Director 2026-12-16 (architecture): painted masonry. Stone courses on every wall,
// patches of fallen render that show brick, and tile courses on sloped roofs. Faded
// out with distance so the joints never shimmer.
uniform float masonry_strength = 0.7;
uniform vec3 brick_color : source_color = vec3(0.55, 0.27, 0.19);
uniform float brick_patch = 0.7;
uniform float tile_strength = 0.5;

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

		float dist = length(VERTEX);
		float near = 1.0 - smoothstep(14.0, 38.0, dist);
		float wall_w = 1.0 - up_w;
		if (near > 0.0 && wall_w > 0.0) {
			vec2 wp = vec2(an.x > an.z ? world_pos.z : world_pos.x, world_pos.y);
			// Render patches: where the plaster has fallen, brick shows through.
			float rn = texture(brush_noise, wp * 0.09 + vec2(3.1, 0.7)).r;
			float bare = smoothstep(brick_patch, brick_patch + 0.04, rn);
			float rim = smoothstep(brick_patch - 0.05, brick_patch, rn) - bare;
			// Joints: big stone courses on the render, small bricks in the patches.
			vec2 cell = mix(vec2(1.1, 0.55), vec2(0.30, 0.12), bare);
			vec2 g = wp / cell;
			g.x += 0.5 * mod(floor(g.y), 2.0);
			vec2 f = abs(fract(g) - 0.5);
			vec2 fw = fwidth(g) * 1.2 + vec2(0.05, 0.1) * mix(1.0, 1.8, bare);
			float joint = max(smoothstep(0.5 - fw.x, 0.5, f.x), smoothstep(0.5 - fw.y, 0.5, f.y));
			// Each block or brick a slightly different tone.
			float id = fract(sin(dot(floor(g), vec2(12.9898, 78.233))) * 43758.5453);
			vec3 stone = base * (0.93 + id * 0.14);
			float lb = dot(base, vec3(0.299, 0.587, 0.114));
			vec3 brick = brick_color / dot(brick_color, vec3(0.299, 0.587, 0.114)) * lb * (0.9 + id * 0.3);
			vec3 wallc = mix(stone, mix(stone, brick, 0.55), bare);
			wallc *= 1.0 - joint * masonry_strength * mix(0.6, 1.0, bare);
			wallc *= 1.0 + rim * 0.25;  // the broken plaster edge catches the light
			base = mix(base, wallc, near * wall_w);
		}
		// Tile courses on sloped roofs (flat decks and streets stay plain).
		float slope = smoothstep(0.6, 0.7, an.y) * (1.0 - smoothstep(0.93, 0.97, an.y));
		if (near > 0.0 && slope > 0.0) {
			float ty = world_pos.y / 0.16;
			float tx = (an.x > an.z ? world_pos.z : world_pos.x) / 0.28 + 0.5 * mod(floor(ty), 2.0);
			float row = smoothstep(0.75, 1.0, fract(ty));
			float tid = fract(sin(floor(tx) * 17.1 + floor(ty) * 3.7) * 43758.5453);
			base *= (1.0 - row * tile_strength * near * slope) * mix(1.0, 0.88 + tid * 0.24, near * slope);
		}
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
