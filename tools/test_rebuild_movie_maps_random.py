"""Rebuilding the movie dungeons' maps from the generator: 28 different maps, everything the dungeons depend on kept, and the new records read back clean."""
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))
import add_random_maps as writer  # noqa: E402
import build_fire_temple_gameplay as story  # noqa: E402
import random_map_generator as generator  # noqa: E402
import rebuild_movie_maps_random as rebuild  # noqa: E402


class RebuildMovieMapsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        live = story.LIVE
        manifest = json.loads((live / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
        if rebuild.MARKER in manifest["projectOverlays"]:
            raise unittest.SkipTest("already rebuilt in the live data")
        cls.plans = rebuild.all_plans()
        cls.data, cls.manifest, cls.swfs, cls.generated, cls.old = rebuild.patch((live / "dat/GameData.dat").read_bytes(), manifest)

    def test_28_maps_are_rebuilt_with_different_structures(self):
        self.assertEqual((len(self.generated), len({generator.signature(each) for each in self.generated.values()})), (28, 28))

    def test_the_new_records_read_back_clean(self):
        plans = [writer.RandomMapPlan(plan.map_id, "", self.generated[plan.map_id].spec) for plan in self.plans]
        self.assertEqual(writer.read_back_problems(self.data, plans, self.generated), [])

    def test_ids_portals_bosses_background_and_level_are_kept(self):
        self.assertEqual(rebuild.kept_problems(self.data, self.plans, self.old), [])

    def test_each_movie_gets_its_own_scenery_set(self):
        self.assertEqual(len(self.swfs), 56)

    def test_rebuilding_twice_is_refused(self):
        with self.assertRaises(ValueError):
            rebuild.patch(self.data, self.manifest)


if __name__ == "__main__":
    unittest.main()
