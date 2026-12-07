"""通天塔 floors: real monsters of a fitting level, a 【精英】 every 5th floor, a 【BOSS】 every 10th, all inside the corridor."""
import unittest

import fake_flash_server as game


class TowerFloorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.session = object.__new__(game.FakeFlashSession)
        cls.catalog = game.GAME_DATA_CATALOG

    def plan_levels(self, level):
        return [(self.catalog.get_monster_definition(mob_id), count, is_boss) for mob_id, _, count, is_boss in self.session._tower_level_plan(level)]

    def test_no_floor_uses_pet_bait_or_other_mode_monsters(self):
        names = {definition.name for level in range(1, 61) for definition, _, _ in self.plan_levels(level)}
        self.assertFalse([name for name in names if any(junk in name for junk in game.FakeFlashSession.TOWER_JUNK_NAMES) or "层】" in name])

    def test_ordinary_floors_mix_several_kinds_of_a_fitting_level(self):
        for level in (3, 12, 33, 47, 58):
            commons = [row for row in self.plan_levels(level) if not row[0].boss]
            target = min(game.FakeFlashSession.TOWER_MAX_TARGET_LEVEL, 8 + round(level * 2.2))
            self.assertGreaterEqual(len(commons), 3)
            self.assertTrue(all(abs(definition.level - target) <= 20 for definition, _, _ in commons), level)

    def test_every_fifth_floor_has_an_elite_and_every_tenth_a_single_boss(self):
        elite = self.plan_levels(15)[-1]
        self.assertTrue(elite[0].name.startswith("【精英】") and elite[1] == 2)
        boss = self.plan_levels(40)[-1]
        self.assertTrue(boss[0].name.startswith(game.FakeFlashSession.TOWER_BOSS_PREFIXES) and boss[1:] == (1, True))
        self.assertFalse(any(is_boss for _, _, is_boss in self.plan_levels(41)))

    def test_floors_grow_harder(self):
        def strongest(level):
            return max(definition.level for definition, _, _ in self.plan_levels(level))
        self.assertLess(strongest(2), strongest(20))
        self.assertLess(strongest(20), strongest(40))
        self.assertLess(strongest(40), strongest(60))

    def test_lineup_stays_inside_the_corridor_and_holds_the_whole_plan(self):
        for level in (1, 10, 25, 60):
            lineup = self.session._tower_lineup(level)
            self.assertEqual(len(lineup), sum(count for _, _, count, _ in self.session._tower_level_plan(level)))
            self.assertTrue(all(38 < x < 1973 for _, x in lineup))
            self.assertEqual(lineup, sorted(lineup, key=lambda row: row[1]))

    def test_the_same_floor_is_always_the_same(self):
        self.assertEqual(self.session._tower_level_plan(33), self.session._tower_level_plan(33))


if __name__ == "__main__":
    unittest.main()
