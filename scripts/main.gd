extends Node3D

const InputSetup = preload("res://scripts/input_setup.gd")
const DebugOverlay = preload("res://scripts/ui/debug_overlay.gd")
const Minimap = preload("res://scripts/ui/minimap.gd")
const SightHighlightShader: Shader = preload("res://scripts/allomancy/allomantic_sight.gdshader")
const SightLinesShader: Shader = preload("res://scripts/allomancy/allomantic_sight_lines.gdshader")
const CoinPool = preload("res://scripts/allomancy/coin_pool.gd")
const FpsMeter = preload("res://scripts/ui/fps_meter.gd")
const TraversalTrialRecorder = preload("res://scripts/traversal_trial_recorder.gd")
const WorldTimeController = preload("res://scripts/world_time_controller.gd")
const RendererSwitcher = preload("res://scripts/renderer_switcher.gd")
const AllomancyHUD = preload("res://scripts/ui/allomancy_hud.gd")
const AtmosphereScript = preload("res://scripts/atmosphere/luthadel_atmosphere.gd")
const QualityManagerScript = preload("res://scripts/quality_manager.gd")
const OptionsMenuScript = preload("res://scripts/ui/options_menu.gd")
const MetalHUDScript = preload("res://scripts/metals/metal_hud.gd")
const ControlsPanelScript = preload("res://scripts/ui/controls_panel.gd")
const DetectionHUDScript = preload("res://scripts/ai/detection_hud.gd")
const SoundBusScript = preload("res://scripts/perception/sound_bus.gd")
const SfxScript = preload("res://scripts/perception/sfx_player.gd")
const RefugeServiceScript = preload("res://scripts/metals/refuge_service.gd")
const WheelUIScript = preload("res://scripts/metals/metal_wheel_ui.gd")

var _player: MistbornPlayerController
var _debug_overlay: CanvasLayer
var _minimap_layer: CanvasLayer
var _minimap: MistbornMinimap
var _runtime_prewarm_started := false
var _runtime_prewarm_complete := false
var _coin_pool: MistbornCoinPool
var _coordinate_layer: CanvasLayer
var _coordinate_label: Label
var _coordinate_sample_accumulator: float = 0.0
var _world_time_controller: MistbornWorldTimeController
var _quality_manager: MistbornQualityManager

@export var enable_debug_overlay: bool = false
@export var enable_traversal_trial_tools: bool = false
@export var external_world_provided: bool = false
@export var enable_minimap: bool = true
## Pass 15: show the XYZ readout. Hidden by default; F3 still shows full debug.
@export var show_coordinates: bool = false

var _renderer_switch_pending := false

const INTRO_SECONDS := 6.0
## Demo opening camera (off in screenshot probes).
@export var play_intro := true

