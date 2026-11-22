"""High-level monsters leave low-level players alone: no attack on a player under level 70 whose attack is under a tenth of theirs."""
from pathlib import Path
from unittest.mock import Mock, patch
import copy
import random
import socket
import tempfile
import time
import unittest

import fake_flash_server as game
import test_training_arena as arena_tests

WORLD_BOSS_MAP, WORLD_BOSS = 102_030_000, 2_100_001
CATALOG = game.GAME_DATA_CATALOG


def boss_attack(template=WORLD_BOSS):
    return CATALOG.get_monster_definition(template).attack


def tick_near_boss(level, attack, ticks=600):
    """A player of this level and attack stands 200 px from the boss; returns (boss, the session) after the ticks."""
    result = arena_tests.arena()
    arena_tests.prepare_ai(result)
    result.active_copy_id = None
    result.copy_instance_id = 0
    result.character.map_id = WORLD_BOSS_MAP
    result.current_map = CATALOG.get_map(WORLD_BOSS_MAP)
    boss = copy.deepcopy(next(m for m in result.current_map.monsters if m.template_id == WORLD_BOSS))
    result.monsters = {boss.object_id: boss}
    result.character.level = level
    result._current_attack = lambda: attack
    floor = result.current_map.foothold_below(boss.x, boss.y)
    result.x = max(floor.left, min(floor.right, boss.x - 200))
    result.y = floor.y_at(result.x)
    result.character.foothold = floor.foothold_id
    now = time.monotonic()
    for tick in range(ticks):
        result._tick_server_monsters(now + tick * 0.05)
    return boss, result


class SpareRuleTests(unittest.TestCase):
    def test_the_boss_attack_is_big_enough_for_these_tests(self):
        self.assertGreater(boss_attack(), 100)

    def test_a_newcomer_far_below_the_boss_is_never_targeted_or_attacked(self):
        boss, result = tick_near_boss(level=30, attack=boss_attack() // 10 - 1)
        self.assertEqual(boss.target_character_id, 0)
        self.assertFalse(result._broadcast_server_monster_attack.called)

    def test_a_player_whose_attack_reaches_a_tenth_is_fought(self):
        boss, result = tick_near_boss(level=30, attack=-(-boss_attack() // 10))
        self.assertEqual(boss.target_character_id, result.character.character_id)
        self.assertTrue(result._broadcast_server_monster_attack.called)

    def test_a_player_of_level_70_or_more_is_fought_however_weak(self):
        boss, result = tick_near_boss(level=70, attack=1)
        self.assertEqual(boss.target_character_id, result.character.character_id)
        self.assertTrue(result._broadcast_server_monster_attack.called)

    def test_a_player_of_level_69_is_still_spared(self):
        boss, result = tick_near_boss(level=69, attack=1)
        self.assertEqual(boss.target_character_id, 0)


class SparedDamageTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=store)
        self.store = store
        session = self.session
        session.entered_game = True
        session.random = random.Random(1)
        session.sent = []
        session.send_text = session.sent.append
        for name in ('send_original_packet', '_send_stats', '_send_all_stats', '_send_system_chat', '_schedule_combat_save',
                     '_mark_combat', '_send_player_dead_box', '_send_visible'):
            setattr(session, name, Mock())
        session.character.hp = 1_000
        session._current_max_hp = lambda: 1_000
        session._current_damage_reduce = lambda: 0
        session._is_damage_invincible = lambda: False
        session._cap_damage_with_death_protection = lambda damage: damage
        self.monster = game.MonsterState(object_id=5_700_001, template_id=WORLD_BOSS, max_hp=100, hp=100)
        session.monsters = {self.monster.object_id: self.monster}

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def newcomer(self):
        self.session.character.level = 20
        self.session._current_attack = lambda: 5

    def test_a_direct_hit_does_nothing_to_a_spared_player(self):
        self.newcomer()
        self.session._apply_server_monster_damage(self.monster, attack_action=1)
        self.assertEqual((self.session.character.hp, self.session.sent), (1_000, []))

    def test_a_player_of_level_70_still_takes_the_hit(self):
        self.session.character.level = 70
        self.session._current_attack = lambda: 5
        self.session._apply_server_monster_damage(self.monster, attack_action=1)
        self.assertLess(self.session.character.hp, 1_000)

    def test_the_tailed_beast_bomb_skips_a_spared_player_and_hits_the_others(self):
        self.newcomer()
        self.session._take_tail_beast_bomb(self.monster, 50)
        spared_hp = self.session.character.hp
        self.session.character.level = 100
        self.session._take_tail_beast_bomb(self.monster, 50)
        self.assertEqual((spared_hp, self.session.character.hp), (1_000, 500))


if __name__ == '__main__':
    unittest.main()
