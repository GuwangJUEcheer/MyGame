"""Gift-pack drops: the rules, the live configuration, and a kill through the real reward flow."""
import json
import random
import unittest
from pathlib import Path
from unittest.mock import patch

import fake_flash_server as game
import test_monster_rewards as rewards
from pack_drops import PackDropRules

PROJECT = Path(__file__).resolve().parents[1] / "www" / "editor_workspace" / "project.json"
ORDINARY_MONSTER = 1_000_049      # 岩甲土蛊, level ~100
WORLD_BOSS = 2_100_003            # a field Boss


def rules_config(**overrides):
    config = {
        "pools": {"b_low": [1], "b_high": [2], "a_pool": [3], "s_pool": [4], "ss_pool": [5], "empty": []},
        "normal": [
            {"minLevel": 1, "maxLevel": 39, "bPerMillion": 1_000_000, "aPerMillion": 0, "bPool": "b_low", "aPool": "a_pool"},
            {"minLevel": 40, "maxLevel": 200, "bPerMillion": 1_000_000, "aPerMillion": 1_000_000, "bPool": "b_high", "aPool": "a_pool"},
        ],
        "elite": {"multiplier": 4, "sMinLevel": 120, "sPerMillion": 1_000_000, "sPool": "s_pool"},
        "boss": {"late": {"aPer10000": 3_000, "sPer10000": 2_000, "ssPer10000": 1_000, "aPool": "a_pool", "sPool": "s_pool", "ssPool": "ss_pool"}},
        "bossClassByTemplate": {"77": "late"},
    }
    config.update(overrides)
    return config


def live_rules():
    return json.loads(PROJECT.read_text(encoding="utf-8"))["overrides"]["balance_rules"]["monster_drops"]


class MonsterPackTests(unittest.TestCase):
    def setUp(self):
        self.rules, self.rng = PackDropRules(rules_config()), random.Random(5)

    def test_levels_below_and_at_the_band_edge_use_their_own_band(self):
        self.assertEqual([self.rules.monster_pack(level, self.rng) for level in (39, 40)], [1, 3])

    def test_a_level_outside_every_band_drops_nothing(self):
        self.assertIsNone(self.rules.monster_pack(201, self.rng))

    def test_one_kill_gives_the_a_pack_and_never_both(self):
        self.assertEqual({self.rules.monster_pack(100, self.rng) for _ in range(50)}, {3})

    def test_an_empty_or_missing_table_drops_nothing(self):
        self.assertEqual([PackDropRules(None).monster_pack(100, self.rng), PackDropRules({}).monster_pack(100, self.rng)], [None, None])

    def test_an_empty_pool_never_pays(self):
        config = rules_config(normal=[{"minLevel": 1, "maxLevel": 200, "bPerMillion": 1_000_000, "aPerMillion": 0, "bPool": "empty"}])
        self.assertIsNone(PackDropRules(config).monster_pack(100, self.rng))

    def test_an_elite_of_level_120_can_drop_the_s_pack_and_a_plain_monster_cannot(self):
        self.assertEqual((self.rules.monster_pack(120, self.rng, elite=True), self.rules.monster_pack(120, self.rng)), (4, 3))

    def test_a_below_threshold_elite_has_no_s_pack(self):
        self.assertEqual(self.rules.monster_pack(119, self.rng, elite=True), 3)

    def test_an_elite_has_four_times_the_chance(self):
        config = rules_config(normal=[{"minLevel": 1, "maxLevel": 200, "bPerMillion": 100_000, "aPerMillion": 0, "bPool": "b_low"}])
        rules = PackDropRules(config)
        plain = sum(rules.monster_pack(100, random.Random(i)) is not None for i in range(20_000))
        elite = sum(rules.monster_pack(100, random.Random(i), elite=True) is not None for i in range(20_000))
        self.assertAlmostEqual(elite / plain, 4, delta=0.5)

    def test_a_double_event_doubles_the_chance_once(self):
        config = rules_config(normal=[{"minLevel": 1, "maxLevel": 200, "bPerMillion": 10_000, "aPerMillion": 0, "bPool": "b_low"}])
        rules = PackDropRules(config)
        base = sum(rules.monster_pack(100, random.Random(i)) is not None for i in range(20_000))
        doubled = sum(rules.monster_pack(100, random.Random(i), rate_multiplier=2.0) is not None for i in range(20_000))
        self.assertAlmostEqual(doubled / base, 2, delta=0.3)


