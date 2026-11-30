"""The 木人 rises on the platform of the player 宇智波斑 is fighting, so it can walk up and fight instead of pacing on his ledge."""
import copy
import time
import unittest
from types import SimpleNamespace
from unittest.mock import Mock

import fake_flash_server as game
import test_training_arena as arena_tests

CATALOG = game.GAME_DATA_CATALOG
BATTLEFIELD, MADARA = 115_340_000, 2_100_122      # 须佐能乎战场: he stands on a high ledge, the ground is far below
FIGHT_SECONDS = 40
TICK_SECONDS = 0.05


def madara_on_his_ledge_fighting_a_player_on_the_ground():
    result = arena_tests.arena()
    arena_tests.prepare_ai(result)
    result.active_copy_id = None
    result.copy_instance_id = 0
    result.character.map_id = BATTLEFIELD
    result.current_map = CATALOG.get_map(BATTLEFIELD)
    result.character.level = 170
    madara = copy.deepcopy(next(m for m in result.current_map.monsters if m.template_id == MADARA))
    result.monsters = {madara.object_id: madara}
    for broadcast in ('_broadcast_server_monster_move', '_broadcast_server_monster_teleport', '_broadcast_server_monster_stop',
                      '_send_visible', '_broadcast_scrolling_announcement'):
        setattr(result, broadcast, Mock())
    ground = max((f for f in result.current_map.footholds.values() if f.right - f.left > 150),
                 key=lambda f: f.y_at((f.left + f.right) // 2))
    result.x = (ground.left + ground.right) // 2
    result.y = ground.y_at(result.x)
    result.character.foothold = ground.foothold_id
    return result, madara, ground


class WoodGolemPlatformTests(unittest.TestCase):
    def test_the_golem_rises_on_the_players_platform_not_on_the_ledge_of_the_caster(self):
        result, madara, ground = madara_on_his_ledge_fighting_a_player_on_the_ground()
        result._raise_wood_golem(madara, SimpleNamespace(x=result.x, y=result.y))
        golem = next(m for m in result.monsters.values() if m.template_id == game.WOOD_GOLEM_ID)
        self.assertEqual(golem.foothold, ground.foothold_id)

    def test_the_golem_stays_clear_of_the_ends_of_the_platform(self):
        result, madara, ground = madara_on_his_ledge_fighting_a_player_on_the_ground()
        result._raise_wood_golem(madara, SimpleNamespace(x=ground.left, y=result.y))
        golem = next(m for m in result.monsters.values() if m.template_id == game.WOOD_GOLEM_ID)
        self.assertGreaterEqual(golem.x, ground.left + game.SUMMON_EDGE_MARGIN)

    def test_the_golem_goes_for_the_player_it_stands_beside(self):
        result, madara, ground = madara_on_his_ledge_fighting_a_player_on_the_ground()
        result._raise_wood_golem(madara, SimpleNamespace(x=result.x, y=result.y))
        golem = next(m for m in result.monsters.values() if m.template_id == game.WOOD_GOLEM_ID)
        now = time.monotonic()
        for tick in range(int(FIGHT_SECONDS / TICK_SECONDS)):
            result._tick_server_monsters(now + tick * TICK_SECONDS)
        self.assertEqual(golem.target_character_id, result.character.character_id)


if __name__ == '__main__':
    unittest.main()
