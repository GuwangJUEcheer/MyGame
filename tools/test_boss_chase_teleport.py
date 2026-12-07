"""A boss that cannot walk to a player on another platform jumps to them only now and then, not on every step."""
import copy
import time
import unittest
from dataclasses import replace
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


def body_on_a_ledge_with_no_path_to_the_player(chases_across_floors):
    """The 木人 (a plain monster, not a boss) stands on a ledge, the player on the ground, and no path joins them."""
    result = arena_tests.arena()
    arena_tests.prepare_ai(result)
    result.active_copy_id = None
    result.copy_instance_id = 0
    map_id = 115_340_000
    result.character.map_id = map_id
    result.current_map = CATALOG.get_map(map_id)
    result.character.level = 170
    ledge_boss = copy.deepcopy(next(m for m in result.current_map.monsters if m.template_id == 2_100_122))
    result.monsters = {ledge_boss.object_id: ledge_boss}
    for broadcast in ('_broadcast_server_monster_move', '_broadcast_server_monster_teleport', '_broadcast_server_monster_stop',
                      '_send_visible', '_broadcast_scrolling_announcement'):
        setattr(result, broadcast, Mock())
    ground = max((f for f in result.current_map.footholds.values() if f.right - f.left > 150), key=lambda f: f.y_at((f.left + f.right) // 2))
    result.x, result.character.foothold = (ground.left + ground.right) // 2, ground.foothold_id
    result.y = ground.y_at(result.x)
    result._spawn_second_phase_body(game.WOOD_GOLEM_ID, ledge_boss, 0)           # on the ledge: no stand_by
    golem = next(m for m in result.monsters.values() if m.template_id == game.WOOD_GOLEM_ID)
    behaviour = replace(game.CHASER, chases_across_floors=chases_across_floors)
    now = time.monotonic()
    with patch.object(type(result.current_map), 'monster_path_next_edge', return_value=None),             patch.dict(game.BOSS_BEHAVIORS, {game.WOOD_GOLEM_ID: behaviour}):
        for tick in range(int(FIGHT_SECONDS / TICK_SECONDS)):
            result._tick_server_monsters(now + tick * TICK_SECONDS)
    return result, golem


class ChasesAcrossFloorsTests(unittest.TestCase):
    def test_a_body_that_chases_across_floors_jumps_to_a_player_it_cannot_walk_to(self):
        result, golem = body_on_a_ledge_with_no_path_to_the_player(True)
        self.assertEqual((result._broadcast_server_monster_teleport.called, golem.target_character_id),
                         (True, result.character.character_id))

    def test_a_plain_monster_gives_up_on_a_player_it_cannot_walk_to(self):
        result, golem = body_on_a_ledge_with_no_path_to_the_player(False)
        self.assertEqual((result._broadcast_server_monster_teleport.called, golem.target_character_id), (False, 0))


class BossChaseTeleportTests(unittest.TestCase):
    def test_a_boss_with_no_path_to_its_player_jumps_at_most_once_per_cooldown(self):
        result = fight_with_no_path_to_the_player()
        jumps = result._broadcast_server_monster_teleport.call_count
        allowed = int(FIGHT_SECONDS / game.BossBehavior().teleport_cooldown_seconds) + 1
        self.assertTrue(0 < jumps <= allowed, jumps)


if __name__ == '__main__':
    unittest.main()
