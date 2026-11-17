"""Check the real model-painted SWFs and AMF candidates without player sessions."""
import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))
import build_iwagakure_art as art


class IwagakureArtTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.before = art.fields(art.amf.Parser((art.ART / "baseline/GameData.dat").read_bytes()).value())
        cls.after = art.fields(art.amf.Parser((art.CANDIDATE / "dat/GameData.dat").read_bytes()).value())
        cls.exports = {}

    def resolve(self, value):
        value = art.fields(value)
        name = value["swfName"]
        if name not in self.exports:
            category = name.split("_", 1)[0]
            path = art.CANDIDATE / f"swf/{category}/{name}.swf"
            if not path.exists():
                path = art.LIVE / f"swf/{category}/{name}.swf"
            self.exports[name] = art.art_from_swf(path.read_bytes())
        self.assertIn(value["className"], self.exports[name])
        return self.exports[name][value["className"]]

    def test_shared_resources_gameplay_and_map_geometry_are_preserved(self):
        self.assertTrue(all(art.verify(self.before, self.after).values()))

    def test_every_monster_action_preserves_original_frame_count_and_timing(self):
        for mob_id, *_ in art.MOBS:
            original = art.fields(art.unpack(art.fields(self.before["Mob"])[str(mob_id)]))
            updated = art.fields(art.unpack(art.fields(self.after["Mob"])[str(mob_id)]))
            self.assertEqual(set(original), set(updated))
            for action, frames in original.items():
                if action == "info":
                    continue
                old, new = art.fields(frames), art.fields(updated[action])
                self.assertEqual(set(old), set(new), (mob_id, action))
                for index in old:
                    self.assertEqual(art.fields(old[index]).get("delay") or 100,
                                     art.fields(new[index])["delay"], (mob_id, action, index))

    def test_every_monster_has_new_transparent_animated_frames_and_portrait(self):
        for mob_id, _, name, *_ in art.MOBS:
            definition = art.fields(art.unpack(art.fields(self.after["Mob"])[str(mob_id)]))
            for action, frames in definition.items():
                if action == "info":
                    continue
                pixels = set()
                for frame in art.fields(frames).values():
                    image = self.resolve(art.fields(frame)["value"])
                    self.assertEqual(image.getchannel("A").getextrema(), (0, 255))
                    self.assertLessEqual(max(image.size), 300)
                    pixels.add(art.digest(image.tobytes()))
                if action in ("stand", "move", "attack1", "die1"):
                    self.assertGreater(len(pixels), 1, (name, action))
            image = self.resolve(art.fields(art.fields(definition["info"])["portrait"])["value"])
            self.assertEqual(image.size, (62, 62))

    def test_all_four_backdrops_resolve_and_cover_camera_extremes(self):
        for map_id, _, _, _ in art.MAPS:
            data = art.fields(art.unpack(art.fields(self.after["Map1"])[str(map_id)]))
            info = art.fields(data["info"])
            backs = art.fields(data["back"])
            self.assertEqual(set(backs), {"0"})
            back = art.fields(backs["0"])
            definition = art.fields(art.fields(art.unpack(art.fields(self.after["Back"])[back["bS"]]))["back"])["0"]
            image = self.resolve(art.fields(definition)["value"])
            self.assertEqual(image.size, (2048, 1366))
            origin = art.fields(art.fields(definition)["origin"])
            # Native MapBackGroup coordinates for 1024x640 viewports, both ends of each map.
            for cx in (info["VRLeft"] + 512, info["VRRight"] - 512):
                for cy in (info["VRTop"] + 640, info["VRBottom"]):
                    left = 512 + back["x"] + (cx - 480) * back["rx"] / 100 - origin["x"]
                    top = 640 + back["y"] + (cy - (back["y"] + 560)) * back["ry"] / 100 - origin["y"]
                    self.assertLessEqual(left, 0)
                    self.assertGreaterEqual(left + image.width, 1024)
                    self.assertLessEqual(top, 0)
                    self.assertGreaterEqual(top + image.height, 640)
            swf_name = art.fields(art.fields(definition)["value"])["swfName"]
            file = art.CANDIDATE / f"swf/Back/{swf_name}.swf"
            self.assertLess(file.stat().st_size, 1_000_000)

    def test_map_tiles_and_decorations_resolve_without_old_sound_village_art(self):
        for map_id, *_ in art.MAPS:
            data = art.fields(art.unpack(art.fields(self.after["Map1"])[str(map_id)]))
            for layer in "01234567":
                values = art.fields(data[layer])
                if art.fields(values["tile"]):
                    self.assertEqual(art.fields(values["info"])["tS"], "iwagakure")
                    tiles = art.fields(art.unpack(art.fields(self.after["Tile"])["iwagakure"]))
                    for entry in art.fields(values["tile"]).values():
                        entry = art.fields(entry)
                        self.resolve(art.fields(art.fields(tiles[entry["u"]])[str(entry["no"])])["value"])
                for entry in art.fields(values["obj"]).values():
                    entry = art.fields(entry)
                    if entry["oS"] == "connect":
                        continue
                    self.assertEqual(entry["oS"], "iwagakure")
                    props = art.fields(art.unpack(art.fields(self.after["Obj"])[entry["oS"]]))
                    frames = art.fields(art.fields(props[entry["l0"]])[entry["l1"]])[entry["l2"]]
                    self.resolve(art.fields(art.fields(frames)["0"])["value"])

    def test_world_boss_entry_is_unique_and_new_list_bitmap_is_loadable(self):
        bosses = art.fields(art.fields(art.unpack(art.fields(self.after["Etc"])["BossWang"]))["boss"])
        self.assertEqual(sum(art.fields(b)["mobid"] == 2100024 for b in bosses.values()), 1)
        effect = art.fields(art.fields(art.unpack(art.fields(self.after["Etc"])["effects"]))["wangBossPic"])
        image = self.resolve(art.fields(effect["11"])["value"])
        self.assertEqual(image.size, (174, 116))

    def test_authority_manifest_matches_and_keeps_previous_overlays(self):
        before = json.loads((art.ART / "baseline/nya211-gamedata-authority.json").read_text(encoding="utf-8"))
        after = json.loads((art.CANDIDATE / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
        self.assertEqual(after["runtimeGameDataSha256"], art.digest((art.CANDIDATE / "dat/GameData.dat").read_bytes()))
        self.assertEqual(after["projectOverlays"], before["projectOverlays"] + [art.OVERLAY])


if __name__ == "__main__":
    unittest.main(verbosity=2)
