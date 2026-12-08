from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


class LuthadelExpansionStaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.expansion = (ROOT / "scripts/luthadel_city_expansion.gd").read_text(encoding="utf-8")
        cls.city = (ROOT / "scripts/luthadel_city.gd").read_text(encoding="utf-8")
        cls.library = (ROOT / "scripts/luthadel_architecture_library.gd").read_text(encoding="utf-8")
        cls.main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        cls.project = (ROOT / "project.godot").read_text(encoding="utf-8")
        cls.fps = (ROOT / "scripts/fps_meter.gd").read_text(encoding="utf-8")

    def test_expansion_connected_to_city_build(self):
        self.assertIn("CITY_EXPANSION.build(self, _materials)", self.city)

    def test_all_expansion_materials_exist(self):
        used = {
            line.split('"')[1]
            for line in self.expansion.splitlines()
            if '_add_box(batches, "' in line
        }
        declared = set()
        for line in self.library.splitlines():
            if 'materials["' in line:
                declared.add(line.split('materials["', 1)[1].split('"', 1)[0])
        self.assertFalse(used - declared, f"Missing materials: {sorted(used - declared)}")

    def test_district_geometry_uses_multimeshes(self):
        self.assertIn("MultiMesh.new()", self.expansion)
        self.assertIn("MultiMeshInstance3D.new()", self.expansion)
        self.assertIn("_flush_batches", self.expansion)

    def test_canonical_city_features_are_present(self):
        for feature in ("River_Channerel", "Skaa_Western_Tenements", "East_Industrial_Quarter", "Kredik_Shaw", "Southern_Wall_And_Gate"):
            self.assertIn(feature, self.expansion)

    def test_allomantic_anchor_ids_are_present(self):
        expected = (
            "Channerel_Bridge_West_Anchor",
            "Channerel_Bridge_East_Anchor",
            "Channerel_South_Bridge_Anchor",
            "Foundry_Stack_Anchor",
            "Kredik_Shaw_Spire_Anchor",
            "South_Gate_Ironwork_Anchor",
        )
        for anchor in expected:
            self.assertIn(anchor, self.expansion)

    def test_expansion_has_simplified_collision_geometry(self):
        self.assertIn("_add_collision", self.expansion)
        self.assertIn("BoxShape3D.new()", self.expansion)

    def test_fps_meter_is_connected_and_toggleable(self):
        self.assertIn("_build_fps_meter()", self.main)
        self.assertIn("KEY_F3", self.fps)
        self.assertIn("RENDER_TOTAL_DRAW_CALLS_IN_FRAME", self.fps)
        self.assertIn("TIME_PHYSICS_PROCESS", self.fps)

    def test_luthadel_is_the_default_run_scene_and_main_is_preserved(self):
        # Since Pass 21 the game starts in the Luthadel district (luthadel.tscn).
        self.assertIn('run/main_scene="res://scenes/luthadel.tscn"', self.project)
        self.assertTrue((ROOT / "scenes/main.tscn").exists())

    def test_canal_water_material_is_declared(self):
        self.assertIn('materials["canal_water"]', self.library)
        self.assertIn('"canal_water"', self.expansion)

    def test_southern_wall_keeps_a_water_passage_for_the_channerel(self):
        self.assertIn("Channerel_South_Water_Gate_Lintel_Collision", self.expansion)
        self.assertIn("Channerel_Water_Gate_Anchor", self.expansion)

    def test_expansion_uses_the_first_street_building_generator(self):
        self.assertIn('const BUILDINGS := preload("res://scripts/luthadel_building_generator.gd")', self.expansion)
        self.assertIn('const STATIC_BATCHER := preload("res://scripts/luthadel_static_batcher.gd")', self.expansion)
        self.assertGreaterEqual(self.expansion.count("BUILDINGS.build_building("), 3)
        self.assertGreaterEqual(self.expansion.count("STATIC_BATCHER.flatten_building(building)"), 2)
        self.assertIn('gothic_residential', self.expansion)
        self.assertIn('"family": "industrial"', self.expansion)
        self.assertIn('tower_spec[\"family\"] = \"civic\"', self.expansion)

    def test_kredik_shaw_uses_shared_civic_masonry_and_spires(self):
        self.assertIn("Kredik_Shaw_Central_Palace", self.expansion)
        self.assertIn("Kredik_Shaw_Central_Spire_Tower", self.expansion)
        self.assertIn("CylinderMesh.new()", self.expansion)
        self.assertIn('"roof": "mansard"', self.expansion)
        self.assertIn('glass_warm', (ROOT / 'scripts/luthadel_architecture_library.gd').read_text(encoding='utf-8'))


    def test_kredik_shaw_is_dark_but_uses_shared_facade_detailing(self):
        self.assertIn('static func _make_kredik_shaw_materials', self.expansion)
        self.assertIn('"stone_masonry", Color(0.42, 0.43, 0.46)', self.expansion)
        self.assertIn('"lit_window_chance": 0.10', self.expansion)
        self.assertIn('Vector3(0.0, 0.0, -226.0)', self.expansion)
        self.assertIn('masonry_tint', (ROOT / 'scripts/luthadel_building_generator.gd').read_text(encoding='utf-8'))

    def test_industrial_stacks_use_masonry_courses_and_corner_details(self):
        self.assertIn('Brick_Stack_Course', self.expansion)
        self.assertIn('Stack_Stone_Corner', self.expansion)
        self.assertIn('Stack_Iron_Collar', self.expansion)

    def test_building_generator_supports_per_building_lighting_density(self):
        generator = (ROOT / 'scripts/luthadel_building_generator.gd').read_text(encoding='utf-8')
        self.assertIn('lit_window_chance', generator)
        self.assertIn('masonry_tint', generator)

    def test_new_districts_do_not_use_box_only_building_shells(self):
        skaa = self.expansion.split("static func _build_skaa_district(", 1)[1].split("static func _build_industrial_district(", 1)[0]
        industrial = self.expansion.split("static func _build_industrial_district(", 1)[1].split("static func _build_market(", 1)[0]
        palace = self.expansion.split("static func _build_kredik_shaw_precinct(", 1)[1].split("static func _build_outer_gate(", 1)[0]
        self.assertIn("BUILDINGS.build_building", skaa)
        self.assertIn("BUILDINGS.build_building", industrial)
        self.assertIn("BUILDINGS.build_building", palace)
        self.assertNotIn('_add_box(batches, "brick", p + Vector3(0.0, height * 0.5', skaa)
        self.assertNotIn('_add_box(batches, "brick", p + Vector3(0.0, height * 0.5', industrial)


if __name__ == "__main__":
    unittest.main()
