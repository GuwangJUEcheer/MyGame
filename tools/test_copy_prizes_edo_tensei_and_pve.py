"""Copy prizes, the 秽土转生 wave plan and Boss ladder, and 百炼忍传 clearing on the Boss."""
from pathlib import Path
from types import SimpleNamespace
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
SHIRO, KIMIMARO, PAIN = 2_100_003, 2_100_004, 2_100_009


class CopyPrizesEdoTenseiAndPveTests(unittest.TestCase):
    def prize(self, copy_id):
        return dict(game.FakeFlashSession._copy_prize(copy_id, game.COPY_REWARD_MULTIPLIER))

    def test_the_first_arena_pays_the_four_new_prizes(self):
        self.assertEqual(self.prize(1), {11_010_057: 10, 16_000_032: 99, 16_000_036: 20, 16_000_057: 99})

    def test_the_edo_tensei_copy_pays_five_eye_blessing_pills(self):
        self.assertEqual(self.prize(4), {15_025_004: 5})

    def test_blood_bond_pays_fifty_luck_charms(self):
        self.assertEqual(self.prize(7), {16_000_015: 50})

    def test_a_level_55_player_meets_白_then_君麻吕(self):
        bosses = [game.edo_tensei_boss_template(55, wave, 20) for wave in range(20)]
        self.assertEqual((bosses[0], bosses[-1], set(bosses)), (SHIRO, KIMIMARO, {SHIRO, KIMIMARO}))

    def test_the_boss_never_gets_weaker_as_the_waves_go_on(self):
        levels = [CATALOG.get_monster_definition(game.edo_tensei_boss_template(100, wave, 20)).level for wave in range(20)]
        self.assertEqual((levels == sorted(levels), levels[-1]), (True, 100))

    def test_the_boss_stats_rise_from_first_to_last_wave(self):
        self.assertEqual([round(game.edo_tensei_boss_stats(wave, 20), 2) for wave in (0, 19)], [1.1, 1.5])

    def test_every_wave_is_thirty_monsters_and_then_one_boss(self):
        plan = CATALOG.copy_wave_plan(game.EDO_TENSEI_COPY_ID, 55)
        shapes = {(len([m for m in wave if not CATALOG.get_monster_definition(m).boss]),
                   [CATALOG.get_monster_definition(m).boss for m in wave][-1], sum(CATALOG.get_monster_definition(m).boss for m in wave))
                  for wave in plan}
        self.assertEqual((len(plan), shapes), (20, {(30, True, 1)}))

    def test_the_monsters_of_a_wave_all_come_from_one_direction(self):
        self.assertEqual(game.EDO_TENSEI_ROUTES_PER_WAVE, 1)

    def test_a_pve_floor_is_cleared_by_its_boss_alone(self):
        monsters = {
            1: SimpleNamespace(template_id=1_000_001, hp=50),
            2: SimpleNamespace(template_id=SHIRO, hp=0),
        }
        session = SimpleNamespace(monsters=monsters)
        clearing = game.FakeFlashSession._pve_clearing_monsters(session)
        self.assertEqual([monster.template_id for monster in clearing], [SHIRO])


if __name__ == '__main__':
    unittest.main()
