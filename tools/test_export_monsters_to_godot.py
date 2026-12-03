import unittest

import export_monsters_to_godot as export


class GodotRowTests(unittest.TestCase):
    def test_a_boss_row_has_the_remakes_fields_with_its_skill_table(self):
        info = {"level": 100, "maxHP": 5000, "atk": 70, "def": 9, "boss": 1, "firstAttack": 1, "skill": {"0": {"skill": 9503, "skillRate": 10}}}
        row = export.godot_row("2100124", "日向宁次", info)
        self.assertEqual((row["name"], row["max_hp"], row["defense"], row["first_attack"], row["walk_rate"], row["skill"]["0"]["skill"]),
                         ("日向宁次", 5000, 9, True, 5, 9503))

    def test_missing_rows_skip_the_ids_the_remake_has(self):
        rows = export.missing_rows({"1000001": {}})
        self.assertNotIn("1000001", rows)
        self.assertIn("2100124", rows)
