"""The skill window patch adds one call to UpgradeAllSkills.attach just before init returns."""
import unittest

import patch_skill_upgrade_all_client as patch


class AttachButtonTests(unittest.TestCase):
    def test_the_call_goes_in_just_before_the_return(self):
        block = ['code', 'getlocal0', 'pushscope', 'returnvoid', 'end ; code']
        self.assertEqual(patch.attach_button(block), ['code', 'getlocal0', 'pushscope', f'getlex {patch.HELPER}', 'getlocal0', patch.ATTACH,
                                                      'returnvoid', 'end ; code'])

    def test_a_method_with_two_returns_is_refused(self):
        with self.assertRaises(ValueError):
            patch.attach_button(['returnvoid', 'returnvoid'])


if __name__ == '__main__':
    unittest.main()
