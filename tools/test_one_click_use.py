"""一键使用 for 精华露 / 轮回精魄盒, and 提交卡片 filling a whole album level at once."""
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
LUNHUI_BOX = game.LUNHUI_SPIRIT_BOX_ID
ESSENCE_ITEMS = (15009003, 15009004, 15009005)


class OneClickUseTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='one-click-player-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.store.state.inventory.clear()
        s.send_text = lambda *args: None
        s.send_original_packet = lambda *args: None
        s._send_all_stats = lambda *args, **kwargs: None
        s._send_system_chat = lambda *args: None
        s.random = random.Random(3)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def use_whole_stack(self, item_id):
        slot = next(slot for slot, item in self.store.state.inventory.items() if item.item_id == item_id)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_use_item(f'{game.op(game.ClientOpcode.USE_ITEM)}:{slot}:{item_id}:-:true')

    def test_the_items_offer_use_all(self):
        self.assertTrue(all(self.catalog.get_item_definition(item_id).use_all for item_id in (*ESSENCE_ITEMS, LUNHUI_BOX)))

    def test_a_full_bar_keeps_the_boxes(self):
        stage = self.session._cultivation_stage('轮眼', self.catalog.cultivation_max_stage('LunHuiYan'))
        self.store.state.progression.stage_progress['轮眼'] = self.catalog.cultivation_progress_requirement('LunHuiYan', stage)
        self.session._add_inventory_item(LUNHUI_BOX, 5)
        self.use_whole_stack(LUNHUI_BOX)
        self.assertEqual(self.session._inventory_item_quantity(LUNHUI_BOX), 5)

    def test_use_all_spends_every_box_the_bar_can_take(self):
        self.store.state.progression.stages['轮眼'] = 1
        self.store.state.progression.stage_progress['轮眼'] = 0
        self.session._add_inventory_item(LUNHUI_BOX, 3)
        self.use_whole_stack(LUNHUI_BOX)
        self.assertEqual(
            (self.session._inventory_item_quantity(LUNHUI_BOX), self.store.state.progression.stage_progress['轮眼']),
            (0, 30),
        )

    def test_submitting_cards_fills_every_node_of_the_level(self):
        level = self.catalog.card_levels[0]
        nodes = [(n, self.catalog.get_card_node(level, n)) for n in range(game.CARD_NODES_PER_LEVEL)]
        nodes = [(n, node) for n, node in nodes if node is not None]
        for _, node in nodes:
            for requirement in node.items:
                self.session._add_inventory_item(requirement.item_id, requirement.count)
        first_node_id = nodes[0][0]
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_card_action(f'{game.op(game.ClientOpcode.CARD_ACTION)}:2:{level}:{first_node_id}')
        self.assertTrue(all(self.session._card_node_finished(node) for _, node in nodes))


    def test_submitting_cards_also_fills_the_other_album_levels(self):
        open_level, other_level = self.catalog.card_levels[0], self.catalog.card_levels[-1]
        node = self.catalog.get_card_node(other_level, 0)
        for requirement in node.items:
            self.session._add_inventory_item(requirement.item_id, requirement.count)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_card_action(f'{game.op(game.ClientOpcode.CARD_ACTION)}:2:{open_level}:0')
        self.assertTrue(self.session._card_node_finished(node))


if __name__ == '__main__':
    unittest.main()
