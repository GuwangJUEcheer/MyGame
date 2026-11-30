"""The Tailed Beasts arc: no 九尾 and no 六道仙人 stand in its maps, and the bosses that do stand there go for players on their own."""
import sys
import unittest
from pathlib import Path

import fake_flash_server as game

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_tailed_arc as plan  # noqa: E402

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
NINE_TAILS_BOSS, SAGE_BOSS = 2_100_145, 2_100_146
ARC_MAP_COUNT = 5


class TailedArcBossTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        catalog = game.GameDataCatalog(LIVE_DATA)
        cls.standing = {monster.template_id for index in range(ARC_MAP_COUNT) for monster in catalog.get_map(plan.map_id(index)).monsters}

    def test_neither_the_nine_tails_nor_the_sage_stands_in_an_arc_map(self):
        self.assertEqual(self.standing & {NINE_TAILS_BOSS, SAGE_BOSS}, set())

    def test_every_boss_standing_in_the_arc_goes_for_players_on_its_own(self):
        bosses = {boss_id for boss_id in plan.BOSS_MAPS if boss_id in self.standing}
        self.assertEqual({boss for boss in bosses if not game.boss_behavior(boss).engages_on_sight}, set())


if __name__ == '__main__':
    unittest.main()

