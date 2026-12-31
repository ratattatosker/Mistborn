shader_type spatial;

// Pass 20 — Noche de bruma: one approximate volumetric pass (Compatibility-safe).
//
// Why this and not stacked transparent planes: planes read as grey cards, cost
// overdraw per layer and cut through walls. One full-screen pass that marches
// the view ray through an animated 3D noise volume (8 steps, exponential
// spacing, dithered) gives real depth, wisps that pass by the camera and
// integrate with geometry through the depth buffer. Lamp halos are in-scattering
// from the lamp map read inside the march, so light and mist interact.
// Beyond the march range the mist is treated as homogeneous (analytic).
// Drawn first among transparents (render_priority -100): Sight threads, Tin
// silhouettes and listening echoes are drawn after it and stay visible.

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, blend_premul_alpha;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler3D noise3d : filter_linear, repeat_enable;

uniform float density = 0.07;           // base extinction per metre (≈30 m visibility)
uniform float density_scale = 1.0;      // Tin: 1 / 0.28 / 0.07
uniform float noise_scale = 0.07;
uniform float wisp_contrast = 1.35;
// Director 2026-12-22, "sea of mist": full density in the streets, thinning out above
// sea_level so the roofs stand clear like islands and the keep shows from afar.
uniform float height_floor = 0.012;     // what is left high up, as a share of the base
uniform float height_falloff = 4.5;
uniform float sea_level = 7.0;
uniform float march_range = 42.0;
uniform int steps = 8;
uniform vec3 wind = vec3(0.9, 0.0, 0.35);
uniform float world_time = 0.0;         // world clock: Focus/wheel slow the mist
uniform vec4 mist_color : source_color = vec4(0.36, 0.375, 0.40, 1.0);  // canon: white-grey, not coloured
uniform float mist_brightness = 0.62;
// The moon lights the top of the sea: white seen from the roofs, dim down in the streets.
uniform float sea_light = 2.4;
global uniform vec3 paint_sun_dir;      // towards the moon
global uniform vec3 paint_lamp;         // light of the street lamps
global uniform vec3 paint_wave;         // lamps lit so far: xz centre, radius
global uniform vec3 paint_room_from;    // the room the camera is in (empty out of doors)
global uniform vec3 paint_room_to;
global uniform sampler2D lamp_map : filter_linear, repeat_disable;
uniform vec4 moon_color : source_color = vec4(0.62, 0.70, 0.88, 1.0);
uniform float lamp_glow = 0.26;
// Frame: the corners darken with the mist, so no other pass has to do it.
uniform float vignette = 0.28;
uniform vec3 swirl_center = vec3(0.0);
uniform float swirl_strength = 0.0;     // 0..1 while burning metals
uniform float swirl_radius = 6.0;
uniform vec4 push_wave = vec4(0.0);     // xyz origin, w seconds since the push
// The way you have just come through it: points of your path (w: how open the gap still is, 0 closed).
uniform vec4 path[8];
uniform bool path_open = false;
uniform float glare = 0.0;              // Tin flare looking at a lamp
// Bible S-CAM-05: mist density is limited right at the camera, so a wisp or the
// camera sitting inside a dense patch never fills the screen (no white/black frames).
// Zero density up to near_clear_distance, full density near_fade_length later.
uniform float near_clear_distance = 0.6;
uniform float near_fade_length = 12.0;  // figures near the player stay readable
// Director 2026-12-16: full-strength per-pixel jitter reads as a screen-door grid (no TAA here).
// 0 = no jitter (no visible banding in the city at 8 steps), 1 = the old grid.
uniform float jitter_strength : hint_range(0.0, 1.0) = 0.0;

float interleaved_gradient_noise(vec2 p) {
	return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

float scene_distance(vec2 uv, mat4 inv_proj, out vec3 view_dir) {
	float raw = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv * 2.0 - 1.0, raw * 2.0 - 1.0);
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, raw);
#endif
	vec4 v = inv_proj * vec4(ndc, 1.0);
	vec3 vp = v.xyz / v.w;
	view_dir = normalize(vp);
	return length(vp);
}

// Share of the base density at height y, and its integral from 0 to y (for long rays).
float height_share(float y) {
	return mix(height_floor, 1.0, exp(-max(y - sea_level, 0.0) / height_falloff));
}

float height_integral(float y) {
	float over = max(y - sea_level, 0.0);
	return height_floor * y + (1.0 - height_floor) * (min(y, sea_level) + height_falloff * (1.0 - exp(-over / height_falloff)));
}

