"""Killing a Kage adds 2000 crime; pets level to 180; the one-click sale window offers levels up to 180."""
from pathlib import Path
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game
import patch_quick_sale_level_180 as sale_patch

CATALOG = game.GAME_DATA_CATALOG


class KageCrimePetLevelAndSaleTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='kage-crime-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.send_text = Mock()
        self.session.hub = None

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def test_only_the_four_kage_pay_crime_and_each_is_named_for_one_of_them(self):
        names = {template: CATALOG.get_monster_definition(template).name for template in game.KAGE_KILL_CRIME_TEMPLATES}
        self.assertTrue(all(any(kage in name or '一尾' in name for kage in ('雷影', '火影', '土影')) for name in names.values()), names)
        self.assertFalse(any('水影' in name for name in names.values()))

    def test_a_kill_adds_two_thousand_crime(self):
        self.session.character.crime = 0
        self.session._change_crime(game.KAGE_KILL_CRIME)
        self.assertEqual(self.session.character.crime, 2_000)

    def test_a_pet_levels_up_to_180(self):
        self.assertEqual(game.PET_MAX_LEVEL, 180)

    def test_the_sale_window_treats_level_180_as_any_level(self):
        self.assertEqual(game.FakeFlashSession.QUICK_SALE_ANY_LEVEL_FROM, 180)

    def test_the_level_array_patch_swaps_in_nine_levels_and_a_taller_stack(self):
        block = ['maxstack 7', 'code', *[f'pushbyte {level}' for level in sale_patch.OLD_LEVELS], 'newarray 6', 'end ; code']
        patched = sale_patch.longer_level_array(block)
        self.assertEqual((patched[0], patched[3 + 6 - 1 + 1:3 + 6 + 3], patched[-2]),
                         ('maxstack 12', ['pushshort 140', 'pushshort 160', 'pushshort 180'], 'newarray 9'))

    def test_the_labels_run_to_180(self):
        old, new = sale_patch.label_pairs()[0]
        self.assertTrue(new.endswith('180級及以下'.encode()) and old.endswith('120級及以下'.encode()))


if __name__ == '__main__':
    unittest.main()
