"""The 装备打造 patch calls MythTabRemover.remove(tab names, tab widths) just before filtrateTabBtn returns."""
import unittest

import patch_remove_myth_tabs as patch

NAMES = 'QName(PrivateNamespace(null,"9"),"tabBtnNameS")'
WIDTHS = 'QName(PrivateNamespace(null,"9"),"tabBtnWidthS")'
BODY = ['code', 'getlocal0', f'getproperty {NAMES}', 'getlocal0', f'getproperty {WIDTHS}', 'returnvoid', 'end ; code']


class RemoveMythTabsTests(unittest.TestCase):
    def test_the_call_goes_in_just_before_the_return(self):
        patched = patch.remove_myth_tabs(BODY)
        self.assertEqual(patched[5:12], [f'getlex {patch.HELPER}', 'getlocal0', f'getproperty {NAMES}', 'getlocal0',
                                         f'getproperty {WIDTHS}', patch.REMOVE, 'returnvoid'])

    def test_a_method_without_the_tab_lists_is_refused(self):
        with self.assertRaises(ValueError):
            patch.remove_myth_tabs(['getlocal0', 'returnvoid'])

    def test_a_method_already_patched_is_refused(self):
        with self.assertRaises(ValueError):
            patch.remove_myth_tabs([*BODY, f'getlex {patch.HELPER}'])


if __name__ == '__main__':
    unittest.main()
