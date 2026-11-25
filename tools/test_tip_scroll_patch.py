"""The tooltip patch leaves setLocation as one call to TipScroll.place and refuses any other method."""
import unittest

import patch_tip_scroll_client as patch

HEADER = ['method', 'name "MToolTip/setLocation"', 'body', 'maxstack 4', 'localcount 5', 'code']
OLD_CODE = ['getlocal0', 'pushscope', patch.CONTAINER, patch.SCREEN_SIZE[1], patch.SCREEN_SIZE[3], 'returnvoid']
TAIL = ['end ; code', 'end ; body']


class HandPlacingToTipScrollTests(unittest.TestCase):
    def test_the_body_is_one_call_to_place_with_the_screen_size(self):
        patched = patch.hand_placing_to_tip_scroll(HEADER + OLD_CODE + TAIL)
        self.assertEqual(patched, ['method', 'name "MToolTip/setLocation"', 'body', 'maxstack 7', 'localcount 5', 'code',
                                   *patch.PLACE_BODY, *TAIL])

    def test_another_method_is_refused(self):
        with self.assertRaises(ValueError):
            patch.hand_placing_to_tip_scroll(HEADER + ['getlocal0', 'returnvoid'] + TAIL)


if __name__ == '__main__':
    unittest.main()
