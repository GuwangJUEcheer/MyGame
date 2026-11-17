"""Nya 2.0.8 sitting packets and persisted rewards using a disposable real save."""
import importlib.util
from pathlib import Path
import socket
import struct
import sys
import tempfile
import time
import unittest

import start_nya_208_isolated as launcher


class MeditationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        name = 'meditation_test_server'
        spec = importlib.util.spec_from_file_location(name, Path(__file__).with_name('fake_flash_server.py'))
        cls.game = importlib.util.module_from_spec(spec)
        sys.modules[name] = cls.game
        spec.loader.exec_module(cls.game)
        launcher.patch_nya208_protocol(cls.game)

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='meditation-regression-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = self.game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = self.game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.wire_mode = 'original'
        self.session.entered_game = True
        self.packets = []
        self.session.send_original_packet = lambda opcode, body=b'': self.packets.append((opcode, body))

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def request_start(self):
        request = self.session._original_request_text(self.game.ClientOpcode.HEAL_OVER_TIME, b'\x01')
        self.session.handle_heal_over_time(request)

    def states(self):
        return [struct.unpack('<BBii', body) for opcode, body in self.packets
                if opcode == self.game.ServerOpcode.HEAL_STATE and body[0] == 1]

    def test_native_start_packet_names_the_player_and_no_partner(self):
        self.request_start()
        self.assertTrue(self.session.healing_active)
        self.assertEqual(self.states()[-1], (1, 1, 0, self.session.character.character_id))
        self.session.handle_heal_over_time('86:2')
        self.assertFalse(self.session.healing_active)
        self.assertEqual(self.states()[-1], (1, 0, 0, self.session.character.character_id))

    def test_recent_combat_rejects_sitting_but_expired_combat_allows_it(self):
        self.session.last_combat_at = time.monotonic()
        self.request_start()
        self.assertFalse(self.session.healing_active)
        self.assertEqual(self.states()[-1][1], 0)
        self.session.last_combat_at -= self.session.OUT_OF_COMBAT_SECONDS + 1
        self.request_start()
        self.assertTrue(self.session.healing_active)
        self.assertEqual(self.states()[-1][1], 1)

    def test_sitting_grants_experience_and_chakra_once_per_interval_and_persists(self):
        self.request_start()
        before_exp = self.session.character.exp
        before_zq = self.session.character.zq
        due = self.session.last_meditation_reward_at + 31
        self.session._tick_meditation_rewards(due)
        self.assertGreater(self.session.character.exp, before_exp)
        self.assertGreater(self.session.character.zq, before_zq)
        once = (self.session.character.exp, self.session.character.zq)
        self.session._tick_meditation_rewards(due)
        self.assertEqual((self.session.character.exp, self.session.character.zq), once)
        loaded = self.game.SinglePlayerStore(self.store.path)
        self.assertEqual((loaded.state.character.exp, loaded.state.character.zq), once)

    def test_new_combat_stops_sitting_and_its_rewards(self):
        self.request_start()
        self.session._mark_combat()
        self.assertFalse(self.session.healing_active)
        self.assertEqual(self.states()[-1][1], 0)
        before = (self.session.character.exp, self.session.character.zq)
        self.session._tick_meditation_rewards(time.monotonic() + 60)
        self.assertEqual((self.session.character.exp, self.session.character.zq), before)


if __name__ == '__main__':
    unittest.main(verbosity=2)