class BossPackTests(unittest.TestCase):
    def test_boss_draw_is_exclusive_and_matches_its_chances(self):
        rules, rng = PackDropRules(rules_config()), random.Random(9)
        draws = [rules.boss_pack(77, rng) for _ in range(100_000)]
        shares = {pool: draws.count(pool) / len(draws) for pool in (5, 4, 3, None)}
        self.assertEqual({k: round(v, 2) for k, v in shares.items()}, {5: 0.10, 4: 0.20, 3: 0.30, None: 0.40})

    def test_an_empty_ss_pool_pays_nothing_and_does_not_take_a_slice(self):
        config = rules_config()
        config["boss"]["late"]["ssPool"] = "empty"
        rng = random.Random(9)
        draws = [PackDropRules(config).boss_pack(77, rng) for _ in range(50_000)]
        self.assertEqual((5 in draws, round(draws.count(4) / len(draws), 2), round(draws.count(3) / len(draws), 2)), (False, 0.20, 0.30))

    def test_a_boss_without_a_class_drops_no_pack(self):
        self.assertIsNone(PackDropRules(rules_config()).boss_pack(78, random.Random(1)))


class HiddenMapTests(unittest.TestCase):
    TABLE = {"tier": "稀有", "bPerMillion": 500_000, "aPerMillion": 300_000, "sPerMillion": 100_000, "bPool": "b_low", "aPool": "a_pool", "sPool": "s_pool"}

    def rules(self):
        return PackDropRules(rules_config(hidden={"30001": self.TABLE}))

    def test_a_hidden_map_draw_is_exclusive_and_the_better_pack_comes_first(self):
        rng, rules = random.Random(3), self.rules()
        draws = [rules.hidden_pack(30001, rng) for _ in range(100_000)]
        shares = {pool: round(draws.count(pool) / len(draws), 2) for pool in (4, 3, 1, None)}
        self.assertEqual(shares, {4: 0.10, 3: 0.30, 1: 0.50, None: 0.10})

    def test_a_map_without_a_table_drops_nothing_and_is_not_hidden(self):
        rules = self.rules()
        self.assertEqual((rules.hidden_pack(30002, random.Random(1)), rules.is_hidden_map(30002), rules.is_hidden_map(None)), (None, False, False))

    def test_a_kill_inside_the_hidden_map_pays_a_pack_even_though_it_is_an_instance(self):
        session = rewards.session(1)
        session.active_copy_id = 30001
        table = dict(self.TABLE, bPerMillion=1_000_000, aPerMillion=0, sPerMillion=0)
        config = dict(game.GAME_DATA_CATALOG._balance_monster_drops(), packDrops=rules_config(hidden={"30001": table}))
        with patch.object(game.GAME_DATA_CATALOG, "_balance_monster_drops", return_value=config):
            self.assertIn(1, {drop.item_id for drop in rewards.kill(session, ORDINARY_MONSTER)})

    def test_the_live_hidden_maps_get_better_with_their_tier(self):
        hidden = live_rules()["packDrops"]["hidden"]
        chance = {tier: sum(h["bPerMillion"] + h["aPerMillion"] + h["sPerMillion"] for h in hidden.values() if h["tier"] == tier) for tier in ("普通", "优秀", "稀有")}
        count = {tier: sum(h["tier"] == tier for h in hidden.values()) for tier in chance}
        average = {tier: chance[tier] / count[tier] for tier in chance}
        self.assertTrue(average["普通"] < average["优秀"] < average["稀有"])


PIECES = {(5, 5), (4, 7), (4, 8), (4, 9), (4, 10)}      # (aptitude, stars): orange +5, purple +7 to +10


