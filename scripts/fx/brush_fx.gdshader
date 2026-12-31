shader_type spatial;
render_mode unshaded, blend_premul_alpha, skip_vertex_transform, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://scripts/characters/people_light.gdshaderinc"

// Effects drawn by hand (tools/pintura/pintar.py), eight frames each, as Fortiche draws 2D
// smoke and sparks over 3D. One card per drawing, one draw call for all: the script writes a
// card once and then only hands over the clock.

uniform sampler2D sheet : filter_linear_mipmap;  // rows of 8 frames: R tone, G opacity, B heat, A line of ink round it
uniform float clock = 0.0;

varying flat vec4 tint;
varying flat vec3 around;

void vertex() {
	// As brush_fx.gd writes it: [0] axis * size, [1] born, seconds, row + 16 * pose,
	// [2] roll, height / width, backwards, [3] place. INSTANCE_CUSTOM: speed and growth.
	vec3 axis = MODEL_MATRIX[0].xyz;
	vec3 life = MODEL_MATRIX[1].xyz;
	vec3 shape = MODEL_MATRIX[2].xyz;
	float size = max(length(axis), 0.0001);
	axis /= size;
	float seconds = clock - life.x;
	float age = seconds / max(life.y, 0.001);
	float pose = floor(life.z / 16.0);
	vec3 place = MODEL_MATRIX[3].xyz + INSTANCE_CUSTOM.xyz * (1.0 - exp(-3.0 * max(seconds, 0.0))) / 3.0;
	size *= age >= 0.0 && age < 1.0 ? 1.0 + INSTANCE_CUSTOM.w * age : 0.0;

	vec3 eye = normalize(INV_VIEW_MATRIX[3].xyz - place);
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	if (pose > 1.5) {
		right = normalize(cross(axis, abs(axis.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
		up = cross(axis, right);
	} else if (pose > 0.5) {
		right = axis;
		up = normalize(cross(eye, axis) + vec3(0.0, 0.00001, 0.0));
	}
	vec2 corner = VERTEX.xy;
	if (pose < 0.5 || pose > 1.5) {
		corner = mat2(vec2(cos(shape.x), sin(shape.x)), vec2(-sin(shape.x), cos(shape.x))) * corner;
	}
	vec3 view = (VIEW_MATRIX * vec4(place + (right * corner.x + up * corner.y * shape.y) * size, 1.0)).xyz;
	// Slide it towards the eye (same place and size on screen) so the body it hits does not cut it.
	VERTEX = view * (1.0 - (pose > 1.5 ? 0.04 : 0.45) / max(length(view), 0.9));

	float frame = floor(clamp(age, 0.0, 0.999) * 8.0);
	frame = shape.z > 0.5 ? 7.0 - frame : frame;
	UV = (UV + vec2(frame, mod(life.z, 16.0))) / 8.0;
	tint = COLOR;
	around = (paint_sky + paint_ground) * 0.75 + paint_sun * 0.3 + paint_lamp * lamps_at(place).w * 0.8;
}

void fragment() {
	vec4 drawn = texture(sheet, UV);
	vec3 paint = tint.rgb * around * (0.12 + 1.25 * drawn.r);
	// The hottest part goes pale, never plain white: the colour has to say what it is.
	vec3 light = tint.rgb * (0.16 + 0.95 * drawn.r) + (vec3(0.35) + tint.rgb * 0.9) * drawn.b * drawn.b;
	float cover = drawn.g * mix(0.6, 1.0, tint.a);  // dust lets the street through
	// Black ink round every drawing, as round everything else (director 2026-12-31).
	float ink = drawn.a * (1.0 - drawn.g) * mix(0.55, 1.0, tint.a);
	ALBEDO = color_out(mix(paint, light, tint.a)) * cover;
	ALPHA = max(cover * (1.0 - 0.35 * tint.a), ink);
}
