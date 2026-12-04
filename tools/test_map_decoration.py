"""Scenery of a random map: it stays inside its theme, off every ladder, portal, Boss arena and monster spot, and a theme without pictures is reported, not filled."""
import dataclasses
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))
import map_decoration as decoration  # noqa: E402
import map_themes  # noqa: E402
import random_map_generator as generator  # noqa: E402
from random_map_generator import DecorAsset, Placement, RandomMapSpec  # noqa: E402

SMALL = [DecorAsset("sand", "acc", "shazhiguo", "nature", str(n), width, height) for n, (width, height) in enumerate([(76, 38), (111, 165), (180, 87), (341, 230), (150, 59)])]
SEEDS = range(1, 41)


def decorated(seed: int, theme: str = "sand", assets=SMALL):
    result = generator.generate(RandomMapSpec(seed, theme=theme))
    decoration.decorate(result, assets, [])
    return result


class MapDecorationTests(unittest.TestCase):
    def test_decorated_maps_have_no_conflicts_and_keep_the_structure_valid(self):
        for seed in SEEDS:
            result = decorated(seed)
            self.assertEqual((decoration.decor_problems(result), generator.problems(result)), ([], []), f"seed {seed}")
            self.assertTrue(result.decor, f"seed {seed}")

    def test_same_seed_gives_the_same_decoration(self):
        first, second = decorated(9), decorated(9)
        self.assertEqual([(p.asset.name, p.left, p.top) for p in first.decor], [(p.asset.name, p.left, p.top) for p in second.decor])

    def test_decoration_does_not_change_the_structure_of_the_map(self):
        self.assertEqual(generator.signature(decorated(9)), generator.signature(generator.generate(RandomMapSpec(9))))

    def test_a_piece_stands_on_its_platform_line(self):
        result = decorated(4)
        for piece in result.decor:
            self.assertEqual(piece.box[3], result.layout.platforms[piece.platform].y + decoration.SINK)

    def test_a_piece_over_a_ladder_is_reported(self):
        result = decorated(4)
        ladder = result.layout.ladders[0]
        platform = result.layout.platforms[next(link.lower for link in result.links if link.ladder == 0)]
        result.decor.append(Placement(SMALL[0], platform.index, ladder.x - 10, platform.y + decoration.SINK - SMALL[0].height))
        self.assertTrue(any("ladder" in message for message in decoration.decor_problems(result)))

    def test_a_piece_from_another_theme_is_reported(self):
        result = decorated(4)
        stranger = DecorAsset("snow", "acc", "x", "nature", "0", 50, 50)
        result.decor[0] = dataclasses.replace(result.decor[0], asset=stranger)
        self.assertTrue(any("belongs to theme snow" in message for message in decoration.decor_problems(result)))

    def test_monster_spots_stay_off_the_decoration(self):
        for seed in SEEDS:
            result = decorated(seed)
            for spot in result.layout.spots:
                self.assertFalse(any(p.platform == spot.platform and p.left <= spot.x <= p.box[2] for p in result.decor), f"seed {seed}")

    def test_a_theme_without_pictures_stays_bare_and_is_reported(self):
        result = generator.generate(RandomMapSpec(3, theme="snow"))
        decoration.decorate(result, [], ["theme snow has no pools"])
        self.assertEqual((result.decor, result.missing_decor), ([], ["theme snow has no pools"]))

    def test_the_themes_name_only_their_own_pools(self):
        pools = {key: {(pool.l0) for pool in theme.pools} for key, theme in map_themes.THEMES.items()}
        self.assertTrue(pools["fire"].isdisjoint(pools["sand"]))
        self.assertEqual(pools["sand"], {"shazhiguo"})


class ThemeInstallTests(unittest.TestCase):
    def test_installing_the_snow_theme_adds_one_obj_set_with_every_painted_picture(self):
        import json
        import build_fire_temple_gameplay as story
        import install_theme_decor
        from patch_tsuchikage_model import fields, unpack
        live = story.LIVE
        if not (live / "dat/GameData.dat").exists():
            self.skipTest("no GameData")
        manifest = json.loads((live / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
        snow = map_themes.THEMES["snow"]
        data, result, swfs = install_theme_decor.patch((live / "dat/GameData.dat").read_bytes(), manifest, snow)
        groups = fields(fields(unpack(fields(fields(story.amf.Parser(data).value())["Obj"])["rmsnow"]))["decor"])
        self.assertEqual(({group: len(fields(pieces)) for group, pieces in groups.items()}, len(swfs)), ({"plant": 8, "ice": 8}, 16))
        self.assertIn("theme-decor-snow-v1", result["projectOverlays"])


if __name__ == "__main__":
    unittest.main()
