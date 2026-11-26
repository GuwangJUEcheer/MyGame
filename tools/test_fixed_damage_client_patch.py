"""The client patch that makes a small fixDamage the hit the client rolls."""
import unittest

import patch_fixed_damage_client as patch


class RuleTests(unittest.TestCase):
    def test_the_rule_goes_in_right_after_the_five_hit_mouse_rule(self):
        block = ['getlocal3', patch.FIVE_HIT_MOUSE, 'iffalse ofs0001', 'pushbyte 7', 'ofs0001:', 'getlex Math']
        edited = patch.use_fixed_damage(block)
        self.assertEqual((edited[:5], edited[5:7], edited[-1]), (block[:5], patch.fix_damage_value()[:2], 'getlex Math'))

    def test_the_hit_is_set_and_is_never_a_critical(self):
        edited = patch.use_fixed_damage(['getlocal3', patch.FIVE_HIT_MOUSE, 'iffalse ofs0001', 'ofs0001:'])
        self.assertIn('setlocal 12', edited)
        self.assertEqual(edited[edited.index('setlocal 12') + 1:edited.index('setlocal 12') + 3], ['pushfalse', 'setlocal 14'])

    def test_a_method_without_the_rule_is_refused(self):
        with self.assertRaises(ValueError):
            patch.use_fixed_damage(['getlocal3', 'returnvoid'])


if __name__ == '__main__':
    unittest.main()
