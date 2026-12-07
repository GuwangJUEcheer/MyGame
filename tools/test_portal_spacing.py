"""No two walk-through portals of one map may stand within 100 pixels of each other (the 联军营地 once had 17 on a single spot, so only one could be entered)."""
import sys
import unittest
from itertools import combinations
from pathlib import Path

sys.path.insert(0, str(Path(__file__).with_name('content_patches')))
import build_fire_temple_gameplay as story  # noqa: E402
from patch_tsuchikage_model import fields, unpack  # noqa: E402

MIN_GAP = 100
WALK_THROUGH = 2          # portal type of the ones that lead to another map; spawn points and area triggers are other types


class PortalSpacingTests(unittest.TestCase):
    def test_no_two_map_portals_overlap(self):
        node = story.amf.Parser((story.LIVE / 'dat/GameData.dat').read_bytes()).value()
        crowded = []
        for map_id, blob in fields(fields(node)['Map1']).items():
            portals = [fields(entry) for entry in fields(fields(unpack(blob))['portal']).values()]
            spots = [(p['pn'], p['x'], p['y']) for p in portals if p.get('pt') == WALK_THROUGH and 'x' in p]
            crowded += [(map_id, a[0], b[0]) for a, b in combinations(spots, 2) if (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2 < MIN_GAP ** 2]
        self.assertEqual(crowded, [])


if __name__ == '__main__':
    unittest.main()
