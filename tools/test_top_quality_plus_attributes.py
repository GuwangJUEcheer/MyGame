"""Purple pieces have five extra attributes and orange six, at every stage (a stage with fewer kinds than lines repeats kinds)."""
import random
import unittest
from pathlib import Path

import fake_flash_server as game
from fake_flash_server import ORANGE_APTITUDE, PURPLE_APTITUDE

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
SUPER_SHADOW_STAGE = 10


class PlusAttributeCountTests(unittest.TestCase):
    def test_a_purple_drop_has_five_and_an_orange_one_six(self):
        rng = random.Random(1)
        self.assertEqual([game.equipment_plus_attribute_count(a, rng) for a in (PURPLE_APTITUDE, ORANGE_APTITUDE)], [5, 6])

    def test_a_four_attribute_super_shadow_piece_lacks_one_when_purple_and_two_when_orange(self):
        lacking = [game.missing_plus_attributes(a, SUPER_SHADOW_STAGE, 4) for a in (PURPLE_APTITUDE, ORANGE_APTITUDE)]
        self.assertEqual(lacking, [1, 2])

    def test_a_piece_below_super_shadow_lacks_the_same_and_one_below_purple_lacks_nothing(self):
        self.assertEqual([game.missing_plus_attributes(ORANGE_APTITUDE, 9, 3), game.missing_plus_attributes(3, SUPER_SHADOW_STAGE, 2)], [3, 0])


class DropTests(unittest.TestCase):
    def test_an_orange_piece_of_every_stage_and_part_drops_with_six_extra_attributes_and_a_purple_one_with_five(self):
        import socket
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            conn = socket.socket()
            conn.bind(("127.0.0.1", 0))
            session = game.FakeFlashSession(conn, ("127.0.0.1", 0), "127.0.0.1", store=game.SinglePlayerStore(Path(temp) / "p.json"))
            session.random = random.Random(4)
            short = {}
            catalog = game.GAME_DATA_CATALOG
            checked = 0
            for family in (1, 2):
                for part in range(1, 13):
                    for suffix in range(0, 200):
                        item_id = family * 1_000_000 + part * 10_000 + suffix
                        definition = catalog.get_equipment_definition(item_id)
                        if definition is None:
                            continue
                        for aptitude, wanted in ((ORANGE_APTITUDE, 6), (PURPLE_APTITUDE, 5)):
                            item = game.InventoryItem(slot=0, item_id=item_id, aptitude=aptitude, base_attr_type=definition.base_attr_type, base_attr_value=definition.base_attr_value)
                            count = len(session._roll_drop_plus_attributes(item, definition))
                            checked += 1
                            if count != wanted:
                                short[(item_id, aptitude)] = count
            conn.close()
        self.assertEqual((short, checked > 0), ({}, True))


class SuperShadowRowsTests(unittest.TestCase):
    def test_every_part_of_stage_10_lists_at_least_six_candidates(self):
        catalog = game.GameDataCatalog(LIVE_DATA)
        plus = catalog.get_equipment_system_config('plus')[f'stage{SUPER_SHADOW_STAGE}']
        self.assertEqual({part: len(rows) for part, rows in plus.items() if len(rows) < 6}, {})


if __name__ == '__main__':
    unittest.main()