func _ready() -> void:
	InputSetup.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.changed.connect(_apply_user_input)
	var active_renderer_at_start := String(RenderingServer.get_current_rendering_method())
	# Pass 18: the active renderer is the truth (Compatibility is the new default);
	# F8 relaunches with an explicit flag, so a stale saved choice must not linger.
	RendererSwitcher.save_preference(active_renderer_at_start)
	_player = $Player as MistbornPlayerController
	_apply_user_input()
	if play_intro and DisplayServer.get_name() != "headless":
		_play_intro.call_deferred()
	_build_world_time_controller()
	# Pass 20: acoustic events, feedback sounds and rest/respawn exist before
	# anything that emits or listens is built.
	var bus := SoundBusScript.new()
	bus.name = "SoundBus"
	add_child(bus)
	var sfx := SfxScript.new()
	sfx.name = "Sfx"
	add_child(sfx)
	add_child(MistbornEars.new())
	var refuge_service := RefugeServiceScript.new()
	refuge_service.name = "RefugeService"
	add_child(refuge_service)
	_build_allomancy_hud()
	_build_quality_manager()
	_apply_performance_defaults()
	_build_environment()
	_build_coin_pool()
	add_child(MistbornBrushFx.new())
	add_child(MistbornInkCut.new())
	if enable_minimap:
		_build_minimap()
	_build_coordinate_readout()
	_build_fps_meter()
	add_child(MistbornFeelReport.new())
	_build_options_menu()
	var metal_hud := MetalHUDScript.new()
	metal_hud.name = "MetalHUD"
	add_child(metal_hud)
	var pair_hud := MistbornPairHUD.new()
	pair_hud.name = "PairHUD"
	add_child(pair_hud)
	var hurt_hud := MistbornHurtHUD.new()
	hurt_hud.name = "HurtHUD"
	add_child(hurt_hud)
	var duel_hud := MistbornDuelHUD.new()
	duel_hud.name = "DuelHUD"
	add_child(duel_hud)
	var controls_panel := ControlsPanelScript.new()
	controls_panel.name = "ControlsPanel"
	add_child(controls_panel)
	add_child(MistbornSitAndWait.new())
	var detection_hud := DetectionHUDScript.new()
	detection_hud.name = "DetectionHUD"
	add_child(detection_hud)
	var wheel_ui := WheelUIScript.new()
	wheel_ui.name = "MetalWheelUI"
	add_child(wheel_ui)
	print("RENDERER_ACTIVE | actual=%s | requested=%s | driver=%s" % [RenderingServer.get_current_rendering_method(), RendererSwitcher.get_requested_renderer(String(RenderingServer.get_current_rendering_method()), str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "forward_plus"))), RenderingServer.get_current_rendering_driver_name()])
	if enable_traversal_trial_tools:
		_build_traversal_trial_recorder()
	if enable_debug_overlay:
		_build_debug_overlay()
	call_deferred("_run_runtime_prewarm")




func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	if event.is_action_pressed("toggle_debug") and _coordinate_layer != null:
		_coordinate_layer.visible = not _coordinate_layer.visible
		MistbornTargetable.debug_world_markers = _coordinate_layer.visible
	if event.is_action_pressed("toggle_ambience"):
		# On to the next part of the day.
		var clock := MistbornDayClock.of(get_tree())
		if clock.running:
			clock.rush(MistbornDayClock.STARTS[(clock.part + 1) % 4], 4.0)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("toggle_renderer"):
		_request_renderer_toggle()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("cycle_render_scale"):
		# Pass 18: F7 cycles the quality preset (Bajo → Medio → Alto).
		var settings := get_node_or_null("/root/GameSettings")
		if settings != null:
			settings.set_value("quality", (int(settings.get_value("quality")) + 1) % 3)
			print("QUALITY_CHANGED | preset=%s" % settings.get_quality_name())
		get_viewport().set_input_as_handled()

func _request_renderer_toggle() -> void:
	if _renderer_switch_pending:
		return
	var project_default := str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "forward_plus"))
	var current_request := RendererSwitcher.get_requested_renderer(String(RenderingServer.get_current_rendering_method()), project_default)
	var target_renderer := RendererSwitcher.get_other_renderer(current_request)
	var project_path := ProjectSettings.globalize_path("res://")
	var restart_arguments := RendererSwitcher.build_launch_arguments(
		target_renderer,
		project_path,
		OS.has_feature("editor"),
		OS.get_cmdline_user_args()
	)
	if restart_arguments.is_empty():
		push_error("RENDERER_SWITCH_FAILED | invalid target renderer: %s" % target_renderer)
		return

	# Persist the user's selected renderer so ordinary launches keep the last
	# choice. The explicit CLI flag passed to the new instance takes precedence.
	var previous_preference := RendererSwitcher.read_saved_preference()
	var save_error: Error = RendererSwitcher.save_preference(target_renderer)
	if save_error != OK:
		push_error("RENDERER_SWITCH_FAILED | could not save renderer preference: %s" % error_string(save_error))
		return

	# create_instance starts the same Godot executable with the new renderer.
	# The old process exits only after the new instance was created successfully.
	var process_id := OS.create_instance(restart_arguments)
	if process_id < 0:
		if previous_preference.is_empty():
			RendererSwitcher.clear_preference()
		else:
			RendererSwitcher.save_preference(previous_preference)
		push_error("RENDERER_SWITCH_FAILED | Godot could not launch the new instance")
		return

	_renderer_switch_pending = true
	print("RENDERER_SWITCH | from=%s | requested=%s | pid=%d" % [RenderingServer.get_current_rendering_method(), target_renderer, process_id])
	# Give the new process a moment to initialize before closing this instance.
	await get_tree().create_timer(0.30, true, false, true).timeout
	get_tree().quit()

