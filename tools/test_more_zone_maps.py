"""Eight more 四战 battlefields, each held by two or three kinds of level-170 monsters."""
from pathlib import Path
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CAMP = 115_010_000
MAPS = {
    115_140_000: '十尾之森', 115_150_000: '河川战线', 115_160_000: '海岸要塞', 115_170_000: '雪原战地',
    115_180_000: '木叶外围', 115_190_000: '云隐山道', 115_200_000: '沙漠战场', 115_210_000: '岩隐荒山',
}


class MoreZoneMapsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')
        cls.maps = MAPS

    def test_there_are_eight_maps_with_their_names(self):
        self.assertEqual({i: self.catalog.get_map(i).name for i in self.maps}, MAPS)

    def test_the_camp_leads_to_each_map_and_each_leads_back(self):
        camp = self.catalog.get_map(CAMP)
        for map_id in self.maps:
            entrance = next(p for p in camp.portals.values() if p.target_map_id == map_id)
            (back,) = self.catalog.get_map(map_id).portals.values()
            self.assertEqual((back.target_map_id, back.target_portal_name), (CAMP, entrance.name), map_id)
            self.assertIsNotNone(camp.foothold_below(entrance.x, entrance.y), map_id)

    def test_each_map_has_two_or_three_kinds_of_level_170_monsters_in_numbers(self):
        for map_id in self.maps:
            monsters = [m for m in self.catalog.get_map(map_id).monsters if not (1_000_070 <= m.template_id <= 1_000_077 or 2_100_090 <= m.template_id <= 2_100_097)]
            kinds = {m.template_id for m in monsters}
            levels = {self.catalog.get_monster_definition(t).level for t in kinds}
            self.assertEqual((2 <= len(kinds) <= 3, len(monsters) >= 25, levels), (True, True, {170}), map_id)

    def test_the_backgrounds_exist(self):
        self.assertEqual([i for i in self.maps if not (WWW / f'swf/Back/Back_battlefield_{i}.swf').exists()], [])


if __name__ == '__main__':
    unittest.main()
