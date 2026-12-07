"""Two monster records that draw the same picture file must place it the same way (origin, lt, rb, head), or the figure hangs off the ground and the life bar floats away from it."""
import sys
import unittest
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).with_name('content_patches')))
import build_fire_temple_gameplay as story  # noqa: E402
from patch_tsuchikage_model import fields, unpack  # noqa: E402


def plain(node):
    return {key: plain(value) for key, value in fields(node).items()} if hasattr(node, 'dynamic') else node


def placement(frame: dict) -> str:
    return repr([frame.get(name) for name in ('origin', 'lt', 'rb', 'head')])


class SharedMobFramesTests(unittest.TestCase):
    def test_records_sharing_a_picture_place_it_identically(self):
        node = story.amf.Parser((story.LIVE / 'dat/GameData.dat').read_bytes()).value()
        placements = defaultdict(set)
        for template, blob in fields(fields(node)['Mob']).items():
            for animation, frames in fields(unpack(blob)).items():
                if animation == 'info' or not hasattr(frames, 'dynamic'):
                    continue
                for frame in plain(frames).values():
                    picture = frame.get('value') if isinstance(frame, dict) else None
                    if isinstance(picture, dict) and 'swfName' in picture:
                        placements[(picture['swfName'], picture['className'])].add(placement(frame))
        disagreeing = sorted({key[0] for key, rows in placements.items() if len(rows) > 1})
        self.assertEqual(disagreeing, [])


if __name__ == '__main__':
    unittest.main()
