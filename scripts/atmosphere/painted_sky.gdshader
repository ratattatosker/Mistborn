shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// Painted sky (director 2026-12-22): slow brush-stroke clouds over a two-colour gradient.
// One quad at the far plane, so it is only shaded where no building covers it, and Godot
// keeps no sky cubemap. Night is closed; burning Tin opens the clouds and shows the stars.

global uniform vec3 paint_sun_dir;
global uniform vec3 paint_sun;
uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;  // R mass · G lit rim
uniform vec3 top : source_color = vec3(0.020, 0.026, 0.045);
uniform vec3 low : source_color = vec3(0.20, 0.225, 0.27);
uniform vec3 cloud_dark : source_color = vec3(0.04, 0.05, 0.075);
uniform vec3 cloud_lit : source_color = vec3(0.20, 0.225, 0.28);
uniform float sun_glow = 0.5;
uniform float spread = 1.0;  // how much of the sky lights its clouds: all of it, or only near the sun
uniform float cover = 0.0;   // thicker clouds: the ash of dusk
uniform float disc = 0.0;    // the red sun of dusk
uniform float stars = 0.0;   // 0 closed night .. 1 Tin

varying vec3 ray;

void vertex() {
	// A hair before the far plane: Godot repaints exactly-far pixels when fog is on (dusk).
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	POSITION = vec4(VERTEX.xy, -0.999998, 1.0);  // OpenGL clip space ends at -1
#else
	POSITION = vec4(VERTEX.xy, 0.000001, 1.0);
#endif
	ray = (INV_VIEW_MATRIX * vec4(VERTEX.x / PROJECTION_MATRIX[0][0], VERTEX.y / PROJECTION_MATRIX[1][1], -1.0, 0.0)).xyz;
}

void fragment() {
	vec3 dir = normalize(ray);
	float h = clamp(dir.y, 0.0, 1.0);
	vec2 cp = dir.xz / (h + 0.25) * 0.17;
	vec2 a = texture(clouds, cp + vec2(0.0012, 0.0004) * TIME).rg;
	vec2 b = texture(clouds, cp * 2.3 + vec2(0.0006, -0.0017) * TIME).rg;
	float mass = smoothstep(0.34 - cover, 0.68 - cover, a.r * 0.7 + b.r * 0.3) * mix(1.0, 0.45, stars);
	vec3 zenith = color_in(top);
	vec3 sky = mix(color_in(low), zenith, sqrt(h));
	float sun = max(dot(dir, paint_sun_dir), 0.0);
	float near_sun = mix(sun * sun * sun, 1.0, spread);
	sky = mix(zenith, sky, mix(0.35, 1.0, near_sun));
	// Few edges catch the light of a low sun: black clouds with burning rims.
	float rim = pow(clamp(a.g * 0.7 + b.g * 0.5, 0.0, 1.0), mix(3.2, 1.0, spread));
	vec3 cloud = mix(color_in(cloud_dark), color_in(cloud_lit), rim * near_sun);
	cloud = mix(cloud, sky, exp(-h * 7.0) * 0.8);
	vec3 glow = paint_sun * (pow(sun, 7.0) * 0.35 + pow(sun, 90.0)) * sun_glow;
	if (stars > 0.0) {
		vec2 sp = dir.xz / (h + 0.6) * 34.0;
		vec2 id = floor(sp);
		float r = fract(sin(dot(id, vec2(12.9898, 78.233))) * 43758.5453);
		float d = length(fract(sp) - 0.5 - (vec2(r, fract(r * 57.0)) - 0.5) * 0.7);
		float size = 0.035 + 0.06 * fract(r * 91.0);
		float star = smoothstep(size, 0.0, d) * step(0.45, fract(r * 13.7));
		sky += vec3(0.85, 0.92, 1.0) * star * stars * (0.7 + 0.3 * sin(TIME * (1.0 + r * 3.0) + r * 40.0));
	}
	vec3 color = mix(sky, cloud, mass) + glow * (0.4 + mass * a.g * 1.6);
	if (disc > 0.0) {
		// A flat red disc with a brushed edge; the thickest clouds cross in front of it.
		float away = distance(dir, paint_sun_dir) + (b.g - 0.5) * 0.012;
		float body = (1.0 - smoothstep(0.072, 0.078, away)) * disc;
		color = mix(color, vec3(1.0, 0.062, 0.014) * (0.8 + b.r * 0.6), body * (1.0 - mass * mass * 0.45));
	}
	ALBEDO = color_out(color);
}