func _build_quality_manager() -> void:
	_quality_manager = QualityManagerScript.new() as MistbornQualityManager
	_quality_manager.name = "QualityManager"
	_quality_manager.set_player(_player)
	add_child(_quality_manager)

func _build_options_menu() -> void:
	var menu := OptionsMenuScript.new()
	menu.name = "OptionsMenu"
	add_child(menu)

func _apply_performance_defaults() -> void:
	# Pass 18: the quality manager owns the 3D scale (preset + dynamic resolution); it has
	# its own fallback preset when GameSettings is missing. Pass 22 removed the older
	# fixed-scale path that ran before the manager existed.
	var viewport := get_viewport()
	if viewport != null:
		viewport.msaa_3d = Viewport.MSAA_DISABLED
	if _quality_manager != null:
		_quality_manager.apply_all()

func _build_world_time_controller() -> void:
	_world_time_controller = WorldTimeController.new() as MistbornWorldTimeController
	_world_time_controller.name = "WorldTimeController"
	add_child(_world_time_controller)


func _build_allomancy_hud() -> void:
	var hud := AllomancyHUD.new()
	hud.name = "AllomancyHUD"
	add_child(hud)

func _build_coin_pool() -> void:
	_coin_pool = CoinPool.new()
	_coin_pool.name = "CoinPool"
	_coin_pool.warm_pool_size = 6
	add_child(_coin_pool)

func _prewarm_runtime_assets() -> void:
	if _runtime_prewarm_started:
		return
	_runtime_prewarm_started = true

	# Shader warm-up only. Actual coin instances are pre-created by CoinPool so
	# the first player throw/jump reuses an already initialized gameplay object.
	var prewarm_viewport := SubViewport.new()
	prewarm_viewport.name = "__RuntimePrewarmViewport"
	prewarm_viewport.size = Vector2i(8, 8)
	prewarm_viewport.transparent_bg = true
	prewarm_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(prewarm_viewport)

	var prewarm_camera := Camera3D.new()
	prewarm_camera.position = Vector3(0.0, 0.0, 2.0)
	prewarm_camera.current = true
	prewarm_viewport.add_child(prewarm_camera)

	var highlight_quad := MeshInstance3D.new()
	var highlight_mesh := QuadMesh.new()
	highlight_mesh.size = Vector2(1.0, 1.0)
	highlight_quad.mesh = highlight_mesh
	var highlight_material := ShaderMaterial.new()
	highlight_material.shader = SightHighlightShader
	highlight_material.set_shader_parameter("sight_color", Color(0.10, 0.48, 1.0, 0.72))
	highlight_quad.material_override = highlight_material
	prewarm_viewport.add_child(highlight_quad)

	var line_quad := MeshInstance3D.new()
	var line_mesh := QuadMesh.new()
	line_mesh.size = Vector2(1.0, 1.0)
	line_quad.mesh = line_mesh
	line_quad.position = Vector3(0.0, 0.0, -0.01)
	var line_material := ShaderMaterial.new()
	line_material.shader = SightLinesShader
	line_quad.material_override = line_material
	prewarm_viewport.add_child(line_quad)

	await get_tree().process_frame
	await get_tree().process_frame

	if is_instance_valid(prewarm_viewport):
		prewarm_viewport.queue_free()

