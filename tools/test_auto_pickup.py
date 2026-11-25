"""AFK pickup reaches every drop of the map, a batch at a time, and leaves alone what is not the player's."""
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import fake_flash_server as game

PLAYER_X, PLAYER_Y = 1_000, 500
OTHERS_PROTECTION_SECONDS = 60.0


class AutoPickupTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.entered_game = True
        self.session.x, self.session.y = PLAYER_X, PLAYER_Y
        self.session.drops.clear()
        for name in ('_send_stats', '_send_visible', 'send_text', 'send_original_packet', '_send_system_chat'):
            setattr(self.session, name, Mock())
        self.now = game.time.monotonic() + 10

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def money_drop(self, object_id, dx=0, dy=0, **fields):
        drop = game.DropState(object_id=object_id, item_id=100, x=PLAYER_X + dx, y=PLAYER_Y + dy, is_money=True,
                              spawned_at=self.now - 5, **fields)
        self.session.drops[object_id] = drop

    def left(self):
        return set(self.session.drops)

    def test_a_drop_across_the_map_is_picked_up(self):
        self.money_drop(1, dx=3_500, dy=-2_000)
        self.session._tick_auto_pickup(self.now)
        self.assertEqual(self.left(), set())

    def test_twenty_are_picked_in_one_pass_and_the_rest_in_the_next(self):
        for object_id in range(1, 31):
            self.money_drop(object_id, dx=object_id * 100)
        self.session._tick_auto_pickup(self.now)
        self.assertEqual(len(self.left()), 10)
        self.session._tick_auto_pickup(self.now + game.AUTO_PICKUP_INTERVAL_SECONDS)
        self.assertEqual(self.left(), set())

    def test_another_players_protected_drop_is_left_alone(self):
        self.money_drop(1, owner_character_id=self.session.character.character_id + 1, owner_release_at=self.now + OTHERS_PROTECTION_SECONDS)
        self.session._tick_auto_pickup(self.now)
        self.assertEqual(self.left(), {1})


if __name__ == '__main__':
    unittest.main()
