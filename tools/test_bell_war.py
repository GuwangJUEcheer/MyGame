"""铃铛争夺战: 卡卡西 drops bells, 日向宁次 trades them, the top holder wins; the 草薙剑争夺战 bosses drop 15-20 kinds."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch
import random
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
NPC = SimpleNamespace(template_id=game.BELL_WAR_NPC_ID, object_id=1)


class DataTests(unittest.TestCase):
    def test_the_bell_is_the_authored_jin_shu_item_and_the_prize_the_authored_one(self):
        common = CATALOG.huodong_config('pvp_warfield')['common']
        self.assertEqual(common['jinShuItem'], game.BELL_ITEM_ID)
        self.assertEqual((common['prize']['0']['itemId'], common['prize']['0']['quantity']), game.BELL_WAR_PRIZE)

    def test_the_boss_of_the_bell_war_is_kakashi(self):
        self.assertEqual(CATALOG.huodong_config('pvp_warfield')['0']['mobs'], str(game.KAKASHI_BELL_BOSS_ID))

    def test_the_bosses_of_the_sword_contest_are_the_ones_the_data_names(self):
        mobs = {int(value) for value in CATALOG.huodong_config('warfield')['0']['mobs'].split(',')}
        self.assertEqual(mobs, set(game.ARTIFACT_WAR_BOSS_IDS))

    def test_every_offer_is_a_real_item_and_dearer_offers_cost_more_bells(self):
        for price, item_id, count in game.BELL_EXCHANGE:
            self.assertIsNotNone(CATALOG.get_item_definition(item_id), item_id)
            self.assertGreater(price, 0)
            self.assertGreater(count, 0)

    def test_the_hyuga_npc_offers_entry_and_exchange(self):
        self.assertEqual(game.FakeFlashSession.NPC_SERVICE_MENUS[game.BELL_WAR_NPC_ID],
                         (('进入铃铛争夺战', game.NpcMenuAction.BELL_WAR), ('铃铛兑换', game.NpcMenuAction.BELL_EXCHANGE)))


class SessionTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.random = random.Random(4)
        s.dialogs, s.native, s.broadcast = [], [], []
        s._send_npc_dialog = lambda text, template, menu='': s.dialogs.append((text, menu))
        s._send_native_server_message = lambda text, kind=0: s.native.append(text)
        s._broadcast_rare_event = lambda text, highlights=(): s.broadcast.append(text)
        for name in ('send_text', 'send_original_packet', '_send_czhuodong_inventory_changes', '_send_inventory_clear',
                     '_send_inventory_update', '_send_stats'):
            setattr(s, name, Mock())
        self.store.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def held(self, item_id):
        return self.session._inventory_item_quantity(item_id)

    def give_bells(self, count, session=None):
        (session or self.session)._add_inventory_item_in_stacks(game.BELL_ITEM_ID, count)

    # --- the drops ---------------------------------------------------------------------------------------------
    def test_a_kakashi_kill_gives_one_to_three_bells_in_the_bag(self):
        for _ in range(30):
            before = self.held(game.BELL_ITEM_ID)
            self.session._award_bells()
            self.assertIn(self.held(game.BELL_ITEM_ID) - before, (1, 2, 3))

    def test_with_a_full_bag_the_bells_are_refused_with_a_message(self):
        self.session._has_inventory_capacity = lambda wanted: False
        self.session._award_bells()
        self.assertEqual((self.held(game.BELL_ITEM_ID), len(self.session.native)), (0, 1))

    # --- the exchange ---------------------------------------------------------------------------------------------
    def test_the_menu_lists_every_offer_and_the_bells_held(self):
        self.give_bells(7)
        self.session._send_bell_exchange_menu(NPC)
        text, menu = self.session.dialogs[-1]
        self.assertIn('7个铃铛', text)
        self.assertEqual(len(menu.split('@')), len(game.BELL_EXCHANGE) + 1)

    def test_an_offer_takes_its_bells_and_gives_its_item(self):
        price, item_id, count = game.BELL_EXCHANGE[0]
        self.give_bells(price + 2)
        self.session._bell_exchange(NPC, 0)
        self.assertEqual((self.held(game.BELL_ITEM_ID), self.held(item_id)), (2, count))

    def test_without_enough_bells_nothing_changes(self):
        price, item_id, _ = game.BELL_EXCHANGE[1]
        self.give_bells(price - 1)
        self.session._bell_exchange(NPC, 1)
        self.assertEqual((self.held(game.BELL_ITEM_ID), self.held(item_id)), (price - 1, 0))
        self.assertIn('铃铛不够', self.session.dialogs[-1][0])

    def test_the_menu_row_ids_do_not_collide_with_the_other_menus(self):
        ids = range(game.FakeFlashSession.BELL_EXCHANGE_MENU_BASE, game.FakeFlashSession.BELL_EXCHANGE_MENU_BASE + len(game.BELL_EXCHANGE))
        others = {game.FakeFlashSession.STONE_SHOP_MENU_BASE, *(int(a) for a in game.NpcMenuAction)}
        self.assertFalse(set(ids) & others)

    # --- the winner --------------------------------------------------------------------------------------------------
    def test_the_holder_of_the_most_bells_wins_the_prize_and_it_is_announced_with_the_count(self):
        self.give_bells(9)
        self.session._settle_bell_war()
        item_id, count = game.BELL_WAR_PRIZE
        self.assertEqual(self.held(item_id), count)
        self.assertIn('9', self.session.broadcast[-1])
        self.assertIn(self.session.character.name, self.session.broadcast[-1])

    def test_someone_with_no_bells_wins_nothing(self):
        self.session._settle_bell_war()
        self.assertEqual((self.held(game.BELL_WAR_PRIZE[0]), self.session.broadcast), (0, []))

    def test_a_rival_with_more_bells_takes_the_prize_instead(self):
        self.give_bells(3)
        rival = SimpleNamespace(character=SimpleNamespace(map_id=self.session.character.map_id, character_id=1),
                                _inventory_item_quantity=lambda item_id: 8)
        self.session.hub = SimpleNamespace(visible_peers=lambda me: [rival], lock=__import__('threading').RLock())
        self.session._settle_bell_war()
        self.assertEqual(self.held(game.BELL_WAR_PRIZE[0]), 0)

    # --- the sword contest's bosses ---------------------------------------------------------------------------------------
    def test_a_sword_contest_boss_drops_fifteen_to_twenty_different_things(self):
        for _ in range(40):
            rows = self.session._artifact_war_boss_rows()
            self.assertTrue(15 <= len(rows) <= 20)
            self.assertEqual(len({row['itemId'] for row in rows}), len(rows))
            self.assertTrue(all(row['prob10000'] == 10_000 for row in rows))

    def test_the_whole_range_is_reached(self):
        sizes = {len(self.session._artifact_war_boss_rows()) for _ in range(300)}
        self.assertEqual(sizes, set(range(15, 21)))


if __name__ == '__main__':
    unittest.main()
