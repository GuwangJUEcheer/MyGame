"""Fixes from the boss-fight bug reports: the monsters' turn survives a failing maintenance stage, GameData sections are parsed once, a boss is poisoned
only by a skill of its own level and by attack-sized damage, and the loot of a boss is announced."""
import unittest
from types import SimpleNamespace

import fake_flash_server as game
from test_monster_rewards import session

CATALOG = game.GAME_DATA_CATALOG
RAW_SECTION = CATALOG.raw_buff.get("PK")


class RuntimeTickTests(unittest.TestCase):
    def test_a_stage_that_fails_is_reported_and_the_tick_goes_on(self):
        result = session()
        ran = []
        result._guarded_stage(lambda: 1 / 0)
        result._guarded_stage(ran.append, "monsters")
        self.assertEqual(ran, ["monsters"])

    def test_a_lost_connection_still_ends_the_tick(self):
        def lost():
            raise ConnectionError('gone')
        with self.assertRaises(ConnectionError):
            session()._guarded_stage(lost)

    def test_a_game_data_section_is_parsed_once(self):
        self.assertIs(CATALOG._decode_section(RAW_SECTION), CATALOG._decode_section(RAW_SECTION))


class PoisonTests(unittest.TestCase):
    boss = SimpleNamespace(boss=True, level=180)

    def test_a_boss_above_the_skill_level_cannot_be_poisoned(self):
        outlevels = game.FakeFlashSession._boss_outlevels
        self.assertEqual((outlevels(self.boss, 20), outlevels(self.boss, 180), outlevels(SimpleNamespace(boss=False, level=180), 20)), (True, False, False))

    def test_a_poisoned_boss_loses_attack_sized_damage_and_other_monsters_a_share_of_their_life(self):
        owner = SimpleNamespace(_current_attack=lambda: 1_000_000)
        monster = game.MonsterState(template_id=1_000_003, max_hp=10_000, hp=10_000)
        periodic = game.FakeFlashSession._periodic_damage
        self.assertEqual((periodic(owner, monster, True, 5.0), periodic(owner, monster, False, 5.0)), (500_000, 500))


class BossLootTests(unittest.TestCase):
    def test_the_loot_is_listed_and_the_end_of_the_pickup_is_announced(self):
        result = session()
        drops = [game.DropState(object_id=1, item_id=16_000_016, x=0, y=0, quantity=3), game.DropState(object_id=2, item_id=500, x=0, y=0, is_money=True)]
        result._announce_boss_loot(drops)
        result._loot_picked_up(1)
        result._loot_picked_up(2)
        listing, done = result.messages[0], result.messages[-1]
        self.assertTrue('共2件' in listing and 'x3' in listing and '金币x500' in listing)
        self.assertIn('全部拾取', done)

    def test_a_drop_that_is_not_the_boss_loot_says_nothing(self):
        result = session()
        result._loot_picked_up(99)
        self.assertEqual(result.messages, [])


if __name__ == '__main__':
    unittest.main()
