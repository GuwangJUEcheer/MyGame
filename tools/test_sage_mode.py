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
FIRE_JUTSU, FIRE_JUTSU_2, WATER_JUTSU, WIND_JUTSU, COMMON_JUTSU = 1_001_001, 1_001_002, 2_001_001, 4_001_001, 4_009
FIRE_JOB, WIND_JOB = 100, 400
BENCHMARK = sage_mode.BENCHMARK


class SageRulesTests(unittest.TestCase):
    def test_the_benchmark_is_the_fixed_part_of_the_sage_budget(self):
        self.assertEqual(CATALOG.get_cultivation_stage('XieLunYan', 7)['name'], '万花筒写轮眼-须佐之男二阶段')
        self.assertEqual((BENCHMARK['maxhp'], BENCHMARK['atk'], BENCHMARK['def']), (1_000_000, 20_000, 62_500))      # the fixed part on the 800万 budget; the +5% of the rest makes up the 40万 / 25万
        self.assertEqual(game.FakeFlashSession._cultivation_attributes_from_catalog('XieLunYan', 7)['atk'], 153_035)      # the stage on the 800万 budget curve; the sage benchmark is its own constant

    def test_opening_the_mode_gives_exactly_the_benchmark(self):
        self.assertEqual(sage_mode.attributes(BENCHMARK, 0), BENCHMARK)

    def test_each_of_the_first_thousand_refines_adds_100_attack_defence_evasion_and_1_critical(self):
        for refines in (1, 10, 1_000):
            bonus = sage_mode.attributes(BENCHMARK, refines)
            self.assertEqual([bonus[k] - BENCHMARK.get(k, 0) for k in ('atk', 'def', 'avd', 'bsk')],
                             [100 * refines, 100 * refines, 100 * refines, refines], refines)
            self.assertEqual(bonus['maxhp'], BENCHMARK['maxhp'])

    def test_past_the_free_refines_each_one_adds_less_but_the_bonus_never_stops_growing(self):
        attack = [sage_mode.attributes(BENCHMARK, refines)['atk'] for refines in (1_000, 2_000, 11_000, 101_000)]
        steps = [(b - a) / n for a, b, n in zip(attack, attack[1:], (1_000, 9_000, 90_000))]
        self.assertEqual((attack == sorted(set(attack)), steps == sorted(steps, reverse=True), steps[0] < 100), (True, True, True))

    def test_only_the_wire_ceiling_stops_the_numbers(self):
        huge = sage_mode.attributes(BENCHMARK, 10 ** 12)
        self.assertTrue(all(value <= sage_mode.ATTRIBUTE_CEILING for value in huge.values()))

    def test_opening_costs_a_million_and_each_refine_a_hundred_thousand(self):
        self.assertEqual((sage_mode.next_cost(False), sage_mode.next_cost(True)), (1_000_000, 100_000))

    def test_the_layer_is_one_once_opened_and_one_more_for_every_ten_refines(self):
        self.assertEqual([sage_mode.layer(False, 50), sage_mode.layer(True, 0), sage_mode.layer(True, 9), sage_mode.layer(True, 10),
                          sage_mode.layer(True, 95)], [0, 1, 1, 2, 10])

    def test_the_energy_cap_grows_with_the_level(self):
        self.assertEqual([sage_mode.energy_cap(level) for level in (0, 1, 10, 100)], [100, 110, 200, 1_100])

    def test_the_levels_have_names_and_go_on_being_numbered(self):
        self.assertEqual((sage_mode.level_name(0), sage_mode.level_name(1), sage_mode.level_name(10)), ('未修行', '初窥仙道', '六道仙人之境'))
        self.assertEqual((sage_mode.level_name(11), sage_mode.level_name(25)), ('仙人无极·第1重', '仙人无极·第15重'))

    def test_a_sage_art_hits_three_times_as_hard_at_layer_ten_and_more_beyond(self):
        self.assertEqual((sage_mode.art_multiplier(10), sage_mode.art_multiplier(100)), (3.0, 16.5))

    def test_only_the_jutsu_of_the_players_own_job_count(self):
        ids = (FIRE_JUTSU, WATER_JUTSU, 3_001_001, WIND_JUTSU, COMMON_JUTSU, 9_030, 5_000_001)
        self.assertEqual([sage_mode.is_class_jutsu(i, FIRE_JOB) for i in ids], [True, False, False, False, False, False, False])
        self.assertEqual([sage_mode.is_class_jutsu(i, WIND_JOB) for i in ids], [False, False, False, True, False, False, False])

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
        session.character.job = FIRE_JOB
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

    def reach(self, level, energy=100, active=False, refines=None):
        """Put the player at this layer (0 = not opened) with its natural number of refines unless given."""
        progression = self.store.state.progression
        progression.stages[sage_mode.LEVEL_KEY] = int(level > 0)
        progression.stage_progress[sage_mode.REFINE_KEY] = max(0, level - 1) * 10 if refines is None else refines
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

    def test_every_hundred_thousand_essence_is_one_refine(self):
        self.reach(1, refines=0)
        self.session.character.zq = 350_000
        for _ in range(4):
            self.request(game.SageRequest.LEVEL_UP)
        self.assertEqual((self.session._sage_refines(), self.session.character.zq), (3, 50_000))

    def test_ten_refines_make_a_new_layer_and_the_layers_do_not_end(self):
        self.reach(500, refines=4_999)
        self.session.character.zq = 100_000
        self.request(game.SageRequest.LEVEL_UP)
        self.assertEqual(self.session._sage_level(), 501)

    def test_opening_and_every_tenth_layer_is_announced_to_everyone(self):
        self.session.character.zq = 5_000_000
        self.request(game.SageRequest.LEVEL_UP)
        self.assertTrue(any('须佐' in n for n in self.session.notices))
        self.assertEqual(self.session._broadcast_rare_event.call_count, 1)
        self.request(game.SageRequest.LEVEL_UP)
        self.assertEqual(self.session._broadcast_rare_event.call_count, 1)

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

    def stats(self):
        session = self.session
        return [session._unscaled_current_attack(), session._unscaled_current_defence(),
                session._unscaled_current_critical(), session._unscaled_current_evasion()]

    def test_the_mode_makes_attack_defence_critical_and_evasion_five_per_cent_more(self):
        base = {attribute: 1_000 for attribute in game.CultivationAttribute}
        self.session._base_attribute_bonuses = Mock(return_value=base)
        self.reach(1, refines=0, active=False)
        self.assertEqual(self.stats(), [1_000] * 4)
        self.reach(1, refines=0, active=True)
        flat = [BENCHMARK['atk'], BENCHMARK['def'], 0, 0]
        self.assertEqual(self.stats(), [round(1.05 * (1_000 + extra)) for extra in flat])      # 5% more, no longer four times

    def test_turning_the_mode_on_shows_its_icon_and_turning_it_off_takes_it_away(self):
        self.reach(3, energy=50)
        self.request(game.SageRequest.TOGGLE)
        gave = [p for p in self.session.sent if p.startswith(f'{game.op(game.ServerOpcode.GIVE_BUFF)}:')]
        self.assertEqual((len(gave), gave[0].split(':')[1].split('&')[:3:2]), (1, ['28', str(sage_mode.BUFF_SKILL_ID)]))
        self.request(game.SageRequest.TOGGLE)
        self.assertIn(f'{game.op(game.ServerOpcode.CANCEL_BUFF)}:28', self.session.sent)
        self.assertNotIn(28, self.store.state.active_skill_buffs)

    def test_turning_the_mode_on_ends_the_curse_seals_and_they_cannot_be_cast_meanwhile(self):
        self.reach(3, energy=50)
        for index, seal in enumerate(sage_mode.CURSE_SEAL_SKILL_IDS):
            self.store.state.active_skill_buffs[14 + index] = {'skill_id': seal, 'expires_at': 10 ** 15}
        self.request(game.SageRequest.TOGGLE)
        self.assertEqual(self.store.state.active_skill_buffs.keys() & {14, 15}, set())
        for seal in sage_mode.CURSE_SEAL_SKILL_IDS:
            cast = self.session._cast_self_skill_buff('', Mock(), CATALOG.get_skill_definition(seal))
            self.assertFalse(cast, seal)

    def test_a_new_session_forgets_the_icon_of_a_mode_that_is_no_longer_on(self):
        self.reach(3, energy=50)
        self.request(game.SageRequest.TOGGLE)
        self.session._sage_reset_on_login()
        self.assertEqual((self.session._sage_active(), 28 in self.store.state.active_skill_buffs), (False, False))

    def test_the_bonus_applies_only_while_the_mode_is_on_and_when_opened_equals_the_susanoo_second_stage(self):
        self.reach(1, refines=0, active=False)
        self.assertEqual(self.session._sage_attributes(), {})
        self.reach(1, refines=0, active=True)
        self.assertEqual(self.session._sage_attributes(), BENCHMARK)
        self.assertGreaterEqual(self.session._growth_attribute_bonuses()[game.CultivationAttribute.MAX_HP], 1_000_000)

    def test_the_refines_raise_the_bonus_without_end(self):
        for refines in (10, 1_000, 100_000):
            self.reach(1, refines=refines, active=True)
            self.assertEqual(self.session._sage_attributes()['atk'], sage_mode.attributes(BENCHMARK, refines)['atk'], refines)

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

    def test_every_class_ninjutsu_of_the_players_job_can_become_a_sage_art_and_no_other(self):
        self.learn(FIRE_JUTSU, FIRE_JUTSU_2, WATER_JUTSU, WIND_JUTSU, COMMON_JUTSU)
        self.reach(1)
        self.assertEqual(self.session._sage_arts(), [FIRE_JUTSU, FIRE_JUTSU_2])
        for skill_id in (FIRE_JUTSU, FIRE_JUTSU_2, WATER_JUTSU, WIND_JUTSU, COMMON_JUTSU, 3_001_001):
            self.request(game.SageRequest.ART, skill_id)
        self.assertEqual([self.session._sage_is_art(i) for i in (FIRE_JUTSU, FIRE_JUTSU_2, WATER_JUTSU, WIND_JUTSU, COMMON_JUTSU)],
                         [True, True, False, False, False])
        self.assertEqual(self.session.character.zq, 50_000_000 - 2 * sage_mode.ART_COST)

    def test_a_wind_job_is_offered_its_wind_jutsu_not_fire(self):
        self.session.character.job = WIND_JOB
        self.learn(FIRE_JUTSU, WIND_JUTSU, 4_001_002)
        self.assertEqual(self.session._sage_arts(), [WIND_JUTSU, 4_001_002])

    def test_an_art_is_paid_for_once_and_needs_the_mode_cultivated_first(self):
        self.learn(FIRE_JUTSU)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.assertFalse(self.session._sage_is_art(FIRE_JUTSU))
        self.reach(1)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        self.assertEqual(self.session.character.zq, 50_000_000 - sage_mode.ART_COST)

    def test_a_sage_art_hits_harder_only_while_the_mode_is_on(self):
        self.learn(FIRE_JUTSU, FIRE_JUTSU_2)
        self.reach(10)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        fire = CATALOG.get_skill_definition(FIRE_JUTSU)
        water = CATALOG.get_skill_definition(WATER_JUTSU)   # not his job's: never a sage art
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
        self.learn(FIRE_JUTSU, FIRE_JUTSU_2)
        self.reach(10, energy=77, active=True)
        self.request(game.SageRequest.ART, FIRE_JUTSU)
        (level, level_name, refines, energy, cap, active, next_cost, absorb_cost, absorb_gain, art_cost, multiplier, *rest) = [
            int(v) if v.lstrip('-').isdigit() else v for v in self.status()]
        bonus, count, arts = [int(v) for v in rest[:8]], int(rest[8]), rest[9:]
        self.assertEqual((level_name, refines), ('六道仙人之境', 90))
        self.assertEqual((level, energy, cap, active, next_cost, absorb_cost, absorb_gain, art_cost, multiplier),
                         (10, 77, 200, 1, 100_000, 100_000, 20, 300_000, 300))
        self.assertEqual((bonus[0], bonus[2], bonus[3]), (1_000_000, 20_000 + 9_000, 62_500 + 9_000))
        self.assertEqual((count, arts), (2, [FIRE_JUTSU, 1, '火遁·烈炎斩', FIRE_JUTSU_2, 0, '火遁·凤仙花之术']))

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
