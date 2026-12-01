"""The 木人's animations have a frame for every step of each motion, all in its own model file."""
from pathlib import Path
import unittest
import zlib

import fake_flash_server as game

GOLEM_ID = 2_100_172
MODEL = f"Mob_{GOLEM_ID}"
SWF = Path(__file__).resolve().parents[1] / f"www/act_web_nya_208_isolated/swf/Mob/{MODEL}.swf"
FRAME_COUNTS = {"stand": 6, "move": 6, "jump": 1, "attack1": 6, "attack2": 17, "hit1": 2, "die1": 6}


class WoodGolemMotionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.record = game.GAME_DATA_CATALOG._decode_section(game.GAME_DATA_CATALOG.raw_mobs[str(GOLEM_ID)])
        raw = SWF.read_bytes()
        cls.swf_text = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw

    def test_every_animation_has_its_frames(self):
        counts = {name: len(self.record[name]) for name in FRAME_COUNTS}
        self.assertEqual(counts, FRAME_COUNTS)

    def test_every_stance_a_skill_uses_has_frames(self):
        stances = {row["stance"] for row in self.record["info"]["skill"].values() if "stance" in row}
        self.assertLessEqual(stances, set(self.record))

    def test_every_frame_is_a_picture_of_the_golem_model(self):
        frames = [frame["value"] for name in FRAME_COUNTS for frame in self.record[name].values()]
        self.assertEqual({value["swfName"] for value in frames}, {MODEL})

    def test_every_frame_picture_is_in_the_model_file(self):
        names = [frame["value"]["className"] for name in FRAME_COUNTS for frame in self.record[name].values()]
        self.assertEqual([name for name in names if name.encode() not in self.swf_text], [])

    def test_the_hit_keeps_its_original_length(self):
        hit_ms = sum(frame["delay"] for frame in self.record["hit1"].values())
        self.assertEqual(hit_ms, 500)


if __name__ == "__main__":
    unittest.main()
