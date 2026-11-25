"""The new hunting maps hold at least as many monsters as 木叶森林."""
import unittest
from pathlib import Path

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
NEW_MAP_IDS = range(115_080_000, 115_520_000, 10_000)
FOREST_MONSTERS = 40                       # 木叶森林 holds 40
FIRST_BOSS_ID = 2_000_000


class NewMapDensityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)

    def monsters(self, map_id):
        return [m for m in self.catalog.get_map(map_id).monsters if m.template_id < FIRST_BOSS_ID]

    def test_there_are_forty_four_new_maps_and_the_forest_holds_forty(self):
        self.assertEqual((len(NEW_MAP_IDS), len([m for m in self.catalog.get_map(102_010_000).monsters])), (44, FOREST_MONSTERS))

    def test_every_new_map_holds_as_many_monsters_as_the_forest(self):
        thin = {map_id: len(self.monsters(map_id)) for map_id in NEW_MAP_IDS if len(self.monsters(map_id)) < FOREST_MONSTERS}
        self.assertEqual(thin, {})



if __name__ == '__main__':
    unittest.main()
