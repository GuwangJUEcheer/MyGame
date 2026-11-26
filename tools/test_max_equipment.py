"""满配装备 gifts: the rules, and a gift with the "fullGear" key handing out maxed pieces."""
import json
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

import fake_flash_server as game
import max_equipment

CATALOG = game.GAME_DATA_CATALOG
GEAR = (1_010_073, 1_020_070, 1_030_073, 1_040_073, 1_050_073, 1_060_073, 1_070_070, 1_080_070, 1_090_070, 1_100_070, 1_110_070, 1_120_070)
RED, YELLOW, BLUE = 13_000_009, 13_010_009, 13_020_009


class RuleTests(unittest.TestCase):
    def test_the_best_gem_is_the_strongest_one_the_piece_accepts(self):
        gems = [[1, 10, 4, 0, 500], [2, 10, 5, 0, 420], [3, 10, 1, 0, 1500]]
        self.assertEqual(max_equipment.best_gem({4, 5}, gems), [1, 10, 4, 0, 500])

    def test_a_piece_that_accepts_no_gem_gets_none(self):
        self.assertEqual(max_equipment.gem_rows(max_equipment.best_gem({9}, [[1, 10, 4, 0, 500]])), [])

    def test_every_socket_gets_its_own_copy_of_the_gem(self):
        rows = max_equipment.gem_rows([1, 10, 4, 0, 500])
        rows[0][4] = 0
        self.assertEqual((len(rows), rows[1][4]), (6, 500))


class GiftTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='full-gear-')
        root = Path(self.temp.name)
        self.gifts = root / 'activity_gifts.json'
        self.gifts.write_text(json.dumps({'gifts': [
            {'id': 1, 'name': 'full', 'fullGear': True, 'items': [[item, 1] for item in GEAR]},
            {'id': 2, 'name': 'plain', 'items': [[GEAR[0], 1]]},
        ]}), encoding='utf-8')
        self.path_patch = patch.object(game, 'ACTIVITY_GIFTS_PATH', self.gifts)
        self.path_patch.start()
        accounts = game.AccountService(root / 'accounts.json', root / 'characters', root / 'absent-legacy.json')
        hub = game.MultiplayerHub(accounts)
        record = accounts.create_character(accounts.account_by_id(accounts.register('fullgearuser', 'test-only-password')['id']), 'gear')
        connection, _ = socket.socketpair()
        self.session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=game.SinglePlayerStore(root / 'p.json'), hub=hub)
        self.session._bind_character(record)
        self.session.entered_game = True
        for method in ('send_text', 'send_original_packet', '_send_inventory_clear', '_send_inventory_update', '_send_inventory_add',
                       '_send_native_server_message', '_send_czhuodong_inventory_changes', '_send_all_stats'):
            setattr(self.session, method, Mock())
        hub.enter_world(self.session)

    def tearDown(self):
        self.path_patch.stop()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.session.conn.close()
        self.session.store.flush_background_writes()
        self.temp.cleanup()

    def claimed(self, gift_id):
        self.session._claim_activity_gift(gift_id)
        return {item.item_id: item for item in self.session.store.state.inventory.values() if item.slot > 0 and item.item_id in GEAR}

    def test_every_piece_is_orange_with_a_full_innate_and_eleven_stars(self):
        for item_id, item in self.claimed(1).items():
            self.assertEqual((item.aptitude, item.born_attr_value, item.strength_level), (5, item.base_attr_value, 11), item_id)

    def test_every_piece_has_six_extra_attributes_each_at_the_top_of_its_range(self):
        for item_id, item in self.claimed(1).items():
            definition = CATALOG.get_equipment_definition(item_id)
            pool = CATALOG.get_equipment_system_config("plus")[f"stage{definition.stage}"][definition.type_name]
            tops = [int(row["valueTo"]) for _, row in sorted(pool.items())]
            expected = [tops[index % len(tops)] for index in range(6)]
            self.assertEqual([value for _, value in item.plus_attributes], expected, item_id)

    def test_every_socket_holds_a_level_ten_gem_of_the_kind_the_piece_takes(self):
        pieces = self.claimed(1)
        kinds = {item_id: {gem[0] for gem in item.inlays} for item_id, item in pieces.items()}
        self.assertEqual((kinds[GEAR[0]], kinds[GEAR[2]], kinds[GEAR[10]], {len(item.inlays) for item in pieces.values()}),
                         ({RED}, {YELLOW}, {BLUE}, {6}))

    def test_the_gift_list_shows_the_equipment_as_orange_with_its_stars(self):
        self.session.wire_mode = "text"
        self.session._send_activity_gifts()
        payload = json.loads(self.session.send_text.call_args.args[0].split(":", 2)[2])
        shown = {(row["aptitude"], row["star"]) for row in payload["activities"]["1"]}
        plain = payload["activities"]["2"][0]
        self.assertEqual((shown, (plain["aptitude"], plain["star"])), ({(5, 11)}, (0, 0)))

    def test_a_gift_without_the_key_leaves_its_equipment_as_it_is(self):
        piece = self.claimed(2)[GEAR[0]]
        self.assertEqual((piece.inlays, piece.strength_level), ([], 0))


if __name__ == '__main__':
    unittest.main()
