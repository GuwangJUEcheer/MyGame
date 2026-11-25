"""The experience-table patch hands levels past the table to ExtendedExp, once, and ExtendedExp follows the server's curve."""
import unittest

import fake_flash_server as game
import patch_exp_table_client as patch

TABLE = 'QName(PrivateNamespace(null,"835"),"exp")'
LENGTH = 'getproperty QName(PackageNamespace(""),"length")'
INDEXED = 'getproperty MultinameL([PrivateNamespace(null,"835")])'
LAST_ROW = [f'getlex {TABLE}', f'getlex {TABLE}', LENGTH, 'decrement', INDEXED, 'returnvalue']


class HandLevelsPastTheTableTests(unittest.TestCase):
    def test_the_last_row_is_passed_through_beyond_with_the_level(self):
        block = ['maxstack 3', 'getlocal1', 'ifnge ofs'] + LAST_ROW + ['ofs:']
        self.assertEqual(
            patch.hand_levels_past_the_table_to_extended_exp(block),
            ['maxstack 5', 'getlocal1', 'ifnge ofs', f'getlex {patch.HELPER}', 'getlocal1', *LAST_ROW[:5], patch.BEYOND, 'returnvalue', 'ofs:'])

    def test_a_method_without_the_return_is_refused(self):
        with self.assertRaises(ValueError):
            patch.hand_levels_past_the_table_to_extended_exp(['maxstack 3', 'getlocal1', 'returnvalue'])


class ExtendedExpCurveTests(unittest.TestCase):
    def test_the_actionscript_curve_is_the_servers_growth_rate(self):
        source = (patch.SOURCES / 'scripts/com/mxw/data/ExtendedExp.as').read_text(encoding='utf-8')
        self.assertIn(f'GROWTH_PER_LEVEL:Number = {game.EXP_GROWTH_PER_EXTENDED_LEVEL}', source)
        self.assertIn('LAST_TABLE_LEVEL:int = 120', source)


if __name__ == '__main__':
    unittest.main()
