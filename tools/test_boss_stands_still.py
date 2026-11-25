"""A boss stands still at its spawn until a player comes near: no wandering, no teleporting, no running on the spot."""
import copy
import time
import unittest
from unittest.mock import Mock

import fake_flash_server as game
import test_training_arena as arena_tests

CATALOG = game.GAME_DATA_CATALOG
SWORD_WAR_MAP, SWORD_BOSS = 501_000_000, 2_200_006
FIRST_PLAYER_FREE_SECONDS = 30
NEAR_DISTANCE = 600
TICK_SECONDS = 0.05


def alone_with_boss(map_id, template):
    result = arena_tests.arena()
    arena_tests.prepare_ai(result)
    result.active_copy_id = None
    result.copy_instance_id = 0
    result.character.map_id = map_id
    result.current_map = CATALOG.get_map(map_id)
    boss = copy.deepcopy(next(m for m in result.current_map.monsters if m.template_id == template))
    result.monsters = {boss.object_id: boss}
    result.x, result.y, result.character.foothold = -5_000, -5_000, 0     # nobody anywhere near
    for broadcast in ('_broadcast_server_monster_move', '_broadcast_server_monster_teleport', '_broadcast_server_monster_stop'):
        setattr(result, broadcast, Mock())
    now = time.monotonic()
    for tick in range(int(FIRST_PLAYER_FREE_SECONDS / TICK_SECONDS)):
        result._tick_server_monsters(now + tick * TICK_SECONDS)
    return boss, result


class BossSpawnTests(unittest.TestCase):
    def test_every_boss_of_every_map_has_a_platform_to_stand_on_when_one_lies_under_it(self):
        lost = []
        for map_id in CATALOG.map_names:
            game_map = CATALOG.get_map(map_id)
            for monster in game_map.monsters if game_map else ():
                if CATALOG.get_monster_definition(monster.template_id).boss and monster.foothold not in game_map.footholds:
                    if game_map.foothold_below(monster.x, monster.y) is not None:
                        lost.append((map_id, monster.template_id, monster.foothold))
        self.assertEqual(lost, [])

    def test_a_boss_nobody_is_near_neither_moves_nor_teleports(self):
        boss, result = alone_with_boss(SWORD_WAR_MAP, SWORD_BOSS)
        self.assertEqual((result._broadcast_server_monster_teleport.called, result._broadcast_server_monster_move.called), (False, False))


class BossApproachTests(unittest.TestCase):
    def test_a_player_who_comes_near_is_walked_up_to_and_attacked(self):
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
        floor = result.current_map.footholds[boss.foothold]
        result.x = max(floor.left, boss.x - NEAR_DISTANCE)
        result.y = floor.y_at(result.x)
        result.character.foothold = floor.foothold_id
        now = time.monotonic()
        for tick in range(int(FIRST_PLAYER_FREE_SECONDS / TICK_SECONDS)):
            result._tick_server_monsters(now + tick * TICK_SECONDS)
        self.assertEqual((boss.target_character_id, result._broadcast_server_monster_attack.called), (result.character.character_id, True))


if __name__ == '__main__':
    unittest.main()
