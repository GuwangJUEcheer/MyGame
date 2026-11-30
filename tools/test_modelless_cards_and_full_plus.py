"""Cards without a model are gone from drops, shops, the album and the bags; 梦幻属性符 maxes a line at its own row; 宇智波鼬 drops the 开光锤."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
BANNED = game.MODELLESS_TRANSFORM_CARD_IDS
ATTACK = int(game.EquipmentAttribute.ATTACK)
SIX_PATHS_WEAPON = 1_010_121          # a 六道 (stage 12) EquipA piece: three rows of 攻击 with different ranges


class ModellessCardsAndFullPlusTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='modelless-cards-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.send_text = Mock()
        self.session.send_original_packet = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def test_every_card_still_in_the_album_has_its_model_file(self):
        char_dir = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/swf/Char'
        faces = {item_id: CATALOG.get_equipment_definition(item_id).face for item_id in CATALOG.transform_card_ids}
        self.assertEqual([item_id for item_id, face in faces.items() if not (char_dir / f'Char_{face}.swf').exists()], [])

    def test_the_album_leaves_the_modelless_cards_out(self):
        self.assertEqual(BANNED & set(CATALOG.transform_card_ids), set())

    def test_the_boss_card_tables_leave_them_out(self):
        listed = {card for cards in game.ULTIMATE_TRANSFORM_CARD_DROPS.values() for card in cards} | set(game.ULTIMATE_CHARACTER_CARD_IDS)
        listed |= {row[0] for rows in game.FIVE_KAGE_THEMED_PRIZES.values() for row in rows}
        self.assertEqual(BANNED & listed, set())

    def test_a_drop_of_one_of_them_never_reaches_the_map(self):
        drop = game.DropState(object_id=5, item_id=1_210_637, x=0, y=0)
        self.session.drops[5] = drop
        self.session._send_drop(drop)
        self.assertEqual((5 in self.session.drops, self.session.send_text.called), (False, False))

    def test_the_cards_are_taken_out_of_the_bag_the_warehouse_and_the_worn_slot(self):
        state = self.store.state
        state.inventory[3] = game.InventoryItem(slot=3, item_id=1_210_697)
        state.inventory[-21] = game.InventoryItem(slot=-21, item_id=1_210_637)
        state.storage[1] = game.InventoryItem(slot=1, item_id=1_210_332)
        self.session._retire_modelless_transform_cards()
        self.assertEqual((3 in state.inventory, -21 in state.inventory, 1 in state.storage), (False, False, False))

    def test_a_modelled_card_is_kept(self):
        self.store.state.inventory[3] = game.InventoryItem(slot=3, item_id=1_210_641)
        self.session._retire_modelless_transform_cards()
        self.assertIn(3, self.store.state.inventory)

    def test_the_perfect_refine_charm_maxes_a_six_paths_line_at_its_own_row(self):
        definition = CATALOG.get_equipment_definition(SIX_PATHS_WEAPON)
        rows = [row for _, row in sorted(CATALOG.get_equipment_system_config('plus')['stage12'][definition.type_name].items())]
        self.assertEqual(rows[2]['type'], 'atk')
        item = game.InventoryItem(slot=1, item_id=SIX_PATHS_WEAPON, plus_attributes=[[int(game.EquipmentAttribute.MAX_HP), 1], [6, 1], [ATTACK, 1]])
        self.store.state.inventory[1] = item
        self.store.state.inventory[2] = game.InventoryItem(slot=2, item_id=15_024_001, quantity=1)
        self.session._finish_forge = Mock()
        self.session._forge_full_plus_attribute(item, definition, ['20', '1', '2', '2'])
        self.assertEqual(item.plus_attributes[2][1], rows[2]['valueTo'])

    def test_both_itachi_bosses_drop_the_consecration_hammer(self):
        self.assertEqual({game.BOSS_RANDOM_DROPS[boss][0][0] for boss in (2_100_113, 2_100_152)}, {16_000_116})


if __name__ == '__main__':
    unittest.main()
