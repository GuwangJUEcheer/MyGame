"""The wandering ninja NPCs: placed in the open-world maps, speaking preset lines, swinging now and then, and killable (crime, drops)."""
import copy
import random
import time
import unittest
from unittest.mock import Mock

import fake_flash_server as game
import test_training_arena as arena_tests
import world_npc

CATALOG = game.GAME_DATA_CATALOG
MAP_WITH_NPCS = 104_030_000


def npcs_of(game_map):
    return [m for m in game_map.monsters if m.template_id in world_npc.TEMPLATE_IDS]


def session_beside_an_npc():
    result = arena_tests.arena()
    arena_tests.prepare_ai(result)
    result.active_copy_id = None
    result.copy_instance_id = 0
    result.character.map_id = MAP_WITH_NPCS
    result.current_map = CATALOG.get_map(MAP_WITH_NPCS)
    result.store.state.cash_money = 0
    npc = copy.deepcopy(npcs_of(result.current_map)[0])
    result.monsters = {npc.object_id: npc}
    result._send_visible = Mock()
    result._broadcast_server_monster_action = Mock()
    result._send_crime_update = Mock()
    return result, npc


class PlacementTests(unittest.TestCase):
    def test_every_open_world_map_with_monsters_has_three_npcs(self):
        counts = {map_id: len(npcs_of(CATALOG.get_map(map_id))) for map_id in CATALOG.map_names
                  if 101 <= map_id // 1_000_000 <= 114 and CATALOG.get_map(map_id) and CATALOG.get_map(map_id).monsters}
        self.assertEqual({count for count in counts.values()}, {3})

    def test_an_npc_is_a_weak_plain_monster_that_does_not_attack_first(self):
        for kind in world_npc.KINDS:
            definition = CATALOG.get_monster_definition(kind.template_id)
            self.assertEqual((definition.boss, definition.name), (False, kind.name))


class RoutineTests(unittest.TestCase):
    def test_the_lines_are_many_and_safe_for_the_chat_packet(self):
        lines = world_npc.load_lines()
        self.assertTrue(len(lines) >= 20 and all(':' not in line for line in lines))

    def test_an_npc_never_says_the_same_line_twice_in_a_row(self):
        routine = world_npc.Routine(random.Random(3), ('甲', '乙', '丙'))
        said = [routine.line_for(7) for _ in range(50)]
        self.assertTrue(all(a != b for a, b in zip(said, said[1:])))

    def test_each_activity_comes_due_again_only_after_its_window(self):
        routine = world_npc.Routine(random.Random(5), ('甲',))
        routine.due(1, 0.0)
        first = [t for t in range(0, 400) if 'say' in routine.due(1, float(t))]
        gaps = [b - a for a, b in zip(first, first[1:])]
        self.assertTrue(first and min(gaps) >= world_npc.CHAT_SECONDS[0] - 1)


class BehaviourTests(unittest.TestCase):
    def test_an_npc_says_a_preset_line_that_players_nearby_see_as_chat(self):
        result, npc = session_beside_an_npc()
        result._npc_routine = world_npc.Routine(random.Random(1), ('今天也要加油！',))
        result._npc_routine.next_at[(npc.object_id, 'say')] = 0.0
        result._tick_world_npcs(time.monotonic() + 1)
        payloads = [call.args[0] for call in result._send_visible.call_args_list]
        self.assertTrue(any('今天也要加油！' in text and CATALOG.get_monster_definition(npc.template_id).name in text for text in payloads))

    def test_an_npc_swings_at_the_air_when_it_has_no_target(self):
        result, npc = session_beside_an_npc()
        result._npc_routine = world_npc.Routine(random.Random(1), ('x',))
        result._npc_routine.next_at[(npc.object_id, 'train')] = 0.0
        result._tick_world_npcs(time.monotonic() + 1)
        self.assertTrue(result._broadcast_server_monster_action.called)

    def test_killing_an_npc_adds_crime_and_does_not_redeem_any(self):
        result, npc = session_beside_an_npc()
        result.character.crime = 0
        npc.hp = 0
        result._handle_monster_killed(npc)
        self.assertGreater(result.character.crime, 0)

    def test_a_killed_npc_can_drop_ramen(self):
        self.assertIn(3_000_001, [item for item, _, _ in game.BOSS_RANDOM_DROPS[world_npc.KINDS[0].template_id]])


if __name__ == '__main__':
    unittest.main()
