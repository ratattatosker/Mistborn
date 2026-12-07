extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("_run_main_check")

func _run_main_check() -> void:
	var main := MAIN_SCENE.instantiate() as Node3D
	root.add_child(main)
	await process_frame
	var city := main.get_node_or_null("LuthadelCity") as LuthadelCity
	assert(city != null, "Main scene did not build LuthadelCity")
	var expansion := city.get_node_or_null("Luthadel_Expansion_002")
	assert(expansion != null, "Missing Luthadel_Expansion_002")
	assert(expansion.get_node_or_null("River_Channerel_And_Bridges") != null, "Missing Channerel")
	assert(expansion.get_node_or_null("Skaa_Western_Tenements_Visuals") != null, "Missing Skaa district")
	assert(expansion.get_node_or_null("East_Industrial_Quarter_Visuals") != null, "Missing industrial district")
	assert(expansion.get_node_or_null("Kredik_Shaw_Spired_Palace_Visuals") != null, "Missing Kredik Shaw")
	assert(expansion.find_child("Channerel_South_Water_Gate_Lintel_Collision", true, false) != null, "Missing Channerel water gate")
	assert(main.get_node_or_null("FpsMeter") != null, "FPS meter missing from main scene")
	var target_ids: Array[String] = []
	for node in expansion.find_children("*", "MistbornTargetable", true, false):
		var target := node as MistbornTargetable
		if target != null:
			target_ids.append(target.target_id)
	for expected_id in ["Channerel_Bridge_West_Anchor", "Channerel_Bridge_East_Anchor", "Channerel_South_Bridge_Anchor", "Foundry_Stack_Anchor", "Kredik_Shaw_Spire_Anchor", "South_Gate_Ironwork_Anchor", "Channerel_Water_Gate_Anchor"]:
		assert(target_ids.has(expected_id), "Missing allomantic anchor: " + expected_id)
	var multimeshes := expansion.find_children("*", "MultiMeshInstance3D", true, false).size()
	var colliders := expansion.find_children("*", "CollisionShape3D", true, false).size()
	assert(multimeshes >= 10, "Expansion geometry batches missing")
	assert(expansion.find_child("Kredik_Shaw_Central_Palace", true, false) != null, "Missing generated central palace")
	assert(expansion.find_child("Kredik_Shaw_Central_Spire_Tower", true, false) != null, "Missing generated central spire tower")
	assert(expansion.find_child("Skaa_Tenement_01", true, false) != null, "Missing generated Skaa tenement")
	assert(expansion.find_child("Channerel_Foundry_01", true, false) != null, "Missing generated foundry")
	assert(colliders >= 30, "Expansion collision coverage too low")
	var generated_buildings := 0
	for node in expansion.find_children("*", "Node3D", true, false):
		if node.is_in_group("luthadel_building"):
			generated_buildings += 1
	assert(generated_buildings >= 25, "New districts are not using the shared detailed building generator")
	print("LUTHADEL_MAIN_RUNTIME_OK | batches=%d | colliders=%d | anchors=%d | generated_buildings=%d | fps_hud=present" % [multimeshes, colliders, target_ids.size(), generated_buildings])
	main.queue_free()
	await process_frame
	await process_frame
	quit()
