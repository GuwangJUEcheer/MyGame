"""Writing random maps: the new GameData reads back with consistent footholds, ladders, monsters, scenery, tile set and background, and no existing map is touched."""
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))
import add_random_maps as writer  # noqa: E402
import build_fire_temple_gameplay as story  # noqa: E402
from patch_tsuchikage_model import fields  # noqa: E402


class AddRandomMapsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        live = story.LIVE
        if not (live / "dat/GameData.dat").exists():
            raise unittest.SkipTest("no GameData")
        cls.raw = (live / "dat/GameData.dat").read_bytes()
        manifest = json.loads((live / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
        cls.plans = writer.make_plans("snow", [101, 102, 103], writer.FIRST_MAP_ID)
        cls.data, cls.manifest, cls.swfs, cls.generated = writer.patch(cls.raw, manifest, cls.plans)

    def test_the_written_maps_read_back_without_problems(self):
        self.assertEqual(writer.read_back_problems(self.data, self.plans, self.generated), [])

    def test_only_the_new_maps_are_added_to_the_map_table(self):
        before = set(fields(fields(story.amf.Parser(self.raw).value())["Map1"]))
        after = set(fields(fields(story.amf.Parser(self.data).value())["Map1"]))
        self.assertEqual(after - before, {str(plan.map_id) for plan in self.plans})

    def test_adding_the_same_maps_twice_is_refused(self):
        with self.assertRaises(ValueError):
            writer.patch(self.data, self.manifest, self.plans)


if __name__ == "__main__":
    unittest.main()
