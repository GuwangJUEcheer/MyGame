"""Equipment dropped by monsters and bosses never goes above 超影 (level 150): 六道 (level 160) is only made by 六道仙人."""
import random
import unittest

import fake_flash_server as game
import test_elite_sweep as sweep_tests
import test_monster_rewards as rewards

CATALOG = game.GAME_DATA_CATALOG
SUPER_SHADOW_LEVEL = 150
BOSSES = (2_100_113, 2_100_145, 2_100_146, 2_100_132, 2_100_122, 2_100_135, 2_100_148, 2_100_150, 2_100_060, 2_100_009, 2_100_098)


def top_equipment_level(drops):
    levels = [CATALOG.get_equipment_definition(d.item_id).required_level for d in drops
              if not d.is_money and CATALOG.is_equipment_item(d.item_id)]
    return max(levels, default=0)


class DropPoolTests(unittest.TestCase):
    def test_no_equipment_pool_holds_a_six_paths_piece_at_any_level(self):
        for level in range(1, 400):
            for boss in (False, True):
                pool = CATALOG.drop_candidates_by_kind(level, boss)['equipment']
                self.assertLessEqual(max((CATALOG.get_equipment_definition(i).required_level for i in pool), default=0),
                                     SUPER_SHADOW_LEVEL, (level, boss))

    def test_the_copy_boss_equipment_pool_is_capped_too(self):
        for level in (100, 150, 160, 200, 300):
            pool = CATALOG.special_drop_candidates('copy_boss_equipment', 2_100_113)
            self.assertTrue(all(CATALOG.get_equipment_definition(i).required_level <= SUPER_SHADOW_LEVEL for i in pool), level)

    def test_the_old_generic_candidate_list_is_capped_as_well(self):
        pool = CATALOG.drop_candidates(300, True)
        definitions = [CATALOG.get_equipment_definition(i) for i in pool]
        self.assertLessEqual(max(d.required_level for d in definitions if d is not None), SUPER_SHADOW_LEVEL)


class KilledBossTests(unittest.TestCase):
    def test_the_strongest_bosses_never_drop_anything_above_super_shadow(self):
        for template in BOSSES:
            for seed in range(6):
                result = rewards.session(seed)
                result.random = random.Random(seed)
                drops = rewards.kill(result, template, extras=True)
                self.assertLessEqual(top_equipment_level(drops), SUPER_SHADOW_LEVEL, (template, seed))

    def test_the_sweep_of_an_elite_copy_does_not_either(self):
        result = sweep_tests.sweeping_session()
        for copy_id, boss_id in ((20_001, 5_200_010), (20_307, 5_200_046)):
            items = result._roll_vip_elite_sweep_items(copy_id, boss_id)
            definitions = [CATALOG.get_equipment_definition(i['itemId']) for i in items]
            self.assertLessEqual(max((d.required_level for d in definitions if d is not None), default=0), SUPER_SHADOW_LEVEL)

    def test_the_super_shadow_pieces_do_drop_from_strong_bosses(self):
        pool = set(CATALOG.drop_candidates_by_kind(200, True)['equipment'])
        self.assertTrue(pool)
        self.assertEqual({CATALOG.get_equipment_definition(i).required_level for i in pool}, {SUPER_SHADOW_LEVEL})


if __name__ == '__main__':
    unittest.main()
