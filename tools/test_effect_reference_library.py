"""The effect reference library: skills sort into elements, and copies of a picture count as one."""
from pathlib import Path
import sys
import unittest

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import build_effect_reference_library as library  # noqa: E402


def glow(shift=0, size=96):
    pixels = np.zeros((size, size, 4), dtype=np.uint8)
    pixels[20 + shift:70 + shift, 20:70] = (255, 180, 40, 255)
    return Image.fromarray(pixels, 'RGBA')


class EffectReferenceLibraryTests(unittest.TestCase):
    def test_a_skill_goes_to_its_element_by_its_name_or_its_family(self):
        self.assertEqual([library.element_of(1_001_003, '火遁·火龙炎弹'), library.element_of(2_004, '木遁·森罗万象'),
                          library.element_of(3_001_001, '雷切'), library.element_of(3_204, '月读')], ['fire', 'wood', 'thunder', 'other'])

    def test_the_same_picture_twice_has_no_difference_and_a_moved_one_has_a_few(self):
        same = int((library.fingerprint(glow()) != library.fingerprint(glow())).sum())
        moved = int((library.fingerprint(glow(8)) != library.fingerprint(glow())).sum())
        self.assertEqual((same, 0 < moved <= library.SAME_SKILL_NEAR_BITS), (0, True))

    def test_only_original_skills_are_read_and_the_model_painted_ones_are_not(self):
        names = {1_001_003: 'a', 3_206: 'b', 9_503: 'c', 3_204: 'd'}
        self.assertEqual(sorted(library.native_skills(names)), [3_204, 1_001_003])


if __name__ == '__main__':
    unittest.main()
