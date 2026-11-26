"""The client patch for the 三大瞳术掌握 tab: each edit finds exactly what it expects and adds exactly what it should."""
import unittest

import patch_eye_mastery_client as patch


class EditTests(unittest.TestCase):
    def test_the_page_counter_counts_fifteen_stages(self):
        self.assertEqual(patch.init_view(['code', 'pushbyte 14', 'pushbyte 1', 'end ; code']), ['code', 'pushbyte 15', 'pushbyte 1', 'end ; code'])

    def test_an_edit_that_does_not_find_its_line_refuses(self):
        with self.assertRaises(ValueError):
            patch.exalt_button(['code', 'pushbyte 13', 'end ; code'])

    def test_the_eye_look_never_goes_above_the_last_one_the_client_draws(self):
        block = ['debug 1, "_loc3_", 2, 2626', 'pushnull']
        self.assertEqual(patch.eye_look(block)[1:7], ['getlocal1', 'pushbyte 14', 'ifngt ofs9002', 'pushbyte 14', 'setlocal1', 'ofs9002:'])

    def test_the_tab_hook_goes_in_before_the_return_and_makes_room_on_the_stack(self):
        edited = patch.set_tab(['maxstack 3', 'getlocal0', 'returnvoid'])
        self.assertEqual((edited[0], edited[-1], edited[-2]), ('maxstack 6', 'returnvoid', 'callpropvoid QName(PackageNamespace(""),"onTab"), 2'))


if __name__ == '__main__':
    unittest.main()
