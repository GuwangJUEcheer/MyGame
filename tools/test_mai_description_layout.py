"""The 八门 panel patch calls MaiDescriptionLayout.fit right after the gate description box is placed."""
import unittest

import patch_mai_description_layout as patch

PLACED_BOX = ['getlocal0', patch.DESCRIPTION, 'pushbyte 2', patch.PLACE, 'getlocal0', patch.DESCRIPTION, 'setSkin']


class FitDescriptionTests(unittest.TestCase):
    def test_the_call_follows_the_placement_of_the_description_box(self):
        block = ['code', 'getlocal0', patch.DESCRIPTION, patch.PLACE, 'getlocal0', patch.DESCRIPTION, 'setSkin']
        self.assertEqual(patch.fit_description(block), ['code', 'getlocal0', patch.DESCRIPTION, patch.PLACE,
                                                         f'getlex {patch.HELPER}', 'getlocal0', patch.DESCRIPTION, patch.FIT,
                                                         'getlocal0', patch.DESCRIPTION, 'setSkin'])

    def test_a_block_that_places_no_description_box_is_refused(self):
        with self.assertRaises(ValueError):
            patch.fit_description(['getlocal0', patch.PLACE, 'getlocal0', 'getproperty other'])

    def test_a_block_already_fitted_is_refused(self):
        with self.assertRaises(ValueError):
            patch.fit_description([f'getlex {patch.HELPER}'])


if __name__ == '__main__':
    unittest.main()
