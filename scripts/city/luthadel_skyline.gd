class_name LuthadelSkyline
extends MeshInstance3D

## Kredik Shaw, "the hill of a thousand spires", seen from the whole city: a compass and a
## promise. One mesh and one draw call, no collision. It is painted after the mist, so it
## stands above the sea of mist like a black cut-out whose foot sinks into it.

const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")
const SHADER_CODE := """
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"
global uniform vec3 paint_sun_dir;
global uniform vec3 paint_sun;
global uniform vec3 paint_sky;
global uniform float paint_mist;
global uniform float paint_sunline;
global uniform vec3 paint_wave;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform vec3 window_color : source_color = vec3(1.0, 0.62, 0.30);
varying vec3 at;
varying float facing;
varying float veil;
// Mist crossed from the ground up to height y (same sea as mist_volume.gdshader).
float column(float y) {
	return 0.012 * y + 0.988 * (min(y, 7.0) + 4.5 * (1.0 - exp(-max(y - 7.0, 0.0) / 4.5)));
}
void vertex() {
	at = VERTEX;
	facing = dot(NORMAL, paint_sun_dir);
	vec3 far = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	float climb = max(abs(far.y - eye.y), 1.0);
	veil = exp(-max(paint_mist * abs(column(far.y) - column(eye.y)) / climb * distance(far, eye) - 1.0, 0.0));
}
void fragment() {
	float tone = texture(brush, vec2(at.x + at.z, at.y) * 0.004).r - 0.5;
	vec3 col = paint_sky * 0.10 + paint_sun * smoothstep(0.1, 0.35, facing + tone * 0.6) * smoothstep(-4.0, 4.0, at.y - paint_sunline + tone * 20.0) * 0.07;
	vec2 cell = floor(vec2(at.x + at.z, at.y) / vec2(3.0, 5.0));
	float lit = step(0.986, fract(sin(dot(cell, vec2(41.3, 289.1))) * 43758.5453)) * (1.0 - smoothstep(60.0, 190.0, at.y)) * step(580.0, paint_wave.z);
	ALBEDO = color_out(col + color_in(window_color) * lit);
	ALPHA = 0.97 * smoothstep(8.0, 100.0, at.y) * veil;
}
"""

@export var center: Vector3 = Vector3(0.0, 0.0, -1150.0)
@export var spire_count: int = 90
@export var skyline_seed: int = 1177

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = skyline_seed
	var b := BUILDER.new()
	# The hill and the palace: stepped blocks, narrower as they rise.
	for step: Vector3 in [Vector3(430.0, 36.0, 190.0), Vector3(270.0, 72.0, 130.0), Vector3(120.0, 125.0, 80.0), Vector3(58.0, 180.0, 46.0)]:
		b.box(Vector3(0.0, step.y * 0.5, 0.0), step, Color.BLACK)
	for i in range(spire_count):
		var x := rng.randf_range(-215.0, 215.0)
		var core := pow(clampf(1.0 - absf(x) / 225.0, 0.0, 1.0), 1.5)
		var base := Vector3(x, 12.0, rng.randf_range(-80.0, 80.0) * (0.4 + core * 0.6))
		var height := lerpf(55.0, 300.0, core) * rng.randf_range(0.45, 1.0)
		var radius := rng.randf_range(3.0, 7.5) * lerpf(0.7, 1.25, core)
		b.cylinder(base, radius, radius * 0.72, height * 0.7, 6, Color.BLACK, 1.0, false)
		b.cylinder(base + Vector3.UP * height * 0.7, radius * 0.95, 0.05, height * 0.3, 6, Color.BLACK, 1.0, false)
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = SHADER_CODE
	material.shader = shader
	material.render_priority = -90
	material.set_shader_parameter("brush", BUILDER.BRUSH)
	mesh = b.commit(material)
	position = center
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
