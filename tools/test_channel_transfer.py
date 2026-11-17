"""Channel reconnects with real disposable accounts, saves, hub and sockets."""
import contextlib
import io
from pathlib import Path
import socket
import struct
import tempfile
import unittest

import fake_flash_server as game


class ChannelTransferTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='channel-transfer-')
        self.root = Path(self.temp.name)
        self.accounts = game.AccountService(self.root / 'accounts.json',
                                            self.root / 'characters',
                                            self.root / 'absent-legacy.json')
        account = self.accounts.register('channel_test', 'test-only-password')
        self.account_id = account['id']
        self.record = self.accounts.create_character(
            self.accounts.account_by_id(self.account_id), '换线测试')
        self.hub = game.MultiplayerHub(self.accounts)
        self.connections = []
        self.old = self.new_socket()
        self.old.account_id = self.account_id
        self.old.account_name = 'channel_test'
        self.old._bind_character(self.record)
        self.old.character.level = 100
        self.old._warp_to_map(100000000, exact_position=(2371, 1212))
        self.old.entered_game = True
        self.hub.enter_world(self.old)

    def new_socket(self):
        connection, peer = socket.socketpair()
        store = game.SinglePlayerStore(self.root / f'socket-{len(self.connections)}.json')
        session = game.FakeFlashSession(connection, ('127.0.0.1', 0),
                                        '127.0.0.1', store=store, hub=self.hub)
        session.messages = []
        session.packets = []
        session.send_text = session.messages.append
        session.send_original_packet = lambda opcode, body=b'': session.packets.append((opcode, body))
        self.connections.append((session, peer))
        return session

    def disconnect(self, session):
        peer = next(peer for value, peer in self.connections if value is session)
        peer.close()
        session._runtime_stop.set()
        with contextlib.redirect_stdout(io.StringIO()):
            session.run()

    def tearDown(self):
        for session, peer in self.connections:
            session._runtime_stop.set()
            session._outbound_stop.set()
            session._outbound_queue.put_nowait(None)
            if session._runtime_thread is not None:
                session._runtime_thread.join(1)
            if session._outbound_sender is not None:
                session._outbound_sender.join(1)
            session.conn.close()
            peer.close()
            session.store.flush_background_writes()
        self.temp.cleanup()

    def reconnect(self, *, native, disconnect_first):
        before = (self.old.character.map_id, self.old.x, self.old.y, self.old.character.foothold)
        self.old.store.state.progression.stage_progress['副本待领:5'] = 1
        self.old.handle_change_channel('34:2')
        if disconnect_first:
            self.disconnect(self.old)
        new = self.new_socket()
        with contextlib.redirect_stdout(io.StringIO()):
            if native:
                new.wire_mode = 'original'
                new._handle_original_player_logged_in(struct.pack('<i', self.record['id']))
                warps = [body for opcode, body in new.packets
                         if opcode == game.ServerOpcode.WARP_TO_MAP]
                self.assertTrue(warps)
                self.assertEqual(struct.unpack_from('<i', warps[0], 4)[0], before[0])
                self.assertEqual(struct.unpack_from('<HH', warps[0], 9), before[1:3])
            else:
                new._handle_player_logged_in(f'11:{self.record["id"]}')
        if not disconnect_first:
            # The old connection must not overwrite the new owner's movement.
            new.x += 20
            new.character.x = new.x
            before = (before[0], before[1] + 20, before[2], before[3])
            self.disconnect(self.old)
        self.assertEqual(new.line_id, 2)
        self.assertEqual((new.character.map_id, new.x, new.y, new.character.foothold), before)
        self.assertEqual(new.current_map.map_id, before[0])
        self.assertEqual(new.store.state.progression.stage_progress['副本待领:5'], 1)
        self.assertIs(self.hub.sessions_by_character[self.record['id']], new)
        new.character.x, new.character.y = new.x, new.y
        new.store.save()
        saved = game.SinglePlayerStore(new.store.path).state.character
        self.assertEqual((saved.map_id, saved.x, saved.y), before[:3])
        self.old = new

    def public_maps(self, *, native, disconnect_first):
        for map_id in (100000000, 100020000):
            with self.subTest(map_id=map_id):
                self.old._warp_to_map(map_id)
                self.reconnect(native=native, disconnect_first=disconnect_first)

    def test_native_old_disconnects_first(self):
        self.public_maps(native=True, disconnect_first=True)

    def test_native_new_login_finishes_first(self):
        self.public_maps(native=True, disconnect_first=False)

    def test_formal_old_disconnects_first(self):
        self.public_maps(native=False, disconnect_first=True)

    def test_formal_new_login_finishes_first(self):
        self.public_maps(native=False, disconnect_first=False)

    def test_stale_copy_return_point_cannot_move_channel_reconnect(self):
        self.old.active_copy_id = 5
        self.old.active_copy_return_map_id = game.DEFAULT_MAP_ID
        self.old.active_copy_return_position = (game.DEFAULT_X, game.DEFAULT_Y)
        self.reconnect(native=True, disconnect_first=True)

    def test_live_position_is_used_before_the_old_socket_saves(self):
        self.old.x += 135
        self.reconnect(native=True, disconnect_first=False)

    def test_live_instance_cannot_be_abandoned_by_changing_channel(self):
        config = game.GAME_DATA_CATALOG.copy_config(5)
        self.old._warp_to_map(config['mapId'])
        self.old.active_copy_id = 5
        self.old.copy_instance_id = 123
        self.old.handle_change_channel('34:2')
        self.assertNotIn(self.record['id'], self.hub.pending_channels)
        self.assertFalse(any(message.startswith(f'{game.op(game.ServerOpcode.CHANGE_CHANNEL)}:')
                             for message in self.old.messages))
        self.assertEqual(self.old.copy_instance_id, 123)

    def test_failed_channel_connection_does_not_rewind_later_logout_position(self):
        self.old.handle_change_channel('34:2')
        self.old._warp_to_map(100020000)
        expected = (self.old.character.map_id, self.old.x + 50, self.old.y)
        self.old.x += 50
        self.disconnect(self.old)
        saved = game.SinglePlayerStore(self.old.store.path).state.character
        self.assertEqual((saved.map_id, saved.x, saved.y), expected)


if __name__ == '__main__':
    unittest.main(verbosity=2)