func _run_runtime_prewarm() -> void:
	# Durante este tramo el jugador queda congelado solo hasta terminar el
	# calentamiento; así la primera entrada de Steel Coin Interaction nunca compite con él.
	if _player == null:
		return

	var previous_process_mode: Node.ProcessMode = _player.process_mode
	_player.process_mode = Node.PROCESS_MODE_DISABLED

	await _prewarm_runtime_assets()

	await _prewarm_steel_coin_interaction()
	_runtime_prewarm_complete = true

	_player.process_mode = previous_process_mode


func is_runtime_prewarm_complete() -> bool:
	return _runtime_prewarm_complete


func _prewarm_steel_coin_interaction() -> void:
	if _player == null:
		return
	var traversal: MistbornTraversalController = _player.get_node_or_null("Traversal") as MistbornTraversalController
	if traversal != null:
		await traversal.prewarm_steel_coin_interaction()


func _build_fps_meter() -> void:
	var meter := FpsMeter.new()
	meter.name = "FpsMeter"
	add_child(meter)

func _build_debug_overlay() -> void:
	_debug_overlay = DebugOverlay.new()
	add_child(_debug_overlay)

func _build_traversal_trial_recorder() -> void:
	var recorder := TraversalTrialRecorder.new()
	recorder.name = "TraversalTrialRecorder"
	add_child(recorder)



func _build_coordinate_readout() -> void:
	_coordinate_layer = CanvasLayer.new()
	_coordinate_layer.name = "CoordinateReadoutLayer"
	_coordinate_layer.layer = 30
	add_child(_coordinate_layer)

	_coordinate_label = Label.new()
	_coordinate_label.name = "Coordinates"
	_coordinate_label.anchor_left = 1.0
	_coordinate_label.anchor_right = 1.0
	_coordinate_label.offset_left = -285.0
	_coordinate_label.offset_right = -18.0
	_coordinate_label.offset_top = 16.0
	_coordinate_label.offset_bottom = 48.0
	_coordinate_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_coordinate_label.add_theme_font_size_override("font_size", 17)
	_coordinate_label.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0, 0.96))
	_coordinate_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.86))
	_coordinate_label.add_theme_constant_override("outline_size", 5)
	_coordinate_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coordinate_layer.add_child(_coordinate_label)
	_coordinate_layer.visible = show_coordinates
	_update_coordinate_readout()

func _process(delta: float) -> void:
	_coordinate_sample_accumulator += delta
	if _coordinate_sample_accumulator >= 0.05:
		_coordinate_sample_accumulator = 0.0
		_update_coordinate_readout()

func _update_coordinate_readout() -> void:
	if _coordinate_label == null:
		return
	if _player == null:
		_coordinate_label.text = "XYZ  --"
		return
	var p: Vector3 = _player.global_position
	_coordinate_label.text = "X %8.2f   Y %8.2f   Z %8.2f" % [p.x, p.y, p.z]

func _build_minimap() -> void:
	_minimap_layer = CanvasLayer.new()
	_minimap_layer.name = "MinimapLayer"
	_minimap_layer.layer = 20
	add_child(_minimap_layer)
	_minimap = Minimap.new()
	_minimap.name = "Minimap"
	_minimap.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_minimap.offset_left = 12.0
	_minimap.offset_top = -218.0
	_minimap.offset_right = 218.0
	_minimap.offset_bottom = -12.0
	_minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap_layer.add_child(_minimap)

func _build_environment() -> void:
	var atmosphere := AtmosphereScript.new()
	atmosphere.name = "LuthadelAtmosphere"
	add_child(atmosphere)
	# The traversal district is a complete external world. Do not generate the
	# smaller production-city slice inside it as well (duplicate streets/buildings
	# were a major source of draw calls and startup work).
	if external_world_provided:
		return
	# Standalone main.tscn (tests, agent_runtime.tscn, playground.tscn): flat test ground.
	_build_experiment_playground()