class HiddenBossEquipmentTests(unittest.TestCase):
    RULE = {"orangePercent": 30, "orangeStars": 5, "purpleStars": [7, 8, 9, 10]}
    CAVE_BOSS = 5_700_001

    def config(self, rule):
        table = {"tier": "普通", "bPerMillion": 0, "aPerMillion": 0, "sPerMillion": 0, "bPool": "", "aPool": "", "sPool": ""}
        if rule is not None:
            table["bossEquipment"] = rule
        return dict(game.GAME_DATA_CATALOG._balance_monster_drops(), packDrops=rules_config(hidden={"10001": table}))

    def kill_in_the_cave(self, rule, seed=1, template=CAVE_BOSS):
        session = rewards.session(seed)
        session.active_copy_id = 10001
        session.treasure_reward_multiplier = 1
        with patch.object(game.GAME_DATA_CATALOG, "_balance_monster_drops", return_value=self.config(rule)):
            drops = rewards.kill(session, template)
        return [drop for drop in drops if drop.inventory_item is not None]

    def test_the_rule_is_thirty_percent_orange_plus_five_else_purple_seven_to_ten(self):
        rules, rng = PackDropRules(self.config(self.RULE)["packDrops"]), random.Random(4)
        draws = [rules.hidden_boss_equipment(10001, rng) for _ in range(60_000)]
        shares = {draw: round(draws.count(draw) / len(draws), 1) for draw in PIECES}
        self.assertEqual((shares, set(draws)), ({(5, 5): 0.3, (4, 7): 0.2, (4, 8): 0.2, (4, 9): 0.2, (4, 10): 0.2}, PIECES))

    def test_a_map_without_the_rule_gives_none(self):
        self.assertIsNone(PackDropRules(self.config(None)["packDrops"]).hidden_boss_equipment(10001, random.Random(1)))
        self.assertIsNone(PackDropRules(self.config(self.RULE)["packDrops"]).hidden_boss_equipment(None, random.Random(1)))

    def test_the_boss_drops_a_graded_piece_for_the_character_and_one_for_the_pet(self):
        pieces = self.kill_in_the_cave(self.RULE)
        items = [piece.inventory_item for piece in pieces]
        self.assertEqual((len(items), game.GAME_DATA_CATALOG.is_equipment_item(items[0].item_id), game.GAME_DATA_CATALOG.get_pet_equipment_definition(items[1].item_id) is not None,
                          all((item.aptitude, item.strength_level) in PIECES for item in items),
                          all(len(item.strength_info) == item.strength_level and item.strength_value > 0 for item in items)), (2, True, True, True, True))

    def test_the_piece_is_of_the_boss_level_and_keeps_its_secondary_lines(self):
        level = game.GAME_DATA_CATALOG.get_monster_definition(self.CAVE_BOSS).level
        candidates = set(game.GAME_DATA_CATALOG.drop_candidates_by_kind(level, True)["equipment"])
        for seed in range(1, 25):
            item = self.kill_in_the_cave(self.RULE, seed)[0].inventory_item
            self.assertIn(item.item_id, candidates)
            self.assertEqual(len(item.plus_attributes) > 0, True)

    def test_two_pieces_never_share_an_id(self):
        ids = {self.kill_in_the_cave(self.RULE, seed)[0].inventory_item.unique_id for seed in range(1, 40)}
        self.assertEqual(len(ids), 39)

    def test_no_rule_no_piece_and_an_ordinary_monster_drops_none(self):
        self.assertEqual((self.kill_in_the_cave(None), self.kill_in_the_cave(self.RULE, template=ORDINARY_MONSTER)), ([], []))

    def test_the_live_hidden_maps_all_carry_the_rule(self):
        hidden = live_rules()["packDrops"]["hidden"]
        self.assertTrue(all(table["bossEquipment"] == self.RULE for copy_id, table in hidden.items() if copy_id != str(game.MICE_BOSS_COPY_ID)))


