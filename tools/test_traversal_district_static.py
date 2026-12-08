from pathlib import Path
import math
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = (ROOT / "scripts/city/traversal_test_district.gd").read_text(encoding="utf-8")
SCENE = (ROOT / "scenes/traversal_test.tscn").read_text(encoding="utf-8")
PROJECT = (ROOT / "project.godot").read_text(encoding="utf-8")
MAIN_SCENE = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")


class TraversalDistrictStaticTests(unittest.TestCase):
    def test_project_starts_in_luthadel_district(self):
        # Since Pass 21 the game starts in luthadel.tscn; traversal_test.tscn stays a test district.
        self.assertIn('run/main_scene="res://scenes/luthadel.tscn"', PROJECT)

    def test_existing_luthadel_scene_is_instanced_not_replaced(self):
        self.assertIn('path="res://scenes/main.tscn"', SCENE)
        self.assertIn('[node name="Player"', MAIN_SCENE)

    def test_existing_full_player_controller_is_used(self):
        self.assertIn('get_node_or_null("Player") as CharacterBody3D', SCRIPT)
        self.assertIn('preload("res://scripts/city/luthadel_architecture_library.gd")', SCRIPT)

    def test_route_is_approximately_4_85_kilometres(self):
        self.assertIn('const EXPECTED_ROUTE_LENGTH := 4850.16', SCRIPT)
        self.assertIn('func _route_length()', SCRIPT)
        # Recalculate the path from its authored control points to catch accidental edits.
        points = [
            (0.0, 13.0), (-40.0, 13.0), (-40.0, 412.5),
            (-600.0, 412.5), (-600.0, -413.08), (600.0, -413.08),
            (600.0, 412.5), (40.0, 412.5), (40.0, 13.0), (0.0, 13.0)
        ]
        total = sum(math.dist(a, b) for a, b in zip(points, points[1:]))
        self.assertAlmostEqual(total, 4850.16, places=2)

    def test_22_waypoints_are_checked_against_physics(self):
        self.assertIn('const WAYPOINT_COUNT := 22', SCRIPT)
        self.assertIn('func _validate_route_surfaces()', SCRIPT)
        self.assertIn('space.intersect_ray(query)', SCRIPT)
        self.assertIn('waypoints=%d/%d', SCRIPT)

    def test_continuous_ground_and_secondary_streets_exist(self):
        self.assertIn('func _build_urban_ground_and_cross_streets()', SCRIPT)
        self.assertIn('Vector3(1260.0, 0.56, 880.0)', SCRIPT)
        self.assertGreaterEqual(SCRIPT.count('_add_road_segment(ground_root'), 2)

    def test_main_district_has_dense_building_frontages(self):
        self.assertIn('func _build_route_side_districts()', SCRIPT)
        self.assertIn('station_distance := 28.0', SCRIPT)
        self.assertIn('BUILDINGS.build_building(district_root, spec, _materials)', SCRIPT)
        self.assertIn('func _build_inner_block_buildings()', SCRIPT)

    def test_roof_and_facade_instances_are_batched(self):
        self.assertIn('func _add_batched_building(', SCRIPT)
        self.assertIn('func _queue_building_box(', SCRIPT)
        self.assertIn('func _flush_batched_buildings(', SCRIPT)
        self.assertIn('ARCH.add_multimesh(parent', SCRIPT)

    def test_ten_scaffold_clusters_and_catwalk_network(self):
        self.assertIn('func _build_scaffold_network()', SCRIPT)
        self.assertEqual(SCRIPT.count('"height": '), 10)
        self.assertIn('for index in range(4):', SCRIPT)
        self.assertIn('_catwalk_count += 1', SCRIPT)

    def test_spawn_has_physical_metal_supports_for_upward_steel(self):
        self.assertIn('func _build_spawn_allomantic_supports()', SCRIPT)
        self.assertIn('Spawn_Steel_Support_%02d', SCRIPT)
        self.assertIn('allomantic_coin_support', SCRIPT)
        self.assertIn('Spawn_Roof_Rigging', SCRIPT)
        self.assertIn('StaticBody3D.new()', SCRIPT)

    def test_cranes_and_rampart_are_traversable(self):
        self.assertIn('func _build_foundry_cranes()', SCRIPT)
        self.assertIn('Crane_Top_Walkway_Collision', SCRIPT)
        self.assertIn('func _build_east_rampart()', SCRIPT)
        self.assertIn('Rampart_Upper_Walkway', SCRIPT)
        self.assertIn('Rampart_Access_Ramp', SCRIPT)

    def test_four_parkour_obstacle_yards(self):
        self.assertIn('func _build_parkour_yards()', SCRIPT)
        self.assertIn('Parkour_Obstacle_Yard_%02d', SCRIPT)
        self.assertIn('Vault_Obstacle_%02d', SCRIPT)
        self.assertIn('Parkour_Metal_Training_Mast', SCRIPT)

    def test_spawn_is_in_original_street_and_player_velocity_is_reset(self):
        self.assertIn('_player.global_position = Vector3(0.0, 0.42, 13.0)', SCRIPT)
        self.assertIn('_player.velocity = Vector3.ZERO', SCRIPT)

    def test_hud_explains_movement_and_allomancy_controls(self):
        for control in ('WASD mover', 'Shift sprint', 'Space saltar', 'Q Steel', 'E Iron', 'F3 rendimiento'):
            self.assertIn(control, SCRIPT)

    def test_runtime_report_includes_measured_generation_counts(self):
        self.assertIn('TRAVERSAL_TEST_RUNTIME_OK', SCRIPT)
        self.assertIn('_generated_building_count', SCRIPT)
        self.assertIn('func _count_district_collision_shapes()', SCRIPT)
        self.assertIn('find_children("*", "CollisionShape3D", true, false)', SCRIPT)
        self.assertIn('_catwalk_count', SCRIPT)


class SharedCodeStaticTests(unittest.TestCase):
    # Moved from the retired test_luthadel_expansion_static.py: they cover live code.
    def test_fps_meter_is_connected_and_toggleable(self):
        main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        fps = (ROOT / "scripts/ui/fps_meter.gd").read_text(encoding="utf-8")
        self.assertIn("_build_fps_meter()", main)
        self.assertIn("KEY_F3", fps)
        self.assertIn("RENDER_TOTAL_DRAW_CALLS_IN_FRAME", fps)
        self.assertIn("TIME_PHYSICS_PROCESS", fps)

    def test_building_generator_supports_per_building_lighting_density(self):
        generator = (ROOT / "scripts/city/luthadel_building_generator.gd").read_text(encoding="utf-8")
        self.assertIn("lit_window_chance", generator)
        self.assertIn("masonry_tint", generator)


if __name__ == "__main__":
    unittest.main(verbosity=2)
