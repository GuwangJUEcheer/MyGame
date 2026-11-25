"""The player level cap is 180."""
from pathlib import Path
import contextlib
import io
import random
import socket
import tempfile
import unittest
from unittest.mock import Mock

import fake_flash_server as game


class LevelCapTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='level-cap-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.random = random.Random(2)
        s.send_text = Mock()
        s.send_original_packet = Mock()
        s._send_stats = Mock()
        s._send_all_stats = Mock()
        s._send_system_chat = Mock()
        s._send_character_notice = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def test_the_cap_and_the_experience_table(self):
        self.assertEqual((game.EXTENDED_LEVEL_CAP, len(game.EXP_BY_LEVEL) - 1), (180, 180))

    def test_each_level_needs_more_experience_than_the_one_before(self):
        self.assertTrue(all(b > a for a, b in zip(game.EXP_BY_LEVEL[1:], game.EXP_BY_LEVEL[2:])))

    def test_experience_takes_a_character_up_to_180_and_no_further(self):
        self.session.character.level = 179
        self.session.character.exp = 0
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._grant_experience(10 ** 15, apply_item_effect=False)
        self.assertEqual(self.session.character.level, 180)


if __name__ == '__main__':
    unittest.main()
