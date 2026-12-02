"""白眼: its own page beside the 写轮眼, opened with 柔拳灵符 and filled with 叛忍精魄."""
import contextlib
import io
from pathlib import Path
import random
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
ROUQUAN_TALISMAN, REBEL_NINJA_SPIRIT = 16000057, 15022001
TALISMANS_NEEDED, SPIRITS_NEEDED = 1_000, 10_000
FULL_STATS = {'maxhp': 300_000, 'atk': 200_000, 'def': 100_000, 'damage_reduce': 10,      # the 800万 budget (docs/数值方案2); avd and bsk are per mille
              'damage_reflect': 10, 'avd': 200, 'bsk': 100, 'atkspeed': 300}


class ByakuganTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='byakugan-player-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.store.state.inventory.clear()
        self.sent, self.chat = [], []
        s.send_text = self.sent.append
        s.send_original_packet = lambda *args: None
        s._send_all_stats = lambda *args, **kwargs: None
        s._send_system_chat = self.chat.append
        s.random = random.Random(3)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def request(self, action):
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_byakugan(f'{game.op(game.ClientOpcode.BYAKUGAN_ACTION)}:{game.op(action)}')

    def set_state(self, stage, progress=0):
        self.store.state.progression.stages[game.BYAKUGAN_STATE_KEY] = stage
        self.store.state.progression.stage_progress[game.BYAKUGAN_STATE_KEY] = progress

    def test_the_config_is_one_stage_filled_with_ten_thousand_spirits(self):
        self.assertEqual(self.catalog.cultivation_max_stage(game.BYAKUGAN_CONFIG), 1)
        self.assertEqual(self.catalog.cultivation_progress_requirement(game.BYAKUGAN_CONFIG, 1), SPIRITS_NEEDED)

    def test_a_thousand_talismans_open_the_byakugan(self):
        self.session._add_inventory_item(ROUQUAN_TALISMAN, TALISMANS_NEEDED)
        self.request(game.ByakuganRequest.OPEN)
        self.assertEqual(self.session._byakugan_stage(), game.BYAKUGAN_OPEN_STAGE)

    def test_nine_hundred_ninety_nine_talismans_do_not(self):
        self.session._add_inventory_item(ROUQUAN_TALISMAN, TALISMANS_NEEDED - 1)
        self.request(game.ByakuganRequest.OPEN)
        self.assertEqual(self.session._byakugan_stage(), 0)

    def test_spirits_fill_the_bar(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE)
        self.session._add_inventory_item(REBEL_NINJA_SPIRIT, 50)
        self.request(game.ByakuganRequest.FEED)
        self.assertEqual(self.session._byakugan_progress(), 50)

    def test_only_what_the_bar_still_takes_is_used(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED - 30)
        self.session._add_inventory_item(REBEL_NINJA_SPIRIT, 99)
        self.request(game.ByakuganRequest.FEED)
        self.assertEqual((self.session._byakugan_progress(), self.session._inventory_item_quantity(REBEL_NINJA_SPIRIT)),
                         (SPIRITS_NEEDED, 69))

    def test_feeding_before_opening_does_nothing(self):
        self.session._add_inventory_item(REBEL_NINJA_SPIRIT, 10)
        self.request(game.ByakuganRequest.FEED)
        self.assertEqual(self.session._inventory_item_quantity(REBEL_NINJA_SPIRIT), 10)

    def test_every_request_reports_the_status(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, 7)
        self.request(game.ByakuganRequest.STATUS)
        self.assertEqual(self.sent[-1], f'{game.op(game.ServerOpcode.BYAKUGAN_ACTION)}:0:1:7')

    def test_a_full_bar_grants_the_stated_stats(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        self.assertEqual(self.session._byakugan_attributes(), FULL_STATS)

    def test_the_stats_grow_with_the_bar(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED // 2)
        self.assertEqual(self.session._byakugan_attributes()['maxhp'], FULL_STATS['maxhp'] // 2)

    def test_a_full_byakugan_multiplies_the_fist_bonuses_by_five(self):
        self.store.state.progression.stages['柔拳'] = 3
        self.set_state(game.BYAKUGAN_OPEN_STAGE, 0)
        before = self.session._rouquan_current_attributes(3, '柔拳')
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        after = self.session._rouquan_current_attributes(3, '柔拳')
        self.assertEqual(after, {name: value * 5 for name, value in before.items()})

    def test_eight_trigrams_palm_does_double_damage_only_with_a_full_byakugan(self):
        palm = self.catalog.get_skill_definition(game.EIGHT_TRIGRAMS_PALM_SKILL_ID)
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED - 1)
        before = self.session._byakugan_skill_damage_multiplier(palm)
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        self.assertEqual((before, self.session._byakugan_skill_damage_multiplier(palm)), (1, 2))

    def test_an_opened_byakugan_earns_the_six_paths_descendant_title(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, 0)
        self.assertIn(23, self.session._ranking_title_ids())

    def test_a_closed_byakugan_earns_no_title(self):
        self.assertNotIn(23, self.session._ranking_title_ids())
