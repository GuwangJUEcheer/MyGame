"""The 四战 zone, story-arc, Turtle Island and Tailed Beasts maps ask for level 100, not 150."""
from pathlib import Path
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
FORMER_150_MAPS = (115_080_000, 115_090_000, 115_100_000, *range(115_110_000, 115_520_000, 10_000))


class MapLevelTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def test_the_former_level_150_maps_ask_for_level_100(self):
        levels = {m: self.catalog.get_map(m).required_level for m in FORMER_150_MAPS if self.catalog.get_map(m) is not None}
        self.assertEqual((len(levels), set(levels.values())), (44, {100}))

    def test_no_map_outside_the_movie_dungeons_asks_for_level_150_any_more(self):
        movie_dungeon_maps = 117_010_000
        self.assertFalse([m for m in self.catalog.raw_maps if int(m) < movie_dungeon_maps and self.catalog.get_map(int(m)) is not None
                          and self.catalog.get_map(int(m)).required_level == 150])


if __name__ == '__main__':
    unittest.main()
