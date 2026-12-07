"""The random map generator: the same seed gives the same map, every seed gives a playable map of 3-4 parts and 3-4 layers, seeds differ in structure, and the checks catch a broken map."""
import dataclasses
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))
import random_map_generator as generator  # noqa: E402
from random_map_generator import RandomMapSpec, generate, problems, reachable_platforms, signature  # noqa: E402

SEEDS = range(1, 61)


class RandomMapGeneratorTests(unittest.TestCase):
    def test_same_seed_gives_the_same_map(self):
        first, second = generate(RandomMapSpec(7)), generate(RandomMapSpec(7))
        self.assertEqual((signature(first), first.layout.spots), (signature(second), second.layout.spots))

    def test_every_seed_gives_a_playable_map_of_3_or_4_parts_and_layers(self):
        for seed in SEEDS:
            result = generate(RandomMapSpec(seed))
            self.assertEqual(problems(result), [], f"seed {seed}")
            self.assertIn(len(result.parts), (3, 4))
            self.assertIn(result.layers, (3, 4))

    def test_the_spec_can_fix_parts_and_layers(self):
        result = generate(RandomMapSpec(5, parts=4, layers=4))
        self.assertEqual((len(result.parts), result.layers), (4, 4))

    def test_seeds_differ_in_layers_parts_mirroring_and_ladders(self):
        maps = [generate(RandomMapSpec(seed)) for seed in SEEDS]
        self.assertGreaterEqual(len({signature(each) for each in maps}), 55)
        self.assertEqual({each.layers for each in maps}, {3, 4})
        self.assertEqual({len(each.parts) for each in maps}, {3, 4})
        self.assertEqual({part.mirrored for each in maps for part in each.parts}, {True, False})

    def test_ground_reaches_every_platform(self):
        result = generate(RandomMapSpec(3))
        self.assertEqual(reachable_platforms(result), set(result.tiers))

    def test_a_missing_ladder_is_reported_as_unreachable(self):
        result = generate(RandomMapSpec(3))
        orphan = result.links[-1].upper
        result.links[:] = [link for link in result.links if orphan not in (link.upper, link.lower)]
        self.assertTrue(any("cannot be reached" in message for message in problems(result)))

    def test_a_ladder_off_its_platform_is_reported(self):
        result = generate(RandomMapSpec(3))
        ladders = result.layout.ladders
        ladders[0] = dataclasses.replace(ladders[0], x=ladders[0].x + 400)
        self.assertTrue(problems(result))

    def test_a_platform_off_the_tile_grid_is_reported(self):
        result = generate(RandomMapSpec(3))
        platforms = result.layout.platforms
        platforms[1] = dataclasses.replace(platforms[1], right=platforms[1].right + 7)
        self.assertTrue(any("tiles can have" in message for message in problems(result)))

    def test_templates_use_tile_aligned_widths_and_ladders_inside_their_platforms(self):
        for template in generator.TEMPLATES:
            for ledge in template.ledges:
                self.assertEqual(generator.snap_width(ledge.width)[1], ledge.width, template.key)
            for rung in template.rungs:
                for index in (rung.upper, rung.lower):
                    if index != generator.GROUND:
                        ledge = template.ledges[index]
                        self.assertTrue(ledge.left + generator.LADDER_EDGE_MARGIN <= rung.x <= ledge.left + ledge.width - generator.LADDER_EDGE_MARGIN, template.key)


if __name__ == "__main__":
    unittest.main()
