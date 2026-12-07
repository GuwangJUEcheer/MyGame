"""The skill window's one `getlex UpgradeAllSkills` becomes the to-the-limit button class."""
import unittest

import patch_skill_upgrade_to_limit_client as patch


class UseNewButtonTests(unittest.TestCase):
    def test_the_old_class_is_replaced_in_place(self):
        block = ['getlocal0', patch.OLD_HELPER, 'getlocal0', 'returnvoid']
        self.assertEqual(patch.use_new_button(block), ['getlocal0', patch.NEW_HELPER, 'getlocal0', 'returnvoid'])

    def test_a_method_without_the_old_call_is_refused(self):
        with self.assertRaises(ValueError):
            patch.use_new_button(['returnvoid'])


if __name__ == '__main__':
    unittest.main()
