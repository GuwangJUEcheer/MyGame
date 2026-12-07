"""The asset pipeline indexes SWFs incrementally, links game objects to resources and stores exports once."""
from pathlib import Path
import struct
import tempfile
import os
import unittest

import amf3
import fake_flash_server as game
from asset_pipeline.config import PipelinePaths
from asset_pipeline.export_store import ExportStore
from asset_pipeline.links import build_links
from asset_pipeline.manifest import duplicate_groups, refresh_manifest, write_manifest
from asset_pipeline.query import ResourceIndex, same_id
from asset_pipeline.swf_scanner import base_name, numeric_ids_of


def tiny_swf(frames: int = 1) -> bytes:
    body = b"\x00" + struct.pack("<HH", 24 * 256, frames) + b"\x00\x00"  # empty RECT, frame rate, frame count, End tag
    return b"FWS" + bytes([10]) + struct.pack("<I", 8 + len(body)) + body


def make_paths(root: Path) -> PipelinePaths:
    return PipelinePaths(root=root, swf_root=root / "swf", gamedata=root / "GameData.dat", manifest_dir=root / "manifest",
                         exported_dir=root / "exported", cache_dir=root / "cache", ffdec_jar=root / "ffdec.jar", java_candidates=())


class FakeGameData:
    def __init__(self, root):
        self.root = root

    def section_names(self):
        return list(self.root)

    def records(self, section):
        return iter(self.root[section].items())


class NamingTests(unittest.TestCase):
    def test_server_and_pipeline_share_one_amf3_reader(self):
        self.assertIs(game.Amf3Reader, amf3.Amf3Reader)

    def test_copy_suffixes_are_stripped_to_the_name_the_game_uses(self):
        self.assertEqual(base_name("Skill_200_skill_2001003_effect[1] (2)"), "Skill_200_skill_2001003_effect")

    def test_numeric_ids_skip_the_category_prefix(self):
        self.assertEqual(numeric_ids_of("Skill_200_skill_2001003_effect"), ["200", "2001003"])

    def test_zero_padded_ids_match_plain_ids(self):
        self.assertTrue(same_id("01210441", "1210441"))


class ManifestTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.paths = make_paths(Path(self.temp.name))
        (self.paths.swf_root / "Mob").mkdir(parents=True)
        (self.paths.swf_root / "Mob" / "Mob_1.swf").write_bytes(tiny_swf())
        (self.paths.swf_root / "Mob" / "Mob_1[1].swf").write_bytes(tiny_swf())

    def refresh(self):
        rows, scan = refresh_manifest(self.paths)
        write_manifest(self.paths, rows, scan)
        return rows, scan

    def test_second_scan_finds_nothing_to_reread(self):
        self.refresh()
        _, scan = self.refresh()
        self.assertEqual((len(scan.unchanged), scan.dirty), (2, False))

    def test_rewritten_swf_is_reported_as_changed(self):
        self.refresh()
        swf = self.paths.swf_root / "Mob" / "Mob_1.swf"
        swf.write_bytes(tiny_swf(frames=2))
        later = swf.stat().st_mtime + 10        # a quick rewrite can keep the same timestamp, which the scan cache would take as unchanged
        os.utime(swf, (later, later))
        _, scan = self.refresh()
        self.assertEqual(scan.changed, ["Mob/Mob_1.swf"])

    def test_identical_swfs_are_grouped_as_duplicates(self):
        rows, _ = self.refresh()
        self.assertEqual(len(duplicate_groups(rows)), 1)


class LinkTests(unittest.TestCase):
    def setUp(self):
        self.data = FakeGameData({
            "Mob": {"5300000": {"info": {"link": 1000001}}, "5300001": {"info": {}}},
            "Skill": {"200": {"skill": {"2001003": {"effect": {"0": {"value": {"swfName": "Skill_200_fx"}}}}}}},
            "Map1": {"100": {"back": {"0": {"bS": "forest"}}}},
            "Back": {"forest": {"back": {"0": {"value": {"swfName": "Back_forest_back_0"}}}}},
        })
        self.links = build_links(self.data, {"Map_100"})
        self.index = ResourceIndex([], self.links)

    def test_monster_model_comes_from_its_link_field(self):
        self.assertEqual([l["swf"] for l in self.index.resources_of_object("Mob", "5300000")], ["Mob_1000001"])

    def test_monster_without_link_has_no_invented_model(self):
        self.assertEqual(self.index.resources_of_object("Mob", "5300001"), [])

    def test_skill_effect_is_found_by_the_skill_id_inside_its_group(self):
        self.assertEqual([l["swf"] for l in self.index.resources_of_object("Skill", "2001003")], ["Skill_200_fx"])

    def test_map_links_its_own_swf_and_its_background(self):
        swfs = {l["swf"] for l in self.index.resources_of_object("Map", "100")}
        self.assertEqual(swfs, {"Map_100", "Back_forest_back_0"})

    def test_resource_leads_back_to_its_owner(self):
        owners = self.index.owners_of("Skill_200_fx")
        self.assertEqual([(o["object_type"], o["object_id"]) for o in owners], [("Skill", "2001003")])


class ExportStoreTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.store = ExportStore(make_paths(self.root))

    def source(self, name: str, content: bytes) -> Path:
        path = self.root / "src" / name
        path.parent.mkdir(exist_ok=True)
        path.write_bytes(content)
        return path

    def test_identical_content_is_stored_once_and_both_keys_resolve(self):
        self.store.ingest("images/A/a.swf/1.png", self.source("1.png", b"same"), move=False)
        self.store.ingest("images/B/b.swf/9.png", self.source("9.png", b"same"), move=False)
        self.assertEqual(self.store.path_of("images/B/b.swf/9.png"), self.root / "exported" / "images/A/a.swf/1.png")
        self.assertFalse((self.root / "exported" / "images/B/b.swf/9.png").exists())

    def test_replacing_the_stored_copy_keeps_aliases_readable(self):
        self.store.ingest("images/A/a.swf/1.png", self.source("1.png", b"same"), move=False)
        self.store.ingest("images/B/b.swf/9.png", self.source("9.png", b"same"), move=False)
        self.store.release("images/A/a.swf/")
        self.assertEqual(self.store.path_of("images/B/b.swf/9.png").read_bytes(), b"same")

    def test_index_survives_a_reload(self):
        self.store.ingest("images/A/a.swf/1.png", self.source("1.png", b"x"), move=False)
        self.store.save()
        self.assertIn("images/A/a.swf/1.png", ExportStore(make_paths(self.root)).files)


if __name__ == "__main__":
    unittest.main()
