"""Three more 四战 maps inspired by the Edo Tensei army, with three new level-170 monsters."""
from pathlib import Path
import unittest
from unittest.mock import patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CAMP = 115_010_000
MAPS = {115_110_000: '秽土军阵', 115_120_000: '金光战场', 115_130_000: '忍联军本阵'}
MONSTERS = {1_000_067: '秽土转生剑士', 1_000_068: '秽土转生忍术师', 1_000_069: '秽土转生巨兵'}


class EdoArmyTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def test_the_maps_have_their_names(self):
        self.assertEqual({m: self.catalog.get_map(m).name for m in MAPS}, MAPS)

    def test_the_camp_leads_to_each_map_and_each_leads_back(self):
        camp = self.catalog.get_map(CAMP)
        for map_id in MAPS:
            entrance = next(p for p in camp.portals.values() if p.target_map_id == map_id)
            (back,) = self.catalog.get_map(map_id).portals.values()
            self.assertEqual((back.target_map_id, back.target_portal_name), (CAMP, entrance.name), map_id)
            self.assertIsNotNone(camp.foothold_below(entrance.x, entrance.y), map_id)

    def test_every_map_is_full_of_level_170_monsters(self):
        for map_id in MAPS:
            monsters = [m for m in self.catalog.get_map(map_id).monsters if not (1_000_070 <= m.template_id <= 1_000_077 or 2_100_090 <= m.template_id <= 2_100_097)]
            levels = {self.catalog.get_monster_definition(m.template_id).level for m in monsters}
            self.assertEqual((len(monsters) >= 20, levels), (True, {170}), map_id)

    def test_the_new_monsters_have_their_names_and_cast_jutsu(self):
        for template, name in MONSTERS.items():
            definition = self.catalog.get_monster_definition(template)
            casts = any(game.FakeFlashSession._attack_element(a.skill_id) for a in definition.attacks)
            self.assertEqual((definition.name, definition.level, casts), (name, 170, True), template)

    def test_white_zetsu_stand_in_every_edo_army_map(self):
        for map_id in MAPS:
            templates = {m.template_id for m in self.catalog.get_map(map_id).monsters}
            self.assertIn(1_000_062, templates, map_id)

    def test_the_art_exists(self):
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in MONSTERS for s in ('', '_info_portrait')]
        files += [f'swf/Back/Back_battlefield_{m}.swf' for m in MAPS]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])


if __name__ == '__main__':
    unittest.main()
