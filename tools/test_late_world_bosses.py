"""The world bosses from 雷影 on are level 180; the earlier ones keep their levels."""
from pathlib import Path
import unittest

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
LATE_BOSSES = {2_100_083: '雷影', 2_100_080: '纲手', 2_100_081: '我爱罗', 2_100_082: '守鹤', 2_100_085: '大野木',
               2_100_090: '橙面具带土', 2_100_091: '白面具带土', 2_100_092: '六道带土'}
EARLIER_BOSS_LEVELS = {2_100_024: 140, 2_100_084: 140}      # 土影 and 水影·照美冥 stand before 雷影 in the list


class LateWorldBossLevelTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)

    def test_the_bosses_from_the_raikage_on_are_level_180(self):
        levels = {name: self.catalog.get_monster_definition(template).level for template, name in LATE_BOSSES.items()}
        self.assertEqual(levels, {name: 180 for name in LATE_BOSSES.values()})

    def test_the_bosses_before_the_raikage_keep_their_levels(self):
        levels = {template: self.catalog.get_monster_definition(template).level for template in EARLIER_BOSS_LEVELS}
        self.assertEqual(levels, EARLIER_BOSS_LEVELS)


if __name__ == '__main__':
    unittest.main()
