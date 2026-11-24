"""木叶大战 system robots: they join when the battle opens, fight robots of the other team, are fought by real players, stand up again."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch
import random
import socket
import tempfile
import threading
import time
import unittest

import fake_flash_server as game
import muye_battle_bot as bot

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
MAP = CATALOG.get_map(bot.BATTLE_MAP_ID)
FLOOR = MAP.footholds[1]                       # the long ground of the battle map


class Hub:
    def __init__(self):
        self.sessions = []
        self.lock = threading.RLock()
        self.muye_battle_started_at = 0.0
        self.bounties = {}

    def muye_battle_sessions(self):
        return [s for s in self.sessions if s.entered_game and s.muye_battle_team in (1, 2)]

    def visible_peers(self, session):
        return [p for p in self.sessions if p is not session and p.entered_game]

    def broadcast_visible(self, source, payload):
        pass

    def session_for_character(self, character_id):
        return next((s for s in self.sessions if s.character.character_id == character_id), None)


class BotTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.hub = Hub()
        self.stores, self.socks = [], []
        self.window_open = True

    def tearDown(self):
        for store in self.stores:
            store.flush_background_writes()
        for session in self.hub.sessions:
            session._outbound_stop.set()
            session._outbound_queue.put(None)
        for sock in self.socks:
            sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def player(self, character_id, team, x, simulated=True, hp=1_000_000, attack=50_000, foothold=1):
        sock = socket.socket()
        sock.bind(('127.0.0.1', 0))
        self.socks.append(sock)
        store = game.SinglePlayerStore(Path(self.temp.name) / f'{character_id}.json')
        self.stores.append(store)
        s = game.FakeFlashSession(sock, ('127.0.0.1', 0), '127.0.0.1', store=store)
        s.hub = self.hub
        s.entered_game = True
        s.server_simulated = simulated
        s.character.character_id = character_id
        s.character.name = f'robot{character_id}'
        s.character.level = 100
        s.character.map_id = bot.BATTLE_MAP_ID
        s.character.foothold = foothold
        s.line_id = 3
        s.current_map = MAP
        s.muye_battle_team = team
        s.x, s.y = x, FLOOR.y_at(x)
        s.copy_instance_id = 0
        s.random = random.Random(character_id)
        s.character.hp = hp
        s._current_max_hp = lambda hp=hp: hp
        s._current_attack = lambda attack=attack: attack
        s._current_defence = lambda: 100
        s._schedule_combat_save = Mock()
        for name in ('send_text', 'send_original_packet', '_send_stats', '_send_player_dead_box', '_release_global_battle_items'):
            setattr(s, name, Mock())
        s._activity_window_state = lambda config: (self.window_open, 100)
        self.hub.sessions.append(s)
        return s

    def brain(self, session):
        actor = SimpleNamespace(
            session=session, server=game, hub=self.hub, random=random.Random(1),
            _walk_toward=Mock(return_value=True), _broadcast_action=Mock(), _ground_session_position=Mock(),
        )
        return bot.MuyeBattleBrain(actor)

    # --- who it fights ---------------------------------------------------------------------------------------------
    def test_its_enemies_are_the_living_robots_of_the_other_team_never_real_players_or_its_own_side(self):
        me = self.player(1, 1, 500)
        enemy = self.player(2, 2, 600)
        self.player(3, 1, 700)                                   # a friend
        self.player(4, 2, 800, simulated=False)                  # a real player of the other team
        dead = self.player(5, 2, 900)
        dead.character.hp = 0
        self.assertEqual(self.brain(me).enemies(), [enemy])

    # --- the window ----------------------------------------------------------------------------------------------------
    def test_it_joins_once_the_window_opens_and_not_again_for_a_few_seconds(self):
        me = self.player(1, 0, 500)
        me._enter_muye_battle = Mock()
        brain = self.brain(me)
        brain.tick(100.0)
        brain.tick(101.0)
        self.assertEqual(me._enter_muye_battle.call_count, 1)
        brain.tick(100.0 + bot.JOIN_RETRY_SECONDS + 0.1)
        self.assertEqual(me._enter_muye_battle.call_count, 2)

    def test_it_leaves_the_battle_when_the_window_closes_and_does_nothing_when_it_is_not_in_it(self):
        me = self.player(1, 1, 500)
        me._leave_muye_battle = Mock()
        self.window_open = False
        self.brain(me).tick(100.0)
        me._leave_muye_battle.assert_called_once()
        idle = self.player(2, 0, 500)
        idle._leave_muye_battle = Mock()
        self.brain(idle).tick(100.0)
        idle._leave_muye_battle.assert_not_called()

    # --- fighting --------------------------------------------------------------------------------------------------------
    def test_a_swing_costs_the_enemy_a_tenth_of_its_life_however_weak_the_robot_is(self):
        me, enemy = self.player(1, 1, 500, attack=50), self.player(2, 2, 560, hp=1_000_000)
        self.brain(me)._attack(enemy, time.monotonic())
        lost = 1_000_000 - enemy.character.hp
        self.assertTrue(90_000 <= lost <= 400_000, lost)           # a tenth, or more when it is a critical hit

    def test_the_robots_own_attack_is_back_after_the_swing_and_a_strong_one_is_not_weakened(self):
        me, enemy = self.player(1, 1, 500, attack=50), self.player(2, 2, 560, hp=1_000)
        self.brain(me)._attack(enemy, time.monotonic())
        self.assertEqual(me._current_attack(), 50)
        strong = self.player(3, 1, 500, attack=10_000_000)
        victim = self.player(4, 2, 560, hp=1_000)
        self.assertEqual(self.brain(strong)._swing_strength(victim, 10_000_000), 10_000_000)

    def test_a_killing_swing_is_a_kill_for_the_scoreboard(self):
        me, enemy = self.player(1, 1, 500), self.player(2, 2, 560, hp=1)
        self.brain(me)._attack(enemy, time.monotonic())
        self.assertEqual((enemy.character.hp, me.muye_battle_kills, me.muye_battle_points, me.muye_battle_combo), (0, 1, 1, 1))

    def test_it_walks_up_to_an_enemy_on_its_floor_and_swings_only_in_range(self):
        me, enemy = self.player(1, 1, 500), self.player(2, 2, 1_200)
        brain = self.brain(me)
        brain._attack = Mock()
        brain.tick(100.0)
        brain._attack.assert_not_called()
        brain.actor._walk_toward.assert_called()
        enemy.x = me.x + 100
        brain.tick(100.5)
        brain._attack.assert_called_once()
        brain.tick(100.6)                                   # too soon for the next swing
        brain._attack.assert_called_once()

    def test_with_no_enemy_on_its_floor_it_waits_and_then_crosses_to_the_floor_of_the_nearest_enemy(self):
        upper = next(f for f in MAP.footholds.values() if f.x1 != f.x2 and f.foothold_id != 1 and f.right - f.left > 300)
        me = self.player(1, 1, 500)
        enemy = self.player(2, 2, (upper.left + upper.right) // 2, foothold=upper.foothold_id)
        enemy.y = upper.y_at(enemy.x)
        brain = self.brain(me)
        brain.tick(100.0)
        self.assertEqual(me.character.foothold, 1)
        brain.tick(100.0 + bot.DASH_AFTER_SECONDS + 0.1)
        self.assertEqual(me.character.foothold, upper.foothold_id)
        self.assertLess(abs(me.x - enemy.x), 400)

    # --- being fought, dying ------------------------------------------------------------------------------------------
    def test_the_robots_settle_the_hits_a_real_player_lands_on_them(self):
        me = self.player(1, 1, 500)
        me._settle_due_pvp_hits = Mock()
        self.brain(me).tick(100.0)
        me._settle_due_pvp_hits.assert_called_once_with(100.0)

    def test_a_fallen_robot_stands_up_at_its_spawn_after_four_seconds_with_full_life(self):
        me = self.player(1, 1, 500, hp=777)
        me.character.hp = 0
        me._warp_to_map = Mock()
        brain = self.brain(me)
        brain.tick(100.0)
        me._warp_to_map.assert_not_called()
        brain.tick(100.0 + bot.REVIVE_SECONDS + 0.1)
        me._warp_to_map.assert_called_once_with(bot.BATTLE_MAP_ID, bot.TEAM_SPAWN_PORTAL[1])
        self.assertEqual(me.character.hp, 777)

    def test_the_teams_spawn_where_real_players_do(self):
        self.assertEqual(bot.TEAM_SPAWN_PORTAL, {1: '3', 2: '0'})
        self.assertEqual(bot.BATTLE_MAP_ID, 507_000_000)


if __name__ == '__main__':
    unittest.main()
