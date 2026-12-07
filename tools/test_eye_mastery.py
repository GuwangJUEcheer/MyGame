"""三大瞳术掌握: the 15th stage of the 写轮眼, the rules and the server around them."""
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import eye_mastery
import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
REBEL_SPIRIT, MONKEY_SPIRIT = 15_022_001, 15_022_002
BAR = 3_000                      # the mastery bar (it was 100,000 before the 800万 budget)


class RuleTests(unittest.TestCase):
    def test_a_spirit_adds_its_grade_of_attack_defence_and_life(self):
        self.assertEqual([eye_mastery.grade_bonus(grade) for grade in (1, 2)],
                         [{"atk": 2, "def": 1, "maxhp": 5}, {"atk": 3, "def": 2, "maxhp": 10}])

    def test_only_the_fourteen_spirits_have_a_grade(self):
        self.assertEqual([eye_mastery.spirit_grade(item) for item in (15_021_999, REBEL_SPIRIT, 15_022_014, 15_022_015)], [0, 1, 14, 0])

    def test_eating_adds_up_the_bonus_of_every_spirit(self):
        progress: dict[str, int] = {}
        eye_mastery.eat(progress, REBEL_SPIRIT, 3)
        eye_mastery.eat(progress, MONKEY_SPIRIT, 2)
        self.assertEqual(eye_mastery.eaten_bonus(progress), {"atk": 12, "def": 7, "maxhp": 35})

    def test_free_spirits_add_evasion_and_critical_by_grade_points_up_to_a_ceiling(self):
        progress: dict[str, int] = {}
        eye_mastery.eat(progress, MONKEY_SPIRIT, 700)        # grade 2: 1,400 grade points
        self.assertEqual(eye_mastery.free_extras(progress), {"avd": 2, "bsk": 1})
        eye_mastery.eat(progress, 15_022_014, 100_000)       # grade 14: far past both ceilings
        self.assertEqual(eye_mastery.free_extras(progress), {"avd": eye_mastery.FREE_EVASION_MAX, "bsk": eye_mastery.FREE_CRITICAL_MAX})

    def test_the_limit_is_raised_only_by_eating_at_it(self):
        progress: dict[str, int] = {}
        eye_mastery.eat(progress, REBEL_SPIRIT, eye_mastery.FREE_LIMIT_STEP)
        at_the_limit = (progress[eye_mastery.EATEN_KEY], eye_mastery.limit_of(progress))
        eye_mastery.eat(progress, REBEL_SPIRIT, 1)
        self.assertEqual((at_the_limit, eye_mastery.limit_of(progress)),
                         ((10_000, 10_000), 20_000))

    def test_the_filling_bar_gives_its_share_of_evasion_and_critical(self):
        self.assertEqual(eye_mastery.full_bar_extras(BAR // 2, BAR), {"avd": eye_mastery.FULL_EVASION // 2, "bsk": eye_mastery.FULL_CRITICAL // 2})

    def test_the_bars_run_to_100000_where_this_system_can_give_no_more(self):
        self.assertEqual([eye_mastery.on_bar(0, eye_mastery.EVASION_MAX), eye_mastery.on_bar(eye_mastery.EVASION_MAX // 2, eye_mastery.EVASION_MAX),
                          eye_mastery.on_bar(eye_mastery.CRITICAL_MAX, eye_mastery.CRITICAL_MAX)], [0, 50_000, 100_000])


class ServerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='eye-mastery-')
        root = Path(self.temp.name)
        accounts = game.AccountService(root / 'accounts.json', root / 'characters', root / 'absent-legacy.json')
        hub = game.MultiplayerHub(accounts)
        record = accounts.create_character(accounts.account_by_id(accounts.register('eyemasteryuser', 'test-only-password')['id']), 'eye')
        connection, _ = socket.socketpair()
        self.session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=game.SinglePlayerStore(root / 'p.json'), hub=hub)
        self.session._bind_character(record)
        self.session.entered_game = True
        for method in ('send_text', 'send_original_packet', '_send_inventory_clear', '_send_inventory_update', '_send_all_stats'):
            setattr(self.session, method, Mock())
        hub.enter_world(self.session)
        self.progress = self.session.store.state.progression.stage_progress
        self.session.store.state.progression.stages['写轮眼'] = eye_mastery.STAGE

    def tearDown(self):
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.session.conn.close()
        self.session.store.flush_background_writes()
        self.temp.cleanup()

    def spirits(self, item_id, quantity):
        item, _ = self.session._add_inventory_item(item_id, quantity)
        return item.slot

    def test_the_stage_exists_and_its_bar_takes_three_thousand_spirits(self):
        self.assertEqual((CATALOG.cultivation_max_stage('XieLunYan'), CATALOG.cultivation_progress_requirement('XieLunYan', eye_mastery.STAGE)), (15, BAR))

    def test_the_new_stage_starts_at_jing_yan_full_and_ends_at_the_full_budget(self):
        full_jing_yan = CATALOG.get_cultivation_stage('XieLunYan', 14)['attrs']['2']['value']
        self.progress['写轮眼'] = 0
        start = self.session._xielunyan_current_attributes(eye_mastery.STAGE)['atk']
        self.progress['写轮眼'] = BAR
        end = self.session._xielunyan_current_attributes(eye_mastery.STAGE)
        self.assertEqual((start, end['atk'], end['avd'], end['bsk']), (full_jing_yan, 1_000_000, eye_mastery.FULL_EVASION, eye_mastery.FULL_CRITICAL))

    def test_a_spirit_fills_the_bar_before_the_bar_is_full(self):
        self.progress['写轮眼'] = 0
        slot = self.spirits(REBEL_SPIRIT, 5)
        self.session._use_xielunyan_progress_item(slot, REBEL_SPIRIT, 5)
        self.assertEqual((self.progress['写轮眼'], self.progress.get(eye_mastery.EATEN_KEY, 0)), (5, 0))

    def test_once_the_bar_is_full_a_spirit_adds_its_bonus_and_is_used_up(self):
        self.progress['写轮眼'] = BAR
        slot = self.spirits(MONKEY_SPIRIT, 4)
        self.session._use_xielunyan_progress_item(slot, MONKEY_SPIRIT, 4)
        bonus = {name: value for name, value in self.session._xielunyan_current_attributes(eye_mastery.STAGE).items() if name in ('atk', 'def', 'maxhp')}
        ten_times = {name: CATALOG.get_cultivation_stage('XieLunYan', 15)['attrs'][key]['value']
                     for key, name in (('2', 'atk'), ('3', 'def'), ('0', 'maxhp'))}
        self.assertEqual(({name: bonus[name] - ten_times[name] for name in bonus}, slot in self.session.store.state.inventory),
                         ({'atk': 12, 'def': 8, 'maxhp': 40}, False))

    def test_the_state_the_window_gets_is_scaled_to_the_bars_of_100000(self):
        self.progress['写轮眼'] = BAR
        self.session._send_eye_mastery_state()
        sent = self.session.send_text.call_args[0][0].split(':')
        evasion, critical = int(sent[2]), int(sent[3])
        self.assertEqual((evasion, critical), (eye_mastery.on_bar(eye_mastery.FULL_EVASION, eye_mastery.EVASION_MAX), eye_mastery.on_bar(eye_mastery.FULL_CRITICAL, eye_mastery.CRITICAL_MAX)))

    def test_eating_past_the_full_bar_raises_the_evasion_and_critical_of_the_eye(self):
        self.progress['写轮眼'] = BAR
        before = self.session._xielunyan_current_attributes(eye_mastery.STAGE)
        slot = self.spirits(MONKEY_SPIRIT, 700)
        self.session._use_xielunyan_progress_item(slot, MONKEY_SPIRIT, 700)
        after = self.session._xielunyan_current_attributes(eye_mastery.STAGE)
        self.assertEqual((after['avd'] - before['avd'], after['bsk'] - before['bsk']), (2, 1))

    def test_the_look_other_players_see_stays_at_jing_yan(self):
        self.assertEqual(self.session._display_xielunyan_stage(), 14)


if __name__ == '__main__':
    unittest.main()
