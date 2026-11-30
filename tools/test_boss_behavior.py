"""BossBehavior: the one table of how special bosses differ from the common rules, and that every boss keeps the behaviour it had before the table."""
import unittest

import fake_flash_server as game

behavior = game.boss_behavior


class BossBehaviorTests(unittest.TestCase):
    def test_a_boss_that_is_not_in_the_table_follows_the_common_rules(self):
        self.assertEqual(behavior(2_100_001), game.BossBehavior(engages_on_sight=False, attack_seconds=None))

    def test_the_tailed_beasts_arc_bosses_go_for_players_on_sight_except_the_nine_tails_and_the_sage(self):
        self.assertEqual([behavior(template).engages_on_sight for template in (2_100_138, 2_100_144, 2_100_147, 2_100_145, 2_100_146)],
                         [True, True, True, False, False])

    def test_the_konoha_crush_arc_and_the_artifact_war_bosses_go_for_players_on_sight(self):
        ids = (*range(2_100_180, 2_100_188), *range(2_200_006, 2_200_013))
        self.assertEqual(([behavior(template).engages_on_sight for template in ids].count(True), behavior(2_200_013).engages_on_sight),
                         (len(ids), False))

    def test_the_attack_rates_are_those_each_boss_had_before(self):
        rates = {template: behavior(template).attack_seconds for template in (
            game.NEJI_ID, game.DEMO_DUMMY_ID, game.SAGE_NARUTO_CLONE_ID, game.SHADOW_CLONE_BODY_ID, 2_100_080, 2_100_081, 2_100_083)}
        self.assertEqual(rates, {game.NEJI_ID: 0.8, game.DEMO_DUMMY_ID: 1.0, game.SAGE_NARUTO_CLONE_ID: 0.7, game.SHADOW_CLONE_BODY_ID: 0.7,
                                 2_100_080: 0.6, 2_100_081: 0.6, 2_100_083: 0.6})

    def test_the_fast_world_kage_do_not_go_for_players_on_sight_by_this_table(self):
        self.assertEqual([behavior(template).engages_on_sight for template in (2_100_080, 2_100_081, 2_100_083)], [False] * 3)

    def test_the_old_loose_sets_are_gone(self):
        self.assertEqual([hasattr(game, name) for name in ('TAILED_ARC_BOSS_IDS', 'AGGRESSIVE_ARC_BOSS_IDS', 'ARTIFACT_WAR_MAP_BOSS_IDS',
                                                           'FAST_BOSS_ATTACK_SECONDS', 'FAST_WORLD_KAGE_IDS')], [False] * 5)


if __name__ == '__main__':
    unittest.main()
