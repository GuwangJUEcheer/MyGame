"""Slimming the jutsu pictures keeps every frame exactly where and how big it was, and takes far less memory."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent / 'content_patches'))

from PIL import Image, ImageChops

import add_earth_jutsu as earth
import add_elemental_jutsu as plan
import slim_elemental_jutsu as slim

ALL_JUTSU = (*plan.JUTSU, *earth.EARTH)


class SlimJutsuTests(unittest.TestCase):
    def test_every_cropped_frame_put_back_by_its_origin_is_the_original_frame(self):
        for jutsu in ALL_JUTSU:
            frames, origin = plan.frames_of(jutsu)
            pieces, origins = slim.cropped_frames(frames, origin)
            for frame, piece, piece_origin in zip(frames, pieces, origins):
                restored = Image.new('RGBA', frame.size, (0, 0, 0, 0))
                restored.paste(piece, (origin[0] - piece_origin[0], origin[1] - piece_origin[1]))
                self.assertIsNone(ImageChops.difference(frame, restored).getbbox(), jutsu.stem)

    def test_all_26_jutsu_decoded_together_stay_under_half_a_gigabyte(self):
        total = sum(slim.decoded_megabytes(slim.cropped_frames(*plan.frames_of(jutsu))[0]) for jutsu in ALL_JUTSU)
        self.assertLess(total, 500)


if __name__ == '__main__':
    unittest.main()