func _build_experiment_playground() -> void:
	# Laboratorio de traversal. Es deliberadamente abierto para que el jugador
	# pueda probar rangos, altura, masa, Iron/Steel y Steel Coin Interaction sin geometría urbana
	# interfiriendo con la lectura. Todas las distancias de prueba relevantes
	# respetan el radio alomántico vigente de 35 m.
	_add_box_static("PlaygroundGround", Vector3(0, -0.45, 0), Vector3(220, 0.9, 220), Color(0.060, 0.058, 0.055, 1.0))
	_add_box_static("PlaygroundNorthLane", Vector3(0, 0.01, -55), Vector3(9.0, 0.12, 110), Color(0.095, 0.090, 0.086, 1.0))
	_add_box_static("PlaygroundSouthLane", Vector3(0, 0.01, 55), Vector3(9.0, 0.12, 110), Color(0.095, 0.090, 0.086, 1.0))
	_add_box_static("PlaygroundEastLane", Vector3(55, 0.01, 0), Vector3(110, 0.12, 9.0), Color(0.095, 0.090, 0.086, 1.0))
	_add_box_static("PlaygroundWestLane", Vector3(-55, 0.01, 0), Vector3(110, 0.12, 9.0), Color(0.095, 0.090, 0.086, 1.0))

	# Referencia visual exacta del radio alomántico vigente.
	for i in range(36):
		var angle := TAU * float(i) / 36.0
		var r := 35.0
		var p := Vector3(cos(angle) * r, 0.065, sin(angle) * r)
		var marker := _add_box_static("Range35_%02d" % i, p, Vector3(1.8, 0.035, 0.16), Color(0.15, 0.26, 0.34, 0.52))
		marker.rotation.y = -angle
	_add_playground_label("RANGO ALLOMÁNTICO · 35 m", Vector3(0, 0.42, -35.7))

	# Corredor de farolas altas para Iron/Steel. Sólo la punta es targetable.
	for i in range(9):
		var z := -72.0 + i * 18.0
		_add_playground_lamp("LabLamp_W_%02d" % i, Vector3(-14.0, 0.0, z), 11.0)
		_add_playground_lamp("LabLamp_E_%02d" % i, Vector3(14.0, 0.0, z), 11.0)

	# Escalera vertical experimental: anclajes a distintas alturas, pero todos
	# dentro de una esfera de 35 m desde el centro del laboratorio.
	var heights := [4.0, 8.0, 12.0, 16.0, 20.0, 24.0, 28.0]
	for i in range(heights.size()):
		var h: float = heights[i]
		_add_target_to_world("VerticalAnchor_%02d" % i, "Anclaje vertical %02d m" % int(h), "ANCHOR", Vector3(0, h, -22.0), Vector3(1.15, 0.55, 1.15), 4.0 + i * 0.1)

	# Banco de dirección: objetivos delante, laterales y detrás para probar
	# la restricción absoluta de intención durante Steel.
	_add_target_to_world("Direction_Front", "Dirección · delante", "ANCHOR", Vector3(0, 2.5, -22.0), Vector3(1.0, 0.65, 1.0), 5.0)
	_add_target_to_world("Direction_FrontLeft", "Dirección · delante izquierda", "ANCHOR", Vector3(-13.0, 2.5, -20.0), Vector3(1.0, 0.65, 1.0), 4.8)
	_add_target_to_world("Direction_FrontRight", "Dirección · delante derecha", "ANCHOR", Vector3(13.0, 2.5, -20.0), Vector3(1.0, 0.65, 1.0), 4.8)
	_add_target_to_world("Direction_Back", "Dirección · detrás (debe descartarse)", "ANCHOR", Vector3(0, 2.5, 22.0), Vector3(1.0, 0.65, 1.0), 5.0)

	# Banco de masas: pequeño, medio y anclaje pesado.
	_add_target_to_world("MassSmall", "Masa · 8 kg", "SMALL_OBJECT", Vector3(-18.0, 1.5, 16.0), Vector3(1.0, 1.0, 1.0), 2.0)
	_add_target_to_world("MassMedium", "Masa · 25 kg", "METAL_OBJECT", Vector3(-6.0, 1.5, 16.0), Vector3(1.2, 1.2, 1.2), 2.2)
	_add_target_to_world("MassAnchor", "Masa · anclaje pesado", "ANCHOR", Vector3(8.0, 1.5, 16.0), Vector3(1.4, 1.4, 1.4), 3.0)

	# Soporte: objetivo ligero junto a una estructura pesada.
	_add_box_static("SupportWall", Vector3(22.0, 4.0, 14.0), Vector3(1.2, 8.0, 8.0), Color(0.16, 0.15, 0.14, 1.0))
	_add_target_to_world("SupportedSmall", "Masa ligera bloqueada por soporte", "SMALL_OBJECT", Vector3(20.6, 1.5, 14.0), Vector3(0.9, 0.9, 0.9), 2.4)

	# Pads a varias alturas para ensayar caída + nuevo Steel sin edificio urbano.
	for i in range(5):
		var h := 4.0 + i * 4.0
		_add_box_static("AirPad_%02d" % i, Vector3(48.0 + i * 3.0, h, -8.0), Vector3(10.0, 0.5, 10.0), Color(0.10, 0.095, 0.09, 1.0))

	_add_playground_label("DIRECCIÓN / STEEL", Vector3(0, 3.3, -15.0))
	_add_playground_label("IRON · ALTURA", Vector3(0, 30.8, -22.0))
	_add_playground_label("MASA + SOPORTE", Vector3(-4.0, 4.1, 14.0))
	_add_playground_label("STEEL COIN INTERACTION · ESPACIO ABIERTO", Vector3(0, 0.6, 48.0))

