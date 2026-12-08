@tool
extends EditorScript

const ARCHITECTURE := preload("res://scripts/city/luthadel_architecture_library.gd")
const GENERATOR := preload("res://scripts/city/luthadel_building_generator.gd")
const STREET_LAYOUT := preload("res://scripts/city/luthadel_street_layout.gd")
const OUTPUT_DIRECTORY := "res://scenes/generated_buildings"

func _run() -> void:
	var absolute_directory := ProjectSettings.globalize_path(OUTPUT_DIRECTORY)
	var directory_error := DirAccess.make_dir_recursive_absolute(absolute_directory)
	if directory_error != OK:
		push_error("Could not create generated building directory: %s" % error_string(directory_error))
		return
	var materials := ARCHITECTURE.create_materials()
	var saved_count := 0
	for original_spec in STREET_LAYOUT.building_specs():
		var spec: Dictionary = original_spec.duplicate(true)
		spec["position"] = Vector3.ZERO
		spec["rotation_y"] = 0.0
		var staging := Node3D.new()
		var building := GENERATOR.build_building(staging, spec, materials)
		_assign_scene_ownership(building, building)
		staging.remove_child(building)
		staging.free()
		var packed := PackedScene.new()
		var pack_error := packed.pack(building)
		if pack_error != OK:
			push_error("Could not pack %s: %s" % [building.name, error_string(pack_error)])
			building.free()
			continue
		var destination := OUTPUT_DIRECTORY.path_join(String(spec["id"]) + ".tscn")
		var save_error := ResourceSaver.save(packed, destination)
		if save_error != OK:
			push_error("Could not save %s: %s" % [destination, error_string(save_error)])
		else:
			saved_count += 1
		building.free()
	get_editor_interface().get_resource_filesystem().scan()
	print("Luthadel modular bake complete: %d/%d building scenes saved." % [saved_count, STREET_LAYOUT.building_specs().size()])

func _assign_scene_ownership(parent: Node, scene_root: Node) -> void:
	for child in parent.get_children():
		child.owner = scene_root
		_assign_scene_ownership(child, scene_root)
