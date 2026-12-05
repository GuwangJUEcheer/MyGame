"""昼虎 and 夜凯: opened by a 八门 gate, five minutes of cooldown, huge damage; 夜凯 slows what it hits and drains its caster."""
import random
import socket
import tempfile
import time
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
TIGER, NIGHT_GAI = game.DAYTIME_TIGER_SKILL_ID, game.NIGHT_GAI_SKILL_ID


class SecretArtTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='secret-art-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.random = random.Random(1)
        self.sent = []
        s.send_text = self.sent.append
        s._send_stats = lambda *args, **kwargs: None
        s._send_visible = self.sent.append

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def open_gate(self, list_id, gate_id):
        points = self.catalog.get_mai_list(list_id)['mai'][str(gate_id)]['pts']
        self.store.state.progression.stage_progress[f'八门:{list_id}:{gate_id}'] = len(points)

    def requirement_error(self, skill_id):
        return self.session._skill_requirement_error(self.catalog.get_skill_definition(skill_id))

    def test_the_tiger_needs_the_startle_gate_of_the_seal_gates(self):
        self.assertIn('印八门的惊门', self.requirement_error(TIGER))

    def test_the_opened_startle_gate_lets_the_tiger_be_learned(self):
        self.open_gate(3, 6)
        self.assertNotIn('印八门', self.requirement_error(TIGER))

    def test_night_gai_needs_the_death_gate_of_the_immortal_gates_not_the_tigers_gate(self):
        self.open_gate(3, 6)
        self.assertIn('仙八门的死门', self.requirement_error(NIGHT_GAI))

    def test_each_art_has_a_book_that_teaches_it_and_the_book_can_drop(self):
        books = {skill: self.catalog.get_skill_definition(skill).book_item_id for skill in (TIGER, NIGHT_GAI)}
        taught = {skill: self.catalog.get_item_definition(book).skill_id for skill, book in books.items()}
        self.assertEqual((taught, set(books.values()) <= game.AUTO_SELL_PROTECTED_SKILL_BOOKS), ({TIGER: TIGER, NIGHT_GAI: NIGHT_GAI}, True))

    def test_both_reach_the_whole_screen_while_other_range_four_skills_stay_capped(self):
        reach = {skill: self.catalog.get_skill_definition(skill).effect_range(1) for skill in (TIGER, NIGHT_GAI, 4010)}
        self.assertEqual(reach, {TIGER: 1200.0, NIGHT_GAI: 1200.0, 4010: 500.0})

    def test_both_start_at_five_minutes_and_cool_down_two_seconds_faster_per_level(self):
        cooldowns = {level: self.catalog.get_skill_definition(TIGER).cooldown_ms(level) for level in (1, 2, 50)}
        self.assertEqual(cooldowns, {1: 300_000, 2: 298_000, 50: 202_000})

    def test_the_cooldown_floors_are_half_a_second_for_the_tiger_and_ten_for_the_night_gai(self):
        floors = [self.catalog.get_skill_definition(skill).cooldown_ms(level) for skill, level in ((TIGER, 151), (TIGER, 200), (NIGHT_GAI, 146), (NIGHT_GAI, 200))]
        self.assertEqual(floors, [500, 500, 10_000, 10_000])

    def test_the_chakra_essence_cost_is_fixed_at_1000_and_10000(self):
        costs = [(self.catalog.get_skill_definition(skill).zq_cost(1), self.catalog.get_skill_definition(skill).zq_cost(40)) for skill in (TIGER, NIGHT_GAI)]
        self.assertEqual(costs, [(1_000, 1_000), (10_000, 10_000)])

    def test_both_hit_every_monster_they_name_with_a_huge_damage(self):
        tiger, night_gai = (self.catalog.get_skill_definition(skill) for skill in (TIGER, NIGHT_GAI))
        self.assertEqual((tiger.multi_target, tiger.damage_percent(1), night_gai.multi_target, night_gai.damage_percent(1)), (True, 2_500, True, 8_000))

    def test_night_gai_slows_walking_and_attacks_of_a_monster(self):
        monster = SimpleNamespace(skill_statuses={}, object_id=1)
        with patch.object(self.session, '_send_monster_status'):
            self.session._apply_night_gai_debuffs(monster, 1)
        self.assertEqual({kind: payload['value'] for kind, payload in monster.skill_statuses.items()}, {'slow': 60, 'reduce_atk_speed': 100})

    def test_the_state_doubles_other_attacks_but_not_night_gai_itself(self):
        night_gai, tiger = (self.catalog.get_skill_definition(skill) for skill in (NIGHT_GAI, TIGER))
        self.session.night_gai_until = time.monotonic() + 10
        self.assertEqual((self.session._night_gai_damage_multiplier(tiger), self.session._night_gai_damage_multiplier(night_gai)), (2, 1))

    def test_the_drain_takes_three_percent_a_second_and_never_the_last_point(self):
        self.session.night_gai_until = time.monotonic() + 10
        self.session.night_gai_next_drain_at = 0
        maximum = self.session._current_max_hp()
        self.session.character.hp = maximum
        self.session._tick_night_gai(time.monotonic())
        taken = maximum - self.session.character.hp
        self.session.character.hp = 1
        self.session.night_gai_next_drain_at = 0
        self.session._tick_night_gai(time.monotonic())
        self.assertEqual((taken, self.session.character.hp), (round(maximum * 0.03), 1))


if __name__ == '__main__':
    unittest.main()