class WorldBossPetEquipmentTests(unittest.TestCase):
    RULE = {"orangePercent": 15, "orangeStars": 5, "purpleStars": [5, 6, 7]}
    WORLD_BOSS = 2_100_001

    def kill(self, rule, template=WORLD_BOSS, copy_id=None):
        boss = {"aPer10000": 0, "sPer10000": 0, "ssPer10000": 0, "aPool": "", "sPool": "", "ssPool": "", **({"petEquipment": rule} if rule else {})}
        config = dict(game.GAME_DATA_CATALOG._balance_monster_drops(), packDrops=rules_config(boss={"world": boss}, bossClassByTemplate={str(self.WORLD_BOSS): "world"}))
        session = rewards.session(3)
        session.active_copy_id = copy_id
        session.treasure_reward_multiplier = 1
        with patch.object(game.GAME_DATA_CATALOG, "_balance_monster_drops", return_value=config):
            drops = rewards.kill(session, template)
        return [drop.inventory_item for drop in drops if drop.inventory_item is not None and game.GAME_DATA_CATALOG.get_pet_equipment_definition(drop.inventory_item.item_id)]

    def test_a_world_boss_drops_one_graded_piece_of_pet_equipment(self):
        pieces = self.kill(self.RULE)
        self.assertEqual((len(pieces), (pieces[0].aptitude, pieces[0].strength_level) in {(5, 5), (4, 5), (4, 6), (4, 7)}), (1, True))

    def test_no_rule_or_an_unclassed_boss_drops_none(self):
        self.assertEqual((self.kill(None), self.kill(self.RULE, template=ORDINARY_MONSTER)), ([], []))

    def test_every_boss_class_of_the_live_config_carries_the_rule(self):
        classes = live_rules()["packDrops"]["boss"]
        self.assertTrue(all(table["petEquipment"] == self.RULE for table in classes.values()))


class EliteMaterialTests(unittest.TestCase):
    def kills_with_drops(self, elite, multiplier, count=6000):
        session = rewards.session(8)
        config = dict(game.GAME_DATA_CATALOG._balance_monster_drops(), eliteDropMultiplier=multiplier)
        with patch.object(game.GAME_DATA_CATALOG, "_balance_monster_drops", return_value=config):
            ordinary = sum(session._roll_monster_item_drop(ORDINARY_MONSTER, 100, False, elite=elite) is not None for _ in range(count))
        return ordinary

    def test_an_elite_drops_ordinary_items_more_often_than_a_plain_monster(self):
        plain, elite = self.kills_with_drops(False, 3), self.kills_with_drops(True, 3)
        self.assertGreater(elite / plain, 1.5)

    def test_the_multiplier_does_nothing_for_a_plain_monster_and_one_means_no_bonus(self):
        self.assertAlmostEqual(self.kills_with_drops(False, 3) / self.kills_with_drops(False, 1), 1, delta=0.1)

    def test_the_multiplier_is_read_from_the_live_rules(self):
        self.assertEqual(live_rules()["eliteDropMultiplier"], 3)


class BossThemeTests(unittest.TestCase):
    def rows(self, template_id):
        return [row for row in live_rules()["specialDrops"][str(template_id)] if row.get("source") == "designed-boss-theme-v1"]

    def test_each_boss_pays_the_material_it_is_known_for(self):
        expected = {2_100_008: 16_000_037, 2_100_009: 16_000_062, 2_100_073: 11_010_002, 2_100_023: 11_010_101, 2_100_022: 11_010_077}
        for template_id, item_id in expected.items():
            self.assertIn(item_id, [row["itemId"] for row in self.rows(template_id)], template_id)

    def test_every_theme_row_names_a_real_item_and_a_sane_chance(self):
        for template_id, table in live_rules()["specialDrops"].items():
            for row in table:
                if row.get("source") == "designed-boss-theme-v1":
                    self.assertIsNotNone(game.GAME_DATA_CATALOG.get_item_definition(row["itemId"]), row)
                    self.assertTrue(0 < row["prob10000"] <= 10_000 and 1 <= row["minCount"] <= row["maxCount"], row)


class LiveConfigurationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.config = live_rules()["packDrops"]
        cls.catalog = game.GAME_DATA_CATALOG

    def pool_ids(self):
        return {pack_id for ids in self.config["pools"].values() for pack_id in ids}

    def test_every_pool_pack_exists_and_is_a_pack(self):
        kinds = {self.catalog.get_item_definition(i).section for i in self.pool_ids()}
        self.assertEqual(kinds, {"LiBao"})

    def test_no_growth_pack_is_in_any_pool(self):
        self.assertEqual([i for i in self.pool_ids() if "成长礼包" in self.catalog.get_item_definition(i).name], [])

    def test_no_pool_pack_opens_into_money_coupons_or_modelless_cards(self):
        import sys
        sys.path.insert(0, str(Path(__file__).resolve().parent / "balance_design"))
        import drop_economy_design as design
        bad = {}
        for pack_id in self.pool_ids():
            contents, _ = design.expand(pack_id)
            offenders = [i for i in contents if design.system_of(i) == "货币" or i in game.MODELLESS_TRANSFORM_CARD_IDS]
            if offenders:
                bad[pack_id] = offenders
        self.assertEqual(bad, {})

    def test_the_unaudited_ss_pool_is_empty(self):
        self.assertEqual(self.config["pools"]["ss_audited"], [])

    def test_the_bands_cover_levels_1_to_200_without_gap_or_overlap(self):
        edges = [(band["minLevel"], band["maxLevel"]) for band in self.config["normal"]]
        self.assertEqual([edges[0][0], edges[-1][1]] + [b - a for (_, a), (b, _) in zip(edges, edges[1:])], [1, 200] + [1] * 9)

    def test_later_bands_never_drop_less_value_than_earlier_ones(self):
        chances = [band["bPerMillion"] + band["aPerMillion"] for band in self.config["normal"]]
        self.assertEqual(chances, sorted(chances))

    def test_every_boss_class_named_by_a_template_has_a_table(self):
        self.assertLessEqual(set(self.config["bossClassByTemplate"].values()), set(self.config["boss"]))

    def test_a_ten_thousand_kill_simulation_matches_the_configured_chance(self):
        band = next(b for b in self.config["normal"] if b["minLevel"] <= 150 <= b["maxLevel"])
        rules, rng, kills = PackDropRules(self.config), random.Random(2024), 400_000
        packs = sum(rules.monster_pack(150, rng) is not None for _ in range(kills))
        configured = (band["aPerMillion"] + (1 - band["aPerMillion"] / 1e6) * band["bPerMillion"]) / 1e6
        self.assertAlmostEqual(packs / kills, configured, delta=4 * (configured / kills) ** 0.5 + 1e-5)

    def test_each_tail_boss_pays_its_own_soul_every_kill(self):
        rows = live_rules()["specialDrops"]
        souls = {template: [r for r in rows[str(template)] if r.get("source") == "designed-tail-soul-v1"] for template in (2_100_140, 2_100_141, 2_100_145, 6_000_000)}
        self.assertEqual({t: (r[0]["itemId"], r[0]["prob10000"]) for t, r in souls.items()},
                         {2_100_140: (16_000_150, 10_000), 2_100_141: (16_000_151, 10_000), 2_100_145: (16_000_178, 10_000), 6_000_000: (16_000_210, 10_000)})

    def test_the_soul_of_every_tail_can_be_dropped_by_a_boss(self):
        rows = live_rules()["specialDrops"]
        dropped = {r["itemId"] for table in rows.values() for r in table if r.get("source") == "designed-tail-soul-v1"}
        fusion_souls = {int(selection.target_pet_id()) for selection in game.PetSoulFusionSelection}
        needed = {game.GAME_DATA_CATALOG.get_pet_evolution_config(pet)["needItemId"] for pet in fusion_souls}
        self.assertEqual(needed - dropped, set())


class YuanbaoAndGrowthTests(unittest.TestCase):
    def test_the_yuanbao_rule_constants_are_unchanged(self):
        self.assertEqual((game.MONSTER_YUANBAO_CHANCE_PER_10K, game.MONSTER_YUANBAO_LEVEL_STEP, game.MONSTER_YUANBAO_STEP, game.MONSTER_YUANBAO_MUTANT_MULTIPLIER), (500, 15, 5, 5))

    def test_a_level_100_monster_pays_yuanbao_in_the_original_range_five_percent_of_the_time(self):
        session = rewards.session(3)
        monster = game.MonsterState(template_id=ORDINARY_MONSTER, max_hp=1, hp=0)
        definition = game.GAME_DATA_CATALOG.get_monster_definition(ORDINARY_MONSTER)
        paid = [session._roll_monster_yuanbao(monster, definition) for _ in range(40_000)]
        step = (definition.level - 1) // 15
        positive = [amount for amount in paid if amount]
        self.assertEqual((round(len(positive) / len(paid), 2), min(positive) >= max(1, step * 5), max(positive) <= (step + 1) * 5), (0.05, True, True))


