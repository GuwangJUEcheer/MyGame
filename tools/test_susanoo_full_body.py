"""The three 须佐能乎 avatar faces are painted figures in their own model files, with a frame for every step of each animation."""
from pathlib import Path
import unittest
import zlib

import fake_flash_server as game

SWF_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/swf/Char"
FACES = game.SUSANOO_FACES
FRAME_COUNTS = {"stand": 6, "walk": 6, "attack": 6, "stab1": 6, "stab2": 6, "stab3": 6, "dead": 6, "hit": 1, "jump": 1, "sit0": 1, "sit1": 1}
MAX_SWF_BYTES = 6_000_000      # the full body is drawn twice as tall as the others' first size, so four times the pixels (the old single picture was far bigger)


def frames_of(face):
    record = game.GAME_DATA_CATALOG._decode_section(game.GAME_DATA_CATALOG.raw_characters[str(face)])
    return {name: [row["body"] for row in record[name].values()] for name in FRAME_COUNTS}


class SusanooFullBodyTests(unittest.TestCase):
    def test_every_animation_keeps_its_frame_count(self):
        for face in FACES:
            counts = {name: len(bodies) for name, bodies in frames_of(face).items()}
            self.assertEqual(counts, FRAME_COUNTS, face)

    def test_every_frame_picture_is_in_the_face_file(self):
        for face in FACES:
            raw = (SWF_DIR / f"Char_{face}.swf").read_bytes()
            text = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw
            names = {body["value"]["className"] for bodies in frames_of(face).values() for body in bodies}
            self.assertEqual([n for n in names if n.encode() not in text], [], face)

    def test_the_files_are_not_blown_up_pictures(self):
        for face in FACES:
            self.assertLess((SWF_DIR / f"Char_{face}.swf").stat().st_size, MAX_SWF_BYTES, face)


if __name__ == "__main__":
    unittest.main()
