class_name LuthadelSkyline
extends Node3D

## Pass 15 — far landmarks painted as silhouettes against the ash sky.
## Kredik Shaw ("hill of a thousand spires") sits beyond the southern edge of the district
## and is visible from everywhere, so the player always has a compass. The spires use an
## unshaded silhouette shader that ignores fog and blends toward the horizon colour with
## height, like a matte painting. ~40 cones and prisms, no collision: very cheap.

const SILHOUETTE_SHADER_CODE := """
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_back;
uniform vec4 base_color : source_color = vec4(0.10, 0.06, 0.07, 1.0);
uniform vec4 haze_color : source_color = vec4(0.52, 0.28, 0.19, 1.0);
uniform float haze_amount = 0.42;
uniform float haze_height = 260.0;
uniform vec4 window_color : source_color = vec4(1.0, 0.55, 0.22, 1.0);
varying float world_y;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_y = world_pos.y;
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
void fragment() {
	float h = clamp(world_y / haze_height, 0.0, 1.0);
	vec3 col = mix(base_color.rgb, haze_color.rgb, haze_amount * (1.0 - h * 0.6));
	// Sparse lit windows: tiny warm specks low on the towers.
	vec2 cell = floor(vec2(world_pos.x + world_pos.z, world_y) / vec2(3.0, 5.0));
	float lit = step(0.985, hash(cell)) * (1.0 - smoothstep(40.0, 140.0, world_y));
	col = mix(col, window_color.rgb * 2.0, lit);
	ALBEDO = col;
}
"""

@export var center: Vector3 = Vector3(0.0, 0.0, -1150.0)
@export var spire_count: int = 34
@export var skyline_seed: int = 1177

func _ready() -> void:
	var shader := Shader.new()
	shader.code = SILHOUETTE_SHADER_CODE
	var material := ShaderMaterial.new()
	material.shader = shader
	var rng := RandomNumberGenerator.new()
	rng.seed = skyline_seed

	# Hill / base mass.
	_add_box(Vector3(0.0, 18.0, 0.0), Vector3(420.0, 36.0, 180.0), material)
	_add_box(Vector3(0.0, 48.0, 0.0), Vector3(240.0, 40.0, 120.0), material)
	# Central palace keep.
	_add_box(Vector3(0.0, 95.0, 0.0), Vector3(90.0, 80.0, 60.0), material)

	for i in range(spire_count):
		var t := float(i) / float(maxi(spire_count - 1, 1))
		var x := lerpf(-190.0, 190.0, t) + rng.randf_range(-14.0, 14.0)
		var z := rng.randf_range(-60.0, 60.0)
		var centrality := clampf(1.0 - absf(x) / 200.0, 0.0, 1.0)
		var height := lerpf(70.0, 270.0, pow(centrality, 1.4)) * rng.randf_range(0.75, 1.1)
		var radius := rng.randf_range(4.0, 9.0) * lerpf(0.8, 1.3, centrality)
		_add_spire(Vector3(x, 30.0, z), height, radius, material)

	# A few flanking towers so the silhouette isn't a single comb.
	for i in range(6):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(230.0, 330.0)
		_add_spire(Vector3(x, 0.0, rng.randf_range(-40.0, 40.0)), rng.randf_range(60.0, 120.0), rng.randf_range(5.0, 8.0), material)

func _add_spire(base: Vector3, height: float, radius: float, material: Material) -> void:
	var shaft_h := height * 0.72
	var shaft := CylinderMesh.new()
	shaft.top_radius = radius * 0.75
	shaft.bottom_radius = radius
	shaft.height = shaft_h
	shaft.radial_segments = 6
	shaft.rings = 1
	shaft.material = material
	var shaft_node := MeshInstance3D.new()
	shaft_node.mesh = shaft
	shaft_node.position = center + base + Vector3(0.0, shaft_h * 0.5, 0.0)
	shaft_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shaft_node)
	var tip_h := height - shaft_h
	var tip := CylinderMesh.new()
	tip.top_radius = 0.0
	tip.bottom_radius = radius * 0.9
	tip.height = tip_h
	tip.radial_segments = 6
	tip.rings = 1
	tip.material = material
	var tip_node := MeshInstance3D.new()
	tip_node.mesh = tip
	tip_node.position = center + base + Vector3(0.0, shaft_h + tip_h * 0.5, 0.0)
	tip_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(tip_node)

func _add_box(local_center: Vector3, size: Vector3, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var node := MeshInstance3D.new()
	node.mesh = box
	node.position = center + local_center
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