class KillFlowTests(unittest.TestCase):
    """A kill through the real reward flow; the chances are forced to 100% so the rule, not luck, is tested."""

    def config(self, **pack_overrides):
        config = dict(game.GAME_DATA_CATALOG._balance_monster_drops())
        config["packDrops"] = rules_config(**pack_overrides)
        return config

    def kill(self, template_id, config, **flags):
        session = rewards.session(1)
        session.WORLD_BOSS_MUTANT_CHANCE_PER_10K = 0
        with patch.object(game.GAME_DATA_CATALOG, "_balance_monster_drops", return_value=config):
            return {drop.item_id for drop in rewards.kill(session, template_id, **flags)}

    def test_an_ordinary_open_world_kill_can_drop_a_pack(self):
        self.assertIn(3, self.kill(ORDINARY_MONSTER, self.config()))

    def test_a_pack_is_dropped_once_per_kill(self):
        session = rewards.session(1)
        with patch.object(game.GAME_DATA_CATALOG, "_balance_monster_drops", return_value=self.config()):
            drops = rewards.kill(session, ORDINARY_MONSTER)
        self.assertEqual(sum(drop.item_id in (2, 3) for drop in drops), 1)

    def test_a_summoned_monster_drops_no_pack(self):
        self.assertTrue({1, 2, 3, 4}.isdisjoint(self.kill(ORDINARY_MONSTER, self.config(), summoned_by_boss_reel=True)))

    def test_a_kill_inside_an_instance_drops_no_pack(self):
        session = rewards.session(1)
        session.active_copy_id = 2
        with patch.object(game.GAME_DATA_CATALOG, "_balance_monster_drops", return_value=self.config()):
            items = {drop.item_id for drop in rewards.kill(session, ORDINARY_MONSTER)}
        self.assertTrue({1, 2, 3, 4}.isdisjoint(items))

    def test_a_world_boss_pack_follows_its_class_table(self):
        config = self.config(bossClassByTemplate={str(WORLD_BOSS): "late"})
        config["packDrops"]["boss"]["late"] = {"aPer10000": 10_000, "sPer10000": 0, "ssPer10000": 0, "aPool": "a_pool", "sPool": "s_pool", "ssPool": "empty"}
        self.assertIn(3, self.kill(WORLD_BOSS, config))

    def test_a_boss_of_an_unlisted_class_drops_no_pack(self):
        self.assertTrue({1, 2, 3, 4, 5}.isdisjoint(self.kill(WORLD_BOSS, self.config(bossClassByTemplate={}))))

    def test_a_mutant_boss_adds_no_pack_on_top_of_its_own_rewards(self):
        config = self.config(bossClassByTemplate={str(WORLD_BOSS): "late"})
        self.assertTrue({1, 2, 3, 4, 5}.isdisjoint(self.kill(WORLD_BOSS, config, world_boss_mutant=True)))

    def test_with_no_pack_table_the_kill_is_unchanged(self):
        config = dict(game.GAME_DATA_CATALOG._balance_monster_drops())
        config.pop("packDrops", None)
        self.assertTrue({1, 2, 3, 4}.isdisjoint(self.kill(ORDINARY_MONSTER, config)))


if __name__ == "__main__":
    unittest.main()


class HiddenMapLootTests(unittest.TestCase):
    def test_pet_equipment_candidates_are_one_tier_of_pet_gear(self):
        candidates = game.GAME_DATA_CATALOG.pet_equipment_candidates(100)
        stages = {game.GAME_DATA_CATALOG.get_pet_equipment_definition(item_id).stage for item_id in candidates}
        self.assertEqual((len(stages), len(candidates)), (1, 4))

    def test_graded_equipment_can_be_pet_gear(self):
        session = game.FakeFlashSession.__new__(game.FakeFlashSession)
        session.random = __import__("random").Random(1)
        item = session._new_graded_equipment(2_010_060, 5, 5)
        self.assertEqual((item.aptitude, item.strength_level), (5, 5))
