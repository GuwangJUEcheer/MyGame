"""The 木人's sprite sheet has all sixteen poses drawn, each inside its cell and standing on the foot point."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent / 'content_patches'))

from PIL import Image

import build_wood_golem_sheet as sheet

CELLS = sheet.COLUMNS * sheet.COLUMNS


class WoodGolemSheetTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        picture = Image.open(sheet.SHEET)
        cls.size = picture.size
        cls.boxes = [picture.crop(((i % sheet.COLUMNS) * sheet.CELL, (i // sheet.COLUMNS) * sheet.CELL,
                                   (i % sheet.COLUMNS + 1) * sheet.CELL, (i // sheet.COLUMNS + 1) * sheet.CELL)).getchannel('A').getbbox()
                     for i in range(CELLS)]

    def test_the_sheet_is_four_by_four_cells(self):
        self.assertEqual(self.size, (sheet.CELL * sheet.COLUMNS,) * 2)

    def test_every_pose_is_drawn(self):
        self.assertNotIn(None, self.boxes)

    def test_the_standing_poses_rest_on_the_foot_point(self):
        self.assertEqual([box[3] for box in self.boxes[:4]], [sheet.FOOT_Y] * 4)


if __name__ == '__main__':
    unittest.main()
