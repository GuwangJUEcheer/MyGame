"""The tooltip patch wraps the attribute text in TipColumns.pack, once, at the right place."""
import unittest

import patch_tip_columns_client as patch

COLOUR = 'findpropstrict QName(PackageNamespace(""),"setTextColor")'
EQP_DATA = 'getlex QName(PackageNamespace("com.mxw.common.data.items"),"EqpData")'


def colour_call(slot: int) -> list[str]:
    return [COLOUR, 'getscopeobject 1', f'getslot {slot}', EQP_DATA, 'getproperty QName(PackageNamespace(""),"APTITUDE_COLORS")']


class PackPlusAttributesTests(unittest.TestCase):
    def test_the_attribute_text_is_passed_through_pack(self):
        block = ['start'] + colour_call(76) + ['end']
        self.assertEqual(
            patch.pack_plus_attributes(block),
            ['start', COLOUR, f'getlex {patch.HELPER}', 'getscopeobject 1', 'getslot 76', patch.PACK, EQP_DATA,
             'getproperty QName(PackageNamespace(""),"APTITUDE_COLORS")', 'end'])

    def test_other_colouring_calls_are_left_alone(self):
        block = colour_call(85) + colour_call(76) + colour_call(86)
        patched = patch.pack_plus_attributes(block)
        self.assertEqual(patched.count(patch.PACK), 1)
        self.assertEqual(len(patched), len(block) + 2)

    def test_a_method_without_the_call_is_refused(self):
        with self.assertRaises(ValueError):
            patch.pack_plus_attributes(colour_call(85))

    def test_two_matching_calls_are_refused(self):
        with self.assertRaises(ValueError):
            patch.pack_plus_attributes(colour_call(76) + colour_call(76))


if __name__ == '__main__':
    unittest.main()
