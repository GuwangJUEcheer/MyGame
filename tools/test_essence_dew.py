"""精华露 (the 终极精华露 and its smaller kin) is not used up when the 查克拉精华 is already full."""
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import fake_flash_server as game

ULTIMATE_DEW = 15_009_005


class DewTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='dew-')
        root = Path(self.temp.name)
        accounts = game.AccountService(root / 'accounts.json', root / 'characters', root / 'absent-legacy.json')
        hub = game.MultiplayerHub(accounts)
        record = accounts.create_character(accounts.account_by_id(accounts.register('dewuser', 'test-only-password')['id']), 'dew')
        connection, _ = socket.socketpair()
        self.session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=game.SinglePlayerStore(root / 'p.json'), hub=hub)
        self.session._bind_character(record)
        self.session.entered_game = True
        for method in ('send_text', 'send_original_packet', '_send_inventory_clear', '_send_inventory_update', '_send_inventory_add',
                       '_send_native_server_message', '_send_all_stats', '_send_stats'):
            setattr(self.session, method, Mock())
        hub.enter_world(self.session)
        item, _ = self.session._add_inventory_item(ULTIMATE_DEW, 3)
        self.slot = item.slot

    def tearDown(self):
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.session.conn.close()
        self.session.store.flush_background_writes()
        self.temp.cleanup()

    def use(self):
        self.session.handle_use_item(f'{game.op(game.ClientOpcode.USE_ITEM)}:{self.slot}:{ULTIMATE_DEW}:0:false')
        return self.session.store.state.inventory[self.slot].quantity

    def test_a_full_essence_keeps_the_dew(self):
        self.session.character.zq = game.MAX_ZQ
        self.assertEqual((self.use(), self.session.character.zq), (3, game.MAX_ZQ))

    def test_a_dew_still_adds_its_essence_below_the_cap(self):
        self.session.character.zq = 1_000
        self.assertEqual((self.use(), self.session.character.zq), (2, 501_000))


if __name__ == '__main__':
    unittest.main()
