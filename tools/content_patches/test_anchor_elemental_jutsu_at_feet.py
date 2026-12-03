import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import fake_flash_server as server
from anchor_elemental_jutsu_at_feet import ELEMENTAL_IDS, FEET_MARGIN, SKILL_DIR, class_heights


class FeetAnchorTests(unittest.TestCase):
    def test_every_elemental_effect_frame_stands_on_the_ground(self):
        table = server.GAME_DATA_CATALOG._decode_section(server.GAME_DATA_CATALOG.raw_skill_sections["000"])["skill"]
        gaps = set()
        for skill_id in ELEMENTAL_IDS:
            heights = class_heights(SKILL_DIR / f"Skill_000_skill_{skill_id:07d}_hit_0.swf")
            for frame in table[f"{skill_id:07d}"]["effect"].values():
                if isinstance(frame, dict) and "origin" in frame:
                    gaps.add(heights[frame["value"]["className"]] - frame["origin"]["y"])
        self.assertEqual(gaps, {FEET_MARGIN})