// Returns (density, wisp value 0..1).
vec2 mist_density(vec3 p) {
	// Allomantic swirl: the mist curls around a burning Allomancer.
	vec3 d = p - swirl_center;
	float r2 = dot(d.xz, d.xz);
	float s = swirl_strength * exp(-r2 / (swirl_radius * swirl_radius));
	float ang = s * (2.2 + 0.8 * sin(world_time * 0.7));
	float ca = cos(ang);
	float sa = sin(ang);
	vec3 q = vec3(swirl_center.x + d.x * ca - d.z * sa, p.y + s * 1.5, swirl_center.z + d.x * sa + d.z * ca);
	// One fetch per step: the fractal noise already has three octaves; a cheap
	// analytic shear (not a second texture fetch) bends the wisps with height.
	vec3 uvw = q * noise_scale - wind * world_time * 0.018;
	uvw.xz += vec2(sin(q.y * 0.11 + world_time * 0.05), cos(q.y * 0.09 - world_time * 0.04)) * 0.35;
	float n = texture(noise3d, uvw).r;
	float wisps = clamp((n - 0.36) * wisp_contrast * 2.4, 0.0, 1.8);
	float h = height_share(p.y);
	float dens = density * h * (0.22 + wisps);
	// Steel/Iron push: a ring of thinner mist expanding from the push.
	if (push_wave.w > 0.0 && push_wave.w < 1.4) {
		float rr = length(p - push_wave.xyz);
		float front = push_wave.w * 14.0;
		// (rr - front) squared by hand: pow() of a negative base is undefined in GLSL and
		// gave NaN inside the wave, drawn as a black disc after every push (2026-12-17).
		float dr = rr - front;
		dens *= 1.0 - 0.7 * exp(-dr * dr / 6.0) * (1.0 - push_wave.w / 1.4);
	}
	return vec2(dens * density_scale, clamp(n, 0.0, 1.0));
}

// How much of the mist on this ray your body has cleared, 0..1: worked out from how near the ray passes
// to your path, because eight steps would miss a gap this narrow. Taller than wide, like you.
float cleared(vec3 cam, vec3 ray, float seen) {
	const vec3 TALL = vec3(1.0, 0.55, 1.0);
	vec3 r = ray * TALL;
	float rr = dot(r, r);
	float gap = 0.0;
	for (int i = 0; i < 7; i++) {
		float open = min(path[i].w, path[i + 1].w);
		if (open <= 0.0) {
			continue;
		}
		vec3 a = (path[i].xyz - cam) * TALL;
		vec3 b = (path[i + 1].xyz - path[i].xyz) * TALL;
		float bb = max(dot(b, b), 0.001);
		float rb = dot(r, b);
		float along = clamp((rb * dot(a, r) - rr * dot(a, b)) / max(rr * bb - rb * rb, 0.001), 0.0, 1.0);
		vec3 near = a + b * along;
		float t = max(dot(near, r) / rr, 0.0);
		float off = length(near - r * t);
		float wide = mix(2.1, 1.0, open);  // it spreads as it closes
		gap = max(gap, open * (1.0 - smoothstep(wide * 0.35, wide, off)) * step(t, seen + 1.0) * smoothstep(1.0, 4.0, t));
	}
	return gap;
}

vec3 in_scatter(vec3 p, vec3 ray, float wisp) {
	// Moonlit from above: the mist is brighter higher up, darker in the streets;
	// thick wisps catch more light, so they read as volumes, not as a flat veil.
	vec3 light = color_in(mist_color.rgb) * mist_brightness * mix(0.6, sea_light, smoothstep(1.0, 16.0, p.y)) * mix(0.6, 1.4, wisp);
	// Every lamp warms the mist around it: one read of the lamp map (see city_painted).
	vec4 lamp = textureLod(lamp_map, (p.xz - vec2(-358.0, -98.0)) / 1704.0 + 0.5, 0.0);
	float dy = lamp.a * 64.0 - p.y;
	lamp.r *= 1.0 - smoothstep(paint_wave.z - 14.0, paint_wave.z, distance(p.xz, paint_wave.xy));
	// Whitened: the mist stays mist, not orange smoke.
	light += mix(vec3(dot(paint_lamp, vec3(0.333))), paint_lamp, 0.45) * lamp.r * exp(-dy * dy * 0.02) * lamp_glow * mix(0.6, 1.4, wisp);
	return light;
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.0, 1.0);
}

