"""结印 training: the result code tells the client's auto-upgrade to keep going until a stage is really gained."""
from pathlib import Path
import contextlib
import io
import random
import socket
import tempfile
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
ESSENCE_PER_ROLL = 1_000        # every stage costs this much essence per roll
REQUIRED_STAGE_1 = 600


class JieYinTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='jie-yin-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.random = random.Random(5)
        s.sent = []
        s.send_text = s.sent.append
        s._send_stats = Mock()
        s._send_all_stats = Mock()
        s._send_system_chat = Mock()
        s._apply_cultivation_attribute_delta = Mock()
        self.store.state.progression.stages['结印'] = 1
        self.store.state.progression.stage_progress['结印'] = 0

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def request(self, action):
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_jie_yin(f'{game.op(game.ClientOpcode.JIE_YIN)}:{action}')

    def result_packets(self):
        prefix = f'{game.op(game.ServerOpcode.JIE_YIN)}:{game.op(game.CultivationResponseAction.RESULT)}:'
        return [packet[len(prefix):] for packet in self.session.sent if packet.startswith(prefix)]

    def stage(self):
        return self.store.state.progression.stages['结印']

    def test_a_roll_that_does_not_advance_the_stage_reports_progress_so_the_auto_upgrade_keeps_going(self):
        self.session.character.zq = 5_000
        self.request(0)
        code, gained = self.result_packets()[0].split(':')
        self.assertEqual((code, 1 <= int(gained) <= 10, self.stage()), ('0', True, 1))

    def test_the_roll_that_completes_the_stage_reports_a_stage_up(self):
        self.session.character.zq = 5_000
        self.store.state.progression.stage_progress['结印'] = REQUIRED_STAGE_1 - 1
        self.request(0)
        self.assertEqual((self.result_packets()[0].split(':')[0], self.stage(), self.store.state.progression.stage_progress['结印']),
                         ('1', 2, 0))

    def test_each_roll_spends_the_stage_essence(self):
        self.session.character.zq = 5_000
        self.request(0)
        self.assertEqual(self.session.character.zq, 5_000 - ESSENCE_PER_ROLL)

    def test_without_enough_essence_nothing_happens(self):
        self.session.character.zq = ESSENCE_PER_ROLL - 1
        self.request(0)
        self.assertEqual((self.result_packets(), self.session.character.zq, self.stage()), ([], ESSENCE_PER_ROLL - 1, 1))

    def test_spend_all_uses_every_roll_the_essence_pays_for_and_can_cross_stages(self):
        self.session.character.zq = 2_000_000
        self.request(1)
        self.assertEqual((self.stage() > 1, self.session.character.zq < ESSENCE_PER_ROLL, len(self.result_packets())), (True, True, 1))

    def test_spend_all_reports_a_stage_up_only_if_one_happened(self):
        self.session.character.zq = 3 * ESSENCE_PER_ROLL
        self.request(1)
        self.assertEqual((self.result_packets()[0].split(':')[0], self.stage()), ('0', 1))

    def test_the_last_stage_trains_no_further(self):
        self.store.state.progression.stages['结印'] = 12
        self.session.character.zq = 5_000
        self.request(0)
        self.assertEqual((self.result_packets(), self.session.character.zq), ([], 5_000))


if __name__ == '__main__':
    unittest.main()