func _add_playground_label(text: String, position: Vector3) -> void:
	var label := Label3D.new()
	label.name = "LabLabel_" + text.replace(" ", "_")
	label.text = text
	label.position = position
	label.font_size = 24
	label.modulate = Color(0.62, 0.64, 0.67, 0.92)
	label.outline_size = 5
	label.outline_modulate = Color(0.02, 0.02, 0.02, 0.95)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func _add_playground_lamp(node_name: String, ground_pos: Vector3, height: float) -> MistbornTargetable:
	var root := Node3D.new()
	root.name = node_name
	root.position = ground_pos
	add_child(root)
	_add_cylinder_visual(root, Vector3(0, height * 0.5, 0), 0.11, height, Color(0.070, 0.075, 0.080, 1.0))
	_add_box_visual(root, Vector3(0, height - 0.25, 0), Vector3(0.95, 0.28, 0.95), Color(0.11, 0.115, 0.12, 1.0))
	var tip_root := Node3D.new()
	tip_root.name = "AllomanticTip"
	tip_root.position = Vector3(0, height + 0.03, 0)
	root.add_child(tip_root)
	var tip := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = 0.18
	shape.bottom_radius = 0.22
	shape.height = 0.34
	shape.radial_segments = 20
	tip.mesh = shape
	tip.material_override = _make_material(Color(0.46, 0.48, 0.51, 1.0), 0.85)
	tip_root.add_child(tip)
	var body := StaticBody3D.new()
	body.name = "PhysicalLampStructure"
	body.collision_layer = 1
	body.collision_mask = 0
	var pole_collision := CollisionShape3D.new()
	var pole_shape := CylinderShape3D.new()
	pole_shape.radius = 0.13
	pole_shape.height = height
	pole_collision.shape = pole_shape
	pole_collision.position = Vector3(0, height * 0.5, 0)
	body.add_child(pole_collision)
	var head_collision := CollisionShape3D.new()
	var head_shape := BoxShape3D.new()
	head_shape.size = Vector3(0.95, 0.28, 0.95)
	head_collision.shape = head_shape
	head_collision.position = Vector3(0, height - 0.25, 0)
	body.add_child(head_collision)
	root.add_child(body)
	var target := _add_target_to_parent(tip_root, node_name + "_tip", "Punta metálica del farol", "ANCHOR", Vector3.ZERO, Vector3(0.50, 0.34, 0.50), 3.2, false)
	target.set_meta("allomantic_physical_body", body)
	target.set_physical_body(body)
	target.standable_on = true
	return target


