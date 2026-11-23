"""仙人模式: unlimited levels (the tenth equals the 须佐之男二阶段), 自然能量, and every class ninjutsu raised to its 仙术."""
from pathlib import Path
from unittest.mock import Mock, patch
import random
import socket
import tempfile
import unittest

import fake_flash_server as game
import sage_mode

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
FIRE_JUTSU, WATER_JUTSU, COMMON_JUTSU = 1_001_001, 2_001_001, 4_009
BENCHMARK = game.FakeFlashSession._cultivation_attributes_from_catalog('XieLunYan', 7)


class SageRulesTests(unittest.TestCase):
    def test_the_benchmark_is_the_susanoo_second_stage(self):
        self.assertEqual(CATALOG.get_cultivation_stage('XieLunYan', 7)['name'], '万花筒写轮眼-须佐之男二阶段')
        self.assertEqual((BENCHMARK['maxhp'], BENCHMARK['atk'], BENCHMARK['def']), (1_000_000, 420_000, 210_000))

    def test_level_ten_gives_exactly_the_benchmark(self):
        self.assertEqual(sage_mode.scaled_attributes(BENCHMARK, 10), BENCHMARK)

    def test_every_level_adds_a_tenth_of_it_and_there_is_no_top(self):
        for level in (1, 5, 10, 11, 50, 100, 400):
            self.assertEqual(sage_mode.scaled_attributes(BENCHMARK, level)['atk'], 420_000 * level // 10, level)
        self.assertGreater(sage_mode.scaled_attributes(BENCHMARK, 401)['atk'], sage_mode.scaled_attributes(BENCHMARK, 400)['atk'])

    def test_only_the_wire_ceiling_stops_the_numbers(self):
        huge = sage_mode.scaled_attributes(BENCHMARK, 10 ** 9)
        self.assertTrue(all(value <= sage_mode.ATTRIBUTE_CEILING for value in huge.values()))

    def test_no_level_no_bonus(self):
        self.assertEqual(sage_mode.scaled_attributes(BENCHMARK, 0), {})

    def test_the_costs_grow_but_stop_at_the_ceiling(self):
        costs = [sage_mode.level_up_cost(level) for level in range(0, 60)]
        self.assertEqual((costs[0], costs[1], costs[2], costs[19], costs[20], costs[59]),
                         (1_000_000, 500_000, 1_000_000, 9_500_000, 10_000_000, 10_000_000))
        self.assertEqual(costs[1:], sorted(costs[1:]))         # opening costs more than the first levels after it
        self.assertLessEqual(max(costs), game.MAX_ZQ)           # always payable with a full essence bar

    def test_the_energy_cap_grows_with_the_level(self):
        self.assertEqual([sage_mode.energy_cap(level) for level in (0, 1, 10, 100)], [100, 110, 200, 1_100])

    def test_the_levels_have_names_and_go_on_being_numbered(self):
        self.assertEqual((sage_mode.level_name(0), sage_mode.level_name(1), sage_mode.level_name(10)), ('未修行', '初窥仙道', '六道仙人之境'))
        self.assertEqual((sage_mode.level_name(11), sage_mode.level_name(25)), ('仙人无极·第1重', '仙人无极·第15重'))

    def test_a_sage_art_hits_three_times_as_hard_at_level_ten_and_more_beyond(self):
        self.assertEqual((sage_mode.art_multiplier(10), sage_mode.art_multiplier(100)), (3.0, 16.5))

    def test_class_ninjutsu_are_the_four_element_ones(self):
        self.assertEqual([sage_mode.is_class_jutsu(i) for i in (1_001_001, 2_001_001, 3_001_001, 4_001_001, 4_009, 9_030, 5_000_001)],
                         [True, True, True, True, False, False, False])


class SageSessionTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        session.random = random.Random(1)
        session.sent, session.notices, session.chat = [], [], []
        session.send_text = session.sent.append
        session._send_character_notice = session.notices.append
        session._send_system_chat = session.chat.append
        for name in ('_send_stats', '_send_all_stats', '_broadcast_rare_event', 'send_original_packet'):
            setattr(session, name, Mock())
        session.character.zq = 50_000_000
        session.store.state.skills.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def request(self, action, *values):
        self.session.handle_sage_mode(':'.join([str(game.op(game.ClientOpcode.SAGE_ACTION)), str(action), *map(str, values)]))

    def reach(self, level, energy=100, active=False):
        progression = self.store.state.progression
        progression.stages[sage_mode.LEVEL_KEY] = level
        progression.stage_progress[sage_mode.ENERGY_KEY] = energy
        progression.stage_progress[sage_mode.ACTIVE_KEY] = int(active)

    def status(self):
        prefix = f'{game.op(game.ServerOpcode.SAGE_ACTION)}:0:'
        return [packet[len(prefix):].split(':') for packet in self.session.sent if packet.startswith(prefix)][-1]

    # --- opening and levelling ---------------------------------------------------------------------------------
    def test_a_million_essence_opens_the_mode_and_a_poor_player_cannot(self):
        self.session.character.zq = 999_999
        self.request(game.SageRequest.LEVEL_UP)
        self.assertEqual((self.session._sage_level(), self.session.character.zq), (0, 999_999))
        self.session.character.zq = 3_000_000
        self.request(game.SageRequest.LEVEL_UP)
        self.assertEqual((self.session._sage_level(), self.session.character.zq), (1, 2_000_000))

    def test_every_level_costs_its_price_and_there_is_always_a_next_one(self):
        for level in (1, 9, 10, 99, 500):
            self.reach(level)
            self.session.character.zq = 20_000_000
            self.request(game.SageRequest.LEVEL_UP)
            self.assertEqual((self.session._sage_level(), self.session.character.zq), (level + 1, 20_000_000 - sage_mode.level_up_cost(level)), level)

    def test_reaching_a_new_level_is_announced_and_the_tens_to_everyone(self):
        self.session.character.zq = 5_000_000
        self.request(game.SageRequest.LEVEL_UP)
        self.assertTrue(any('初窥仙道' in n for n in self.session.notices))
        self.assertTrue(self.session._broadcast_rare_event.called)

    # --- the energy --------------------------------------------------------------------------------------------------
    def test_absorbing_needs_a_level_and_gives_twenty_energy_for_a_hundred_thousand_essence(self):
        self.request(game.SageRequest.ABSORB)
        self.assertEqual(self.session._sage_energy(), 0)
        self.reach(1, energy=0)
        self.request(game.SageRequest.ABSORB)
        self.assertEqual((self.session._sage_energy(), self.session.character.zq), (20, 50_000_000 - 100_000))

    def test_the_energy_never_goes_past_its_cap_and_a_full_one_costs_nothing(self):
        self.reach(1, energy=100)                       # the cap of level one is 110
        self.request(game.SageRequest.ABSORB)
        self.assertEqual(self.session._sage_energy(), 110)
        before = self.session.character.zq
        self.request(game.SageRequest.ABSORB)
        self.assertEqual(self.session.character.zq, before)

    # --- the mode ---------------------------------------------------------------------------------------------------------
    def test_the_mode_needs_a_level_and_ten_energy(self):
        self.request(game.SageRequest.TOGGLE)
        self.assertFalse(self.session._sage_active())
        self.reach(3, energy=9)
        self.request(game.SageRequest.TOGGLE)
        self.assertFalse(self.session._sage_active())
        self.reach(3, energy=10)
        self.request(game.SageRequest.TOGGLE)
        self.assertTrue(self.session._sage_active())
        self.request(game.SageRequest.TOGGLE)
        self.assertFalse(self.session._sage_active())

    def test_the_bonus_applies_only_while_the_mode_is_on_and_at_level_ten_equals_the_susanoo_second_stage(self):
        self.reach(10, active=False)
        self.assertEqual(self.session._sage_attributes(), {})
        self.reach(10, active=True)
        self.assertEqual(self.session._sage_attributes(), BENCHMARK)
        bonuses = self.session._growth_attribute_bonuses()
        self.assertGreaterEqual(bonuses[game.CultivationAttribute.MAX_HP], 1_000_000)

    def test_a_higher_level_is_a_bigger_bonus_without_end(self):
        for level in (20, 100, 1_000):
            self.reach(level, active=True)
            self.assertEqual(self.session._sage_attributes()['atk'], 420_000 * level // 10, level)

    def test_the_mode_burns_one_energy_every_six_seconds_and_ends_at_zero(self):
        self.reach(1, energy=sage_mode.ENTER_MINIMUM)
        self.request(game.SageRequest.TOGGLE)
        start = self.session.sage_next_energy_at
        self.session._tick_sage_mode(start - 0.1)
        self.assertEqual(self.session._sage_energy(), 10)
        for second in range(sage_mode.ENTER_MINIMUM - 1):
            self.session._tick_sage_mode(start + 6 * second)
            self.assertEqual((self.session._sage_energy(), self.session._sage_active()), (9 - second, True))
        self.session._tick_sage_mode(start + 6 * 9)
        self.assertEqual((self.session._sage_energy(), self.session._sage_active()), (0, False))
        self.assertTrue(any('用尽' in n for n in self.session.notices))

    def test_while_off_the_energy_gathers_one_point_every_fifteen_seconds_up_to_the_cap(self):
        self.reach(1, energy=50)
        self.session.sage_next_energy_at = 100.0
        self.session._tick_sage_mode(100.0)
        self.session._tick_sage_mode(100.0)
        self.assertEqual(self.session._sage_energy(), 51)
        self.session._tick_sage_mode(115.0)
        self.assertEqual(self.session._sage_energy(), 52)
        self.reach(1, energy=110)
        self.session._tick_sage_mode(200.0)
        self.assertEqual(self.session._sage_energy(), 110)

    def test_dying_ends_the_mode(self):
        self.reach(5, active=True)
        self.session._is_dead = lambda: True
        self.session._tick_sage_mode(self.session.sage_next_energy_at + 10)
        self.assertFalse(self.session._sage_active())

    def test_a_new_session_never_starts_with_the_mode_on(self):
        self.reach(5, active=True)
        self.session._sage_reset_on_login()
        self.assertFalse(self.session._sage_active())

    # --- the arts ------------------------------------------------------------------------------------------------------------
    def learn(self, *skill_ids):
        for skill_id in skill_ids:
            self.store.state.skills[skill_id] = game.SkillState(skill_id=skill_id)

    def test_every_class_ninjutsu_the_player_knows_can_become_a_sage_art_and_no_other(self):
        self.learn(FIRE_JUTSU, WATER_JUTSU, COMMON_JUTSU)
        self.reach(1)
        self.assertEqual(self.session._sage_arts(), [FIRE_JUTSU, WATER_JUTSU])
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.request(game.SageRequest.ART, WATER_JUTSU)
        self.request(game.SageRequest.ART, COMMON_JUTSU)
        self.request(game.SageRequest.ART, 3_001_001)           # not learned
        self.assertEqual([self.session._sage_is_art(i) for i in (FIRE_JUTSU, WATER_JUTSU, COMMON_JUTSU, 3_001_001)],
                         [True, True, False, False])
        self.assertEqual(self.session.character.zq, 50_000_000 - 2 * sage_mode.ART_COST)

    def test_an_art_is_paid_for_once_and_needs_the_mode_cultivated_first(self):
        self.learn(FIRE_JUTSU)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.assertFalse(self.session._sage_is_art(FIRE_JUTSU))
        self.reach(1)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.assertEqual(self.session.character.zq, 50_000_000 - sage_mode.ART_COST)

    def test_a_sage_art_hits_harder_only_while_the_mode_is_on(self):
        self.learn(FIRE_JUTSU, WATER_JUTSU)
        self.reach(10)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        fire = CATALOG.get_skill_definition(FIRE_JUTSU)
        water = CATALOG.get_skill_definition(WATER_JUTSU)
        self.assertEqual(self.session._sage_art_damage_multiplier(fire), 1.0)
        self.reach(10, active=True)
        self.assertEqual((self.session._sage_art_damage_multiplier(fire), self.session._sage_art_damage_multiplier(water)), (3.0, 1.0))

    def test_the_multiplier_keeps_growing_with_the_level(self):
        self.learn(FIRE_JUTSU)
        self.reach(100)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.reach(100, active=True)
        self.assertEqual(self.session._sage_art_damage_multiplier(CATALOG.get_skill_definition(FIRE_JUTSU)), 16.5)

    def test_the_sage_art_is_named_in_a_notice_at_most_once_a_second(self):
        self.learn(FIRE_JUTSU)
        self.reach(1)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.session.notices.clear()
        self.reach(1, active=True)
        fire = CATALOG.get_skill_definition(FIRE_JUTSU)
        for _ in range(5):
            self.session._sage_art_damage_multiplier(fire)
        self.assertEqual([n for n in self.session.notices if n.startswith('仙术·')], ['仙术·火遁·烈炎斩！'])

    # --- the page's status packet ----------------------------------------------------------------------------------------
    def test_the_status_carries_the_level_energy_costs_bonus_and_every_art(self):
        self.learn(FIRE_JUTSU, WATER_JUTSU)
        self.reach(10, energy=77, active=True)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        (level, level_name, energy, cap, active, next_cost, absorb_cost, absorb_gain, art_cost, multiplier, *rest) = [
            int(v) if v.lstrip('-').isdigit() else v for v in self.status()]
        bonus, count, arts = [int(v) for v in rest[:8]], int(rest[8]), rest[9:]
        self.assertEqual(level_name, '六道仙人之境')
        self.assertEqual((level, energy, cap, active, next_cost, absorb_cost, absorb_gain, art_cost, multiplier),
                         (10, 77, 200, 1, 5_000_000, 100_000, 20, 300_000, 300))
        self.assertEqual((bonus[0], bonus[2], bonus[3]), (1_000_000, 420_000, 210_000))
        self.assertEqual((count, arts), (2, [FIRE_JUTSU, 1, '火遁·烈炎斩', WATER_JUTSU, 0, '水遁·水之刃']))

    def test_every_request_answers_with_the_status(self):
        for action in game.SageRequest:
            self.session.sent.clear()
            self.request(action)
            self.assertEqual(len([p for p in self.session.sent if p.startswith(f'{game.op(game.ServerOpcode.SAGE_ACTION)}:0:')]), 1, action)

    def test_the_client_request_decodes_into_an_action_and_a_skill_id(self):
        import struct
        text = self.session._original_request_text(game.op(game.ClientOpcode.SAGE_ACTION), struct.pack('<Bi', 4, FIRE_JUTSU))
        self.assertEqual(text, f'{game.op(game.ClientOpcode.SAGE_ACTION)}:4:{FIRE_JUTSU}')


if __name__ == '__main__':
    unittest.main()
