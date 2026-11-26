"""An ordinary monster comes back two seconds after it dies, and its corpse is cleared first (the client ignores a spawn while it
still holds the corpse of the same object)."""
import contextlib
import io
import time
import unittest
from unittest.mock import patch

import fake_flash_server as game
from test_boss_lifecycle import combat_session

FIELD_MONSTER = 1_000_013        # 怨念白羊, 波之国
KILL_REMOVAL = f'{game.op(game.ServerOpcode.KILL_MONSTER)}:2001:{game.op(game.MonsterRemovalAnimation.IMMEDIATE)}'
SPAWN = f'{game.op(game.ServerOpcode.SPAWN_MONSTER)}:'


def dead_field_monster():
    result = combat_session()
    del result._monster_respawn_delay        # the shared test session stubs the delay; this test needs the real one
    result.war_battle_active = False
    monster = game.MonsterState(object_id=2001, template_id=FIELD_MONSTER, max_hp=100, hp=0, base_max_hp=100)
    result.monsters[monster.object_id] = monster
    result._roll_elite_affixes = lambda definition: ()
    with contextlib.redirect_stdout(io.StringIO()):
        result._handle_monster_killed(monster)
    return result, monster


class RespawnTests(unittest.TestCase):
    def test_an_ordinary_monster_is_due_two_seconds_after_it_dies(self):
        _, monster = dead_field_monster()
        self.assertAlmostEqual(monster.respawn_at - time.monotonic(), 2.0, delta=0.2)

    def test_the_corpse_is_cleared_just_before_the_new_monster_appears(self):
        result, monster = dead_field_monster()
        with patch.object(game.time, 'monotonic', return_value=monster.respawn_at + .01):
            result._refresh_monster_if_due()
        self.assertEqual(result.messages[-2:][0], KILL_REMOVAL)
        self.assertTrue(result.messages[-1].startswith(SPAWN))

    def test_a_respawn_that_comes_before_the_corpse_removal_still_clears_the_corpse_first(self):
        result, monster = dead_field_monster()
        monster.respawn_at, monster.remove_at = time.monotonic() - 1, time.monotonic() + 5
        result._refresh_monster_if_due()
        self.assertEqual((result.messages[-2], monster.remove_at), (KILL_REMOVAL, 0))
        self.assertTrue(result.messages[-1].startswith(SPAWN))


if __name__ == '__main__':
    unittest.main()