func _add_box_visual(parent: Node3D, local_position: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.position = local_position
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _make_material(color)
	parent.add_child(mesh)
	return mesh

func _add_cylinder_visual(parent: Node3D, local_position: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.position = local_position
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	mesh.mesh = cylinder
	mesh.material_override = _make_material(color, 0.55)
	parent.add_child(mesh)
	return mesh

func _add_target_to_world(target_id: String, display_name: String, target_type: String, center: Vector3, size: Vector3, priority: float) -> MistbornTargetable:
	var target := _add_target_box(target_id, display_name, target_type, center, size, priority)
	return target

func _add_target_to_parent(parent: Node3D, target_id: String, display_name: String, target_type: String, local_position: Vector3, size: Vector3, priority: float, add_physical_collision: bool = true) -> MistbornTargetable:
	var target := MistbornTargetable.new()
	target.name = "Target_" + target_id
	target.target_id = target_id
	target.display_name = display_name
	target.target_type = target_type
	target.selection_priority = priority
	target.position = local_position
	target.target_size_priority = 0.90
	target.target_height_priority = 0.90
	target.target_accessibility = 0.86
	target.is_metallic = true
	target.steel_pushable = true
	target.iron_pullable = true
	target.allomantic_profile = "ANCHOR"
	target.show_in_allomantic_sight = true
	target.standable_on = true
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size * 1.15
	collision.shape = shape
	target.add_child(collision)
	if add_physical_collision:
		_add_physical_target_collision(target, shape.size)
	parent.add_child(target)
	return target

func _add_physical_target_collision(target: MistbornTargetable, size: Vector3) -> void:
	if target == null or target.target_type == "CHARACTER":
		return
	var body := StaticBody3D.new()
	body.name = "PhysicalMetalObject"
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	target.add_child(body)
	target.set_physical_body(body)


func _add_target_box(target_id: String, display_name: String, target_type: String, center: Vector3, size: Vector3, priority: float) -> MistbornTargetable:
	var target := MistbornTargetable.new()
	target.name = "Target_" + target_id
	target.target_id = target_id
	target.display_name = display_name
	target.target_type = target_type
	target.selection_priority = priority
	target.position = center
	match target_type:
		"ANCHOR":
			target.target_size_priority = 0.92
			target.target_height_priority = 0.95
			target.target_accessibility = 0.82
		"COIN":
			target.target_size_priority = 0.90
			target.target_height_priority = 0.55
			target.target_accessibility = 0.98
		"METAL_OBJECT":
			target.target_size_priority = 0.72
			target.target_height_priority = 0.52
			target.target_accessibility = 0.90
		"CHARACTER":
			target.target_size_priority = 0.80
			target.target_height_priority = 0.66
			target.target_accessibility = 0.88
	var is_metal := target_type in ["ANCHOR", "COIN", "METAL_OBJECT", "SMALL_OBJECT", "CHARACTER"]
	target.is_metallic = is_metal
	match target_type:
		"ANCHOR": target.allomantic_visual_mass = 1000000.0
		"COIN": target.allomantic_visual_mass = 0.03
		"METAL_OBJECT": target.allomantic_visual_mass = 25.0
		"SMALL_OBJECT": target.allomantic_visual_mass = 8.0
		"CHARACTER": target.allomantic_visual_mass = 75.0
		_: target.allomantic_visual_mass = 150.0
	target.steel_pushable = is_metal
	target.iron_pullable = is_metal
	target.show_in_allomantic_sight = is_metal
	# A sufficiently broad physical metal object can serve as a landing surface,
	# not just as a force anchor. Narrow rails, coins and characters stay non-mountable.
	var has_stable_perch_footprint: bool = target_type not in ["COIN", "CHARACTER"] and size.x >= 0.80 and size.z >= 0.80
	target.standable_on = has_stable_perch_footprint
	target.mountable_on_arrival = has_stable_perch_footprint
	match target_type:
		"ANCHOR":
			target.allomantic_profile = "ANCHOR"
		"COIN":
			target.allomantic_profile = "PROJECTILE"
		"METAL_OBJECT", "SMALL_OBJECT":
			target.allomantic_profile = "SMALL_OBJECT"
		"CHARACTER":
			target.allomantic_profile = "CHARACTER"
		_:
			target.allomantic_profile = "DECORATIVE"

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size * 1.18
	collision.shape = shape
	target.add_child(collision)
	_add_physical_target_collision(target, shape.size)

	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var visual_color := Color(0.40, 0.38, 0.36, 1.0) if not is_metal else Color(0.50, 0.52, 0.55, 1.0)
	mesh.material_override = _make_material(visual_color, 0.8 if is_metal else 0.0)
	target.add_child(mesh)
	add_child(target)
	return target

func _add_box_static(node_name: String, center: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = center

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _make_material(color)
	body.add_child(mesh)

	add_child(body)
	return body

func _make_material(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.78
	return material

## S-UI-08: saved keys, «alternar», double-tap and counter windows, aim sensitivity.
func _apply_user_input() -> void:
	var settings := get_node_or_null("/root/GameSettings")
	InputSetup.apply_user(settings)
	if settings == null or _player == null:
		return
	_player.steel_coin_double_tap_window = clampf(float(settings.get_value("double_tap_window")), 0.3, 0.8)
	var melee := _player.get_node_or_null("Melee")
	if melee != null:
		melee.set("parry_ease", clampf(float(settings.get_value("counter_window")), 1.0, 2.0))
	var rig := _player.get_node_or_null("CameraRig")
	if rig != null:
		rig.set("aim_sensitivity_scale", 0.66 * clampf(float(settings.get_value("aim_sensitivity")), 0.25, 4.0))


## Opening shot: ash falls before the red sun, over the roofs, and the camera comes down to
## the player. Cosmetic only: the simulation runs as usual; any key hurries it; skipped headless.
func _play_intro() -> void:
	await get_tree().process_frame
	var game_cam := get_viewport().get_camera_3d()
	if game_cam == null:
		return
	var intro := Camera3D.new()
	intro.fov = game_cam.fov
	add_child(intro)
	var end := game_cam.global_transform
	var eye := end.origin + Vector3.UP * 15.0 + end.basis.z * 20.0
	# Between the keep and the sun, a little above the horizon.
	var ahead := Vector3(-end.basis.z.x, 0.0, -end.basis.z.z).normalized().rotated(Vector3.UP, deg_to_rad(6.0))
	var from := Transform3D(Basis.IDENTITY, eye).looking_at(eye + ahead + Vector3.UP * 0.20)
	intro.global_transform = from
	intro.make_current()
	var t := 0.0
	while t < INTRO_SECONDS:
		await get_tree().process_frame
		t += minf(get_process_delta_time(), 0.1) * (5.0 if Input.is_anything_pressed() else 1.0)
		intro.global_transform = from.interpolate_with(game_cam.global_transform, smoothstep(0.35, 1.0, t / INTRO_SECONDS))
	game_cam.make_current()
	intro.queue_free()
