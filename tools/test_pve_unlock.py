"""百炼忍传: a cleared floor is noticed on the tick even when the last kill did not report it, and @百炼解锁 opens every floor."""
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import fake_flash_server as game

FLOORS = len(game.GAME_DATA_CATALOG.pve_levels())


class PveTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='pve-')
        root = Path(self.temp.name)
        accounts = game.AccountService(root / 'accounts.json', root / 'characters', root / 'absent-legacy.json')
        hub = game.MultiplayerHub(accounts)
        record = accounts.create_character(accounts.account_by_id(accounts.register('pveuser', 'test-only-password')['id']), 'pve')
        connection, _ = socket.socketpair()
        self.session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=game.SinglePlayerStore(root / 'p.json'), hub=hub)
        self.session._bind_character(record)
        self.session.entered_game = True
        self.session.character.level = 150
        for method in ('send_original_packet', '_send_native_server_message', '_send_inventory_clear', '_send_inventory_update',
                       '_send_inventory_add', '_send_all_stats', '_send_visible'):
            setattr(self.session, method, Mock())
        self.sent = []
        self.session.send_text = lambda text, *args, **kwargs: self.sent.append(text)
        hub.enter_world(self.session)

    def tearDown(self):
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.session.conn.close()
        self.session.store.flush_background_writes()
        self.temp.cleanup()

    def test_a_floor_whose_monsters_are_all_dead_is_cleared_by_the_tick_and_opens_the_next(self):
        self.session._enter_pve_level(1)
        for monster in self.session.monsters.values():
            monster.hp = 0
        self.session._runtime_tick()
        self.assertEqual(self.session.store.state.progression.pve_progress, 1)

    def test_the_unlock_command_opens_every_floor_in_the_list(self):
        self.session._handle_map_chat_command('@百炼解锁')
        rows = next(text for text in reversed(self.sent) if text.startswith(f'{game.op(game.ServerOpcode.PVE_ACTION)}:2:')).split(':', 2)[2]
        self.assertEqual((self.session.store.state.progression.pve_progress, {row.split('&')[1] for row in rows.split('@')}), (FLOORS, {'0'}))


if __name__ == '__main__':
    unittest.main()
