"""A boss that cannot walk to a player on another platform jumps to them only now and then, not on every step."""
import copy
import time
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game
import test_training_arena as arena_tests

CATALOG = game.GAME_DATA_CATALOG
SWORD_WAR_MAP, SWORD_BOSS = 501_000_000, 2_200_006
FIGHT_SECONDS = 36
TICK_SECONDS = 0.05


def fight_with_no_path_to_the_player():
    result = arena_tests.arena()
    arena_tests.prepare_ai(result)
    result.active_copy_id = None
    result.copy_instance_id = 0
    result.character.map_id = SWORD_WAR_MAP
    result.current_map = CATALOG.get_map(SWORD_WAR_MAP)
    boss = copy.deepcopy(next(m for m in result.current_map.monsters if m.template_id == SWORD_BOSS))
    result.monsters = {boss.object_id: boss}
    result.character.level = 168
    result._current_attack = lambda: 500_000
    other_floor = min((f for f in result.current_map.footholds.values()
                       if f.foothold_id != boss.foothold and f.right - f.left > 200 and abs(f.y_at(f.left) - boss.y) > 60),
                      key=lambda f: abs(f.y_at(f.left) - boss.y) + abs((f.left + f.right) // 2 - boss.x))
    result.x = max(other_floor.left, min(other_floor.right, boss.x))
    result.y = other_floor.y_at(result.x)
    result.character.foothold = other_floor.foothold_id
    for broadcast in ('_broadcast_server_monster_move', '_broadcast_server_monster_teleport', '_broadcast_server_monster_stop'):
        setattr(result, broadcast, Mock())
    boss.target_character_id = result.character.character_id
    boss.engaged_character_ids.add(result.character.character_id)
    now = time.monotonic()
    with patch.object(type(result.current_map), 'monster_path_next_edge', return_value=None):
        for tick in range(int(FIGHT_SECONDS / TICK_SECONDS)):
            result._tick_server_monsters(now + tick * TICK_SECONDS)
    return result


class BossChaseTeleportTests(unittest.TestCase):
    def test_a_boss_with_no_path_to_its_player_jumps_at_most_once_per_cooldown(self):
        result = fight_with_no_path_to_the_player()
        jumps = result._broadcast_server_monster_teleport.call_count
        allowed = int(FIGHT_SECONDS / game.FakeFlashSession.BOSS_CHASE_TELEPORT_COOLDOWN_SECONDS) + 1
        self.assertTrue(0 < jumps <= allowed, jumps)


if __name__ == '__main__':
    unittest.main()
