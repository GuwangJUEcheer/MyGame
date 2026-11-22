"""全部使用 on a 八卦封印卷轴: every unexpired reel of this map in the bag is used at once."""
from pathlib import Path
from unittest.mock import Mock, patch
import contextlib
import io
import random
import socket
import tempfile
import time
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
FIRST_REEL, SECOND_REEL = 15_031_001, 15_031_002
REEL_MAP = int(CATALOG.get_item_definition(FIRST_REEL).parameters['map'])
SECOND_MAP = int(CATALOG.get_item_definition(SECOND_REEL).parameters['map'])
LATER, EARLIER = int(time.time()) + 1_000, int(time.time()) - 5


class BossReelUseAllTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        session.random = random.Random(3)
        session.character.map_id = REEL_MAP
        session.chat = []
        session._send_system_chat = session.chat.append
        for name in ('send_text', 'send_original_packet', '_send_visible', '_send_inventory_clear', '_send_inventory_update',
                     '_broadcast_scrolling_announcement'):
            setattr(session, name, Mock())
        session.monsters = {}
        self.store.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def give(self, item_id=FIRST_REEL, expires_at=LATER):
        slot = max([0, *self.store.state.inventory]) + 1
        self.store.state.inventory[slot] = game.InventoryItem(item_id=item_id, slot=slot, quantity=1, expires_at=expires_at)
        return slot

    def use(self, slot, everything):
        item = self.store.state.inventory[slot]
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_use_item(f'{game.op(game.ClientOpcode.USE_ITEM)}:{slot}:{item.item_id}:-:{str(everything).lower()}')

    def bosses(self):
        return [m for m in self.session.monsters.values() if m.summoned_by_boss_reel]

    def test_the_three_reels_offer_use_all_in_the_bag_menu(self):
        for item_id in game.BAGUA_SEAL_REEL_ITEM_IDS:
            self.assertTrue(CATALOG.get_item_definition(item_id).use_all, item_id)

    def test_use_all_summons_one_boss_per_unexpired_reel_of_this_map(self):
        first = self.give()
        self.give()
        self.give(expires_at=0)                    # never expires
        self.use(first, True)
        self.assertEqual((len(self.bosses()), len(self.store.state.inventory)), (3, 0))

    def test_an_expired_reel_and_a_reel_of_another_map_are_left_in_the_bag(self):
        used = self.give()
        expired = self.give(expires_at=EARLIER)
        elsewhere = self.give(SECOND_REEL)
        self.use(used, True)
        self.assertEqual((len(self.bosses()), sorted(self.store.state.inventory)), (1, [expired, elsewhere]))
        self.assertIn('别的地图', ' '.join(self.session.chat))

    def test_a_plain_use_still_summons_only_one(self):
        first = self.give()
        self.give()
        self.use(first, False)
        self.assertEqual((len(self.bosses()), len(self.store.state.inventory)), (1, 1))

    def test_the_bosses_are_announced_once_for_the_whole_batch(self):
        first = self.give()
        self.give()
        self.use(first, True)
        self.session._broadcast_scrolling_announcement.assert_called_once()
        self.assertIn('放出了', self.session._broadcast_scrolling_announcement.call_args.args[0])

    def test_with_nothing_usable_it_says_so_and_changes_nothing(self):
        only = self.give(expires_at=EARLIER)
        self.use(only, True)
        self.assertEqual((len(self.bosses()), len(self.store.state.inventory)), (0, 1))
        self.assertIn('没有可以在这里使用', ' '.join(self.session.chat))

    def test_one_click_uses_at_most_a_hundred(self):
        first = self.give()
        for _ in range(104):
            self.give()
        self.use(first, True)
        self.assertEqual((len(self.bosses()), len(self.store.state.inventory)), (100, 5))
        self.assertIn('最多', ' '.join(self.session.chat))

    def test_each_boss_stands_at_the_player_and_its_unique(self):
        first = self.give()
        self.give()
        self.use(first, True)
        ids = [m.object_id for m in self.bosses()]
        self.assertEqual(len(ids), len(set(ids)))


if __name__ == '__main__':
    unittest.main()