void fragment() {
	vec2 corner = (SCREEN_UV - 0.5) * vec2(1.25, 1.0);
	float frame = 1.0 - vignette * smoothstep(0.3, 0.85, length(corner));
	ALBEDO = vec3(0.0);
	ALPHA = 1.0 - frame;
	if (density_scale > 0.0) {
		vec3 view_dir;
		float scene_d = scene_distance(SCREEN_UV, INV_PROJECTION_MATRIX, view_dir);
		vec3 cam = INV_VIEW_MATRIX[3].xyz;
		vec3 ray = normalize((INV_VIEW_MATRIX * vec4(view_dir, 0.0)).xyz);
		float march_end = min(scene_d, march_range);
		float jitter = 0.5 + (interleaved_gradient_noise(FRAGCOORD.xy) - 0.5) * jitter_strength;
		float T = 1.0;
		vec3 acc = vec3(0.0);
		// Under a roof the mist begins where the ray leaves the room: through doors and windows.
		float inside = 0.0;
		if (paint_room_to.x > paint_room_from.x) {
			vec3 slope = mix(vec3(-1.0), vec3(1.0), step(vec3(0.0), ray)) * max(abs(ray), vec3(0.0001));
			vec3 leave = (mix(paint_room_from, paint_room_to, step(vec3(0.0), ray)) - cam) / slope;
			inside = clamp(min(leave.x, min(leave.y, leave.z)), 0.0, march_end);
		}
		float prev_t = inside;
		// Adaptive step count: a wall 6 m away does not need the full march.
		int n_steps = clamp(int(ceil(float(steps) * clamp((march_end - inside) / march_range, 0.4, 1.0))), 2, steps);
		for (int i = 0; i < 16; i++) {
			if (i >= n_steps) {
				break;
			}
			float f = (float(i) + jitter) / float(n_steps);
			float t = inside + (march_end - inside) * f * f;  // denser samples near the camera: wisps pass by
			float dt = max(t - prev_t, 0.0);
			prev_t = t;
			vec3 p = cam + ray * t;
			vec2 dw = mist_density(p);
			dw.x *= smoothstep(near_clear_distance, near_clear_distance + max(near_fade_length, 0.01), t);
			float a = 1.0 - exp(-dw.x * dt);
			acc += T * a * in_scatter(p, ray, dw.y);
			T *= 1.0 - a;
			if (T < 0.03) {
				break;  // opaque already: the rest of the march adds nothing visible
			}
		}
		// Close the march to its end, then the homogeneous far mist.
		float tail = march_end - prev_t;
		if (tail > 0.0) {
			vec3 p = cam + ray * march_end;
			vec2 dw = mist_density(p);
			float a = 1.0 - exp(-dw.x * tail);
			acc += T * a * in_scatter(p, ray, dw.y);
			T *= 1.0 - a;
		}
		if (scene_d > march_range) {
			float far_len = min(scene_d, 700.0) - march_range;  // capped: the night sky shows above the sea
			float y0 = cam.y + ray.y * march_range;
			float y1 = y0 + ray.y * far_len;
			float h = abs(y1 - y0) > 0.5 ? (height_integral(y1) - height_integral(y0)) / (y1 - y0) : height_share(y0);
			float a = 1.0 - exp(-density * density_scale * h * 0.75 * far_len);
			acc += T * a * color_in(mist_color.rgb) * mist_brightness * mix(0.9, sea_light, smoothstep(1.0, 20.0, max(y0, y1)));
			T *= 1.0 - a;
		}
		if (path_open) {
			float gap = 0.75 * cleared(cam, ray, scene_d);
			acc *= 1.0 - gap;
			T = 1.0 - (1.0 - T) * (1.0 - gap);
		}
		// The moon glows through the mist (forward scattering).
		float md = max(dot(ray, paint_sun_dir), 0.0);
		float moon = pow(md, 1500.0) * 2.2 + pow(md, 18.0) * 0.14;
		acc += (1.0 - T) * color_in(moon_color.rgb) * moon;
		acc += glare * vec3(1.0, 0.95, 0.85) * 0.9;
		float cover = clamp(1.0 - T + glare * 0.6, 0.0, 1.0);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		acc = color_out(acc / max(cover, 0.001)) * cover;  // premultiplied, so convert what it covers
#endif
		ALBEDO = acc * frame;
		ALPHA = 1.0 - (1.0 - cover) * frame;
	}
}
