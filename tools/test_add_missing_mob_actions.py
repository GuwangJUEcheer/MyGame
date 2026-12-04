import json
import tempfile
import unittest
from pathlib import Path

from content_patches import add_missing_mob_actions as actions

LIVE_MANIFEST = json.loads((actions.LIVE / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
RAW = (actions.LIVE / "dat/GameData.dat").read_bytes()
ITEMS = [item for item in actions.packages() if item.marker(item.records[0]) not in LIVE_MANIFEST["projectOverlays"]]


@unittest.skipUnless(ITEMS, "every sample package is already in the live data")
class AddMissingMobActionsTests(unittest.TestCase):
    def test_patch_then_read_back_finds_no_problem(self):
        data, manifest, swfs = actions.patch(RAW, LIVE_MANIFEST, ITEMS)
        with tempfile.TemporaryDirectory() as folder:
            target = Path(folder)
            (target / "dat").mkdir()
            (target / "dat/GameData.dat").write_bytes(data)
            (target / "nya211-gamedata-authority.json").write_text(json.dumps(manifest), encoding="utf-8")
            for relative, body in swfs.items():
                (target / relative).parent.mkdir(parents=True, exist_ok=True)
                (target / relative).write_bytes(body)
            self.assertEqual(actions.read_back_problems(target, RAW, ITEMS), [])

    def test_read_back_reports_a_missing_swf(self):
        data, manifest, _ = actions.patch(RAW, LIVE_MANIFEST, ITEMS)
        with tempfile.TemporaryDirectory() as folder:
            target = Path(folder)
            (target / "dat").mkdir()
            (target / "dat/GameData.dat").write_bytes(data)
            (target / "nya211-gamedata-authority.json").write_text(json.dumps(manifest), encoding="utf-8")
            self.assertIn("is missing", " ".join(actions.read_back_problems(target, RAW, ITEMS)))

    def test_patch_refuses_an_action_the_record_already_has(self):
        data, manifest, _ = actions.patch(RAW, LIVE_MANIFEST, ITEMS)
        with self.assertRaises(ValueError):
            actions.patch(data, LIVE_MANIFEST, ITEMS)


if __name__ == "__main__":
    unittest.main()
