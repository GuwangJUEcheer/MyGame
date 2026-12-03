"""准六道/六道 extra attributes hold a tenth of their old values, and 神话 equipment is gone."""
from pathlib import Path
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
SHADOW_PIECE = 1_020_100
QUASI_PIECE, FINAL_PIECE = 1_020_110, 1_020_120    # a 准六道 (stage 11) and a 六道 (stage 12) EquipA piece
ATTACK = int(game.EquipmentAttribute.ATTACK)


def top_of_stage(stage):
    plus = CATALOG.get_equipment_system_config('plus')[f'stage{stage}']
    return max(row['valueTo'] for part in plus.values() for row in part.values())


class SixPathsExtrasAndMythTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='six-paths-extras-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def test_each_tier_tops_out_higher_than_the_one_below(self):
        self.assertLess(top_of_stage(10), top_of_stage(11))
        self.assertLess(top_of_stage(11), top_of_stage(12))

    def test_a_line_above_its_own_rows_top_is_pulled_down_and_a_smaller_one_stays(self):
        item = game.InventoryItem(slot=1, item_id=FINAL_PIECE, plus_attributes=[[ATTACK, 600_000], [ATTACK, 600_000], [ATTACK, 500]])
        self.store.state.inventory[1] = item
        self.session._cap_six_paths_plus_attributes()
        self.assertEqual(item.plus_attributes, [[ATTACK, 480], [ATTACK, 1_200], [ATTACK, 500]])

    def test_a_super_shadow_line_above_its_own_rows_top_is_pulled_down_too(self):
        item = game.InventoryItem(slot=1, item_id=SHADOW_PIECE, plus_attributes=[[ATTACK, 90_000]])
        self.store.state.inventory[1] = item
        self.session._cap_six_paths_plus_attributes()
        self.assertEqual(item.plus_attributes, [[ATTACK, 364]])

    def test_a_star_bonus_made_under_the_old_high_star_rule_is_worked_out_again_at_login(self):
        definition = game.GAME_DATA_CATALOG.get_equipment_definition(FINAL_PIECE)
        item = game.InventoryItem(slot=1, item_id=FINAL_PIECE, base_attr_value=definition.base_attr_value, strength_level=20, strength_value=definition.base_attr_value * 11)
        self.store.state.inventory[1] = item
        self.session._cap_six_paths_plus_attributes()
        self.assertEqual(item.strength_value, round(definition.base_attr_value * 0.7))

    def test_a_base_and_born_value_from_before_the_hundredth_cut_come_down_at_login(self):
        definition = game.GAME_DATA_CATALOG.get_equipment_definition(FINAL_PIECE)
        item = game.InventoryItem(slot=1, item_id=FINAL_PIECE, base_attr_value=definition.base_attr_value * 100, born_attr_value=definition.base_attr_value * 50)
        self.store.state.inventory[1] = item
        self.session._cap_six_paths_plus_attributes()
        self.assertEqual((item.base_attr_value, item.born_attr_value), (definition.base_attr_value, definition.base_attr_value))

    def test_myth_forging_leftovers_and_stones_are_removed(self):
        piece = game.InventoryItem(slot=1, item_id=FINAL_PIECE, myth_attributes=[[ATTACK, 30]], myth_forge_count=3, myth_wuxing=2)
        stone = game.InventoryItem(slot=2, item_id=16_000_184, quantity=5)
        self.store.state.inventory.update({1: piece, 2: stone})
        self.session._retire_myth_equipment()
        self.assertEqual((piece.myth_attributes, piece.myth_forge_count, piece.myth_wuxing, 2 in self.store.state.inventory),
                         ([], 0, 0, False))


if __name__ == '__main__':
    unittest.main()
