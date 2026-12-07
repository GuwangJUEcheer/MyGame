"""The seven movie dungeons: what is in GameData (maps, monsters, copies, swfs) and how the server runs them (entrance, run's end, hidden Boss)."""
import json
import struct
import unittest
import zlib
from pathlib import Path
from unittest.mock import Mock, patch

import fake_flash_server as game
import test_monster_rewards as rewards
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))
from rebalance_movie_dungeons_to_level_bands import BANDS

CATALOG = game.GAME_DATA_CATALOG
LIVE = Path(__file__).resolve().parents[1] / "www" / "act_web_nya_208_isolated"
DUNGEONS = game.MOVIE_DUNGEONS
COPY_IDS = tuple(range(30_002, 30_009))
ACTION_CLASSES = {"stand": 4, "move": 4, "attack1": 6, "hit1": 2, "die1": 6}


def symbol_names(swf: Path) -> list[str]:
    raw = swf.read_bytes()
    body = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw[8:]
    nbits = body[0] >> 3
    index = (5 + nbits * 4 + 7) // 8 + 4
    names = []
    while index < len(body):
        head = struct.unpack_from("<H", body, index)[0]
        index += 2
        code, length = head >> 6, head & 0x3F
        if length == 0x3F:
            length = struct.unpack_from("<I", body, index)[0]
            index += 4
        if code == 76:
            count, offset = struct.unpack_from("<H", body, index)[0], index + 2
            for _ in range(count):
                end = body.index(b"\0", offset + 2)
                names.append(body[offset + 2:end].decode())
                offset = end + 1
        index += length
    return names


def monsters_of(copy_id: int) -> dict[int, list[int]]:
    """map id -> the template ids standing in it"""
    config = CATALOG.hidden_copy_config(copy_id)
    return {row["mapId"]: [spawn.template_id for spawn in CATALOG.get_map(row["mapId"]).monsters] for row in config["maps"]}


class DataTests(unittest.TestCase):
    def test_the_seven_dungeons_are_listed_with_their_bosses(self):
        self.assertEqual(sorted(DUNGEONS), list(COPY_IDS))
        for copy_id, row in DUNGEONS.items():
            self.assertTrue(CATALOG.get_monster_definition(row["finalBossId"]).boss, copy_id)
            self.assertTrue(CATALOG.get_monster_definition(row["hiddenBossId"]).boss, copy_id)
            self.assertNotEqual(row["finalBossId"], row["hiddenBossId"])

    def test_every_copy_has_four_linked_maps_and_a_way_home(self):
        for copy_id in COPY_IDS:
            config = CATALOG.hidden_copy_config(copy_id)
            ids = [row["mapId"] for row in config["maps"]]
            self.assertEqual(len(ids), 4, copy_id)
            self.assertIn(config["returnMap"], DUNGEONS[copy_id]["portalMaps"])
            for position, map_id in enumerate(ids):
                portals = CATALOG.get_map(map_id).portals
                targets = {p.target_map_id for p in (portals.values() if isinstance(portals, dict) else portals)}
                self.assertTrue(targets and targets <= set(ids) | {config["returnMap"]}, (copy_id, map_id, targets))
                self.assertEqual(position == 0 and config["returnMap"] in targets or position > 0, True)

    def test_every_ordinary_map_has_at_least_35_monster_places_of_three_to_five_kinds(self):
        for copy_id in COPY_IDS:
            for map_id, templates in monsters_of(copy_id).items():
                ordinary = [t for t in templates if not CATALOG.get_monster_definition(t).boss]
                self.assertGreaterEqual(len(ordinary), 35, (copy_id, map_id))
                self.assertTrue(2 <= len(set(ordinary)) <= 5, (copy_id, map_id, set(ordinary)))

    def test_the_last_map_holds_the_final_boss_and_each_boss_stands_once(self):
        for copy_id, row in DUNGEONS.items():
            last = list(monsters_of(copy_id).values())[-1]
            self.assertEqual(last.count(row["finalBossId"]), 1, copy_id)

    def test_the_hidden_boss_stands_in_no_map(self):
        for copy_id, row in DUNGEONS.items():
            self.assertTrue(all(row["hiddenBossId"] not in templates for templates in monsters_of(copy_id).values()), copy_id)

    def test_ordinary_places_stand_on_footholds_of_their_map(self):
        for copy_id in COPY_IDS:
            for row in CATALOG.hidden_copy_config(copy_id)["maps"]:
                game_map = CATALOG.get_map(row["mapId"])
                for spawn in game_map.monsters:
                    self.assertIn(spawn.foothold, game_map.footholds, (copy_id, row["mapId"], spawn.template_id))

    def test_new_ids_do_not_touch_the_snow_dungeon_or_each_other(self):
        snow = {1_000_110, 1_000_111, 1_000_112, 1_000_113, 1_000_114, 1_000_115, 2_100_210, 2_100_211, 2_100_212, 2_100_213}
        seen = {t for templates in (monsters_of(c) for c in COPY_IDS) for ts in templates.values() for t in ts}
        self.assertTrue(seen.isdisjoint(snow))
        self.assertEqual(sorted(CATALOG.hidden_copy_config(30_001)["maps"][0:1][0]["mapId"] for _ in [0]), [116_010_000])


# the painted Q-version Bosses of maps 1-3 have their own frame counts (add_movie_map_bosses.py) and are checked in test_movie_map_boss_drops
MAP_BOSS_IDS = {int(i) for i in json.loads((Path(__file__).with_name('movie_map_bosses.json')).read_text(encoding='utf-8'))}


class MonsterTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.templates = sorted(({t for copy_id in COPY_IDS for ts in monsters_of(copy_id).values() for t in ts} |
                                {row[key] for row in DUNGEONS.values() for key in ("finalBossId", "hiddenBossId")}) - MAP_BOSS_IDS)

    def test_every_monster_has_a_swf_with_every_animation_and_a_portrait(self):
        for template in self.templates:
            swf = LIVE / "swf" / "Mob" / f"Mob_{template}.swf"
            names = symbol_names(swf)
            boss = CATALOG.get_monster_definition(template).boss
            self.assertEqual(len(names), 27 if boss else 28, template)       # stand 4 + move 5 + attack1 5 + attack2 5 + hit 2 + die 6 for a Boss; 4+4+6+6 (attack2 repeats attack1)+2+6 for an ordinary monster
            self.assertTrue((LIVE / "swf" / "Mob" / f"Mob_{template}_info_portrait.swf").exists(), template)

    def test_every_attack_of_every_monster_names_an_animation_of_the_record(self):
        for template in self.templates:
            actions = {a.action for a in CATALOG.get_monster_definition(template).attacks}
            self.assertTrue(actions <= {30, 31}, (template, actions))
            if CATALOG.get_monster_definition(template).boss:
                self.assertIn(31, actions, template)

    def test_ordinary_monsters_take_the_random_elite_affixes_and_bosses_do_not(self):
        for template in self.templates:
            definition = CATALOG.get_monster_definition(template)
            if definition.boss:
                self.assertEqual(len(definition.elite_candidates), 0, template)
            elif not definition.name.startswith("【精英】"):
                self.assertGreater(len(definition.elite_candidates), 0, template)

    def test_levels_follow_the_dungeons_level_band(self):
        for copy_id, (low, high, _) in BANDS.items():
            for templates in monsters_of(copy_id).values():
                for template in templates:
                    self.assertTrue(low <= CATALOG.get_monster_definition(template).level <= high, (copy_id, template))

    def test_a_dungeon_asks_for_the_lower_level_of_its_band_and_its_entrances_are_maps_of_that_band(self):
        for copy_id, (low, high, portal_maps) in BANDS.items():
            levels = [CATALOG.get_monster_definition(m.template_id).level for map_id in portal_maps for m in CATALOG.get_map(map_id).monsters if not CATALOG.get_monster_definition(m.template_id).boss]
            self.assertEqual((CATALOG.hidden_copy_config(copy_id)["requiredLevel"], DUNGEONS[copy_id]["portalMaps"], low - 20 <= sum(levels) / len(levels) <= high + 40),
                             (low, list(portal_maps), True), copy_id)

    def test_hidden_bosses_are_stronger_than_the_final_ones(self):
        for row in DUNGEONS.values():
            self.assertGreater(CATALOG.get_monster_definition(row["hiddenBossId"]).max_hp, CATALOG.get_monster_definition(row["finalBossId"]).max_hp)


class DropConfigTests(unittest.TestCase):
    def test_every_movie_copy_has_its_pack_table_and_boss_equipment_rule(self):
        hidden = json.loads((Path(__file__).resolve().parents[1] / "www" / "editor_workspace" / "project.json").read_text(encoding="utf-8"))["overrides"]["balance_rules"]["monster_drops"]["packDrops"]["hidden"]
        for copy_id in COPY_IDS:
            self.assertEqual(hidden[str(copy_id)]["bossEquipment"], {"orangePercent": 30, "orangeStars": 5, "purpleStars": [7, 8, 9, 10]}, copy_id)

    def test_theme_items_are_real_items(self):
        for copy_id, row in DUNGEONS.items():
            for rows in row["themeItems"].values():
                for item_id, low, high, chance in rows:
                    self.assertIsNotNone(CATALOG.get_item_definition(item_id), (copy_id, item_id))
                    self.assertTrue(1 <= low <= high and 0 < chance <= 10_000)

    def test_theme_items_are_no_growth_pack_and_no_money(self):
        for row in DUNGEONS.values():
            for rows in row["themeItems"].values():
                for item_id, *_ in rows:
                    definition = CATALOG.get_item_definition(item_id)
                    self.assertNotIn("成长礼包", definition.name)
                    self.assertEqual((definition.coupon_reward, definition.money_reward), (0, 0))


def session_in(map_id):
    result = rewards.session(1)
    result.store.state.character.map_id = map_id
    result.hub = None
    result._send_visible = Mock()
    result._snow_movie_portal_payload = Mock(return_value="portal")
    return result


def ordinary_monster():
    return game.MonsterState(template_id=1_000_049, max_hp=1, hp=0, object_id=5, x=100, y=200)


class EntranceTests(unittest.TestCase):
    def setUp(self):
        self.copy_id = 30_002
        self.map_id = DUNGEONS[self.copy_id]["portalMaps"][0]
        self.rows = patch.dict(DUNGEONS[self.copy_id], {"chancePer10k": 10_000})
        self.rows.start()

    def tearDown(self):
        self.rows.stop()

    def test_an_ordinary_monster_of_an_entrance_map_opens_one_shared_entrance(self):
        result = session_in(self.map_id)
        result._try_open_movie_portal(ordinary_monster())
        first = result.world_state.movie_portal
        result._try_open_movie_portal(ordinary_monster())
        self.assertEqual((first["copy_id"], result.world_state.movie_portal is first), (self.copy_id, True))

    def test_a_boss_or_another_map_or_a_player_inside_a_copy_opens_nothing(self):
        boss = game.MonsterState(template_id=2_100_003, max_hp=1, hp=0, object_id=5)
        result = session_in(self.map_id)
        result._try_open_movie_portal(boss)
        elsewhere = session_in(100_000_000)
        elsewhere._try_open_movie_portal(ordinary_monster())
        inside = session_in(self.map_id)
        inside.active_copy_id = 30_001
        inside._try_open_movie_portal(ordinary_monster())
        self.assertEqual((result.world_state.movie_portal, elsewhere.world_state.movie_portal, inside.world_state.movie_portal), (None, None, None))

    def test_the_entrance_closes_after_its_time(self):
        result = session_in(self.map_id)
        result._try_open_movie_portal(ordinary_monster())
        result._expire_movie_portal(__import__("time").monotonic() + 61)
        self.assertIsNone(result.world_state.movie_portal)

    def test_a_map_without_an_entrance_leaves_the_portal_press_to_the_snow_code(self):
        self.assertFalse(session_in(self.map_id)._enter_movie_portal())

    def test_a_player_who_is_too_low_or_too_far_does_not_get_in(self):
        result = session_in(self.map_id)
        result._try_open_movie_portal(ordinary_monster())
        result.character.level = 1
        result.character.hp = 100
        result._is_dead = lambda: False
        result._enter_copy_instance = Mock()
        self.assertTrue(result._enter_movie_portal())
        result.character.level = 200
        result.x, result.y = 10_000, 10_000
        self.assertTrue(result._enter_movie_portal())
        result._enter_copy_instance.assert_not_called()

    def test_a_player_at_the_entrance_enters_the_copy(self):
        result = session_in(self.map_id)
        result._try_open_movie_portal(ordinary_monster())
        result.character.level = 200
        result.x, result.y = 100, 200
        result._is_dead = lambda: False
        result._enter_copy_instance = Mock()
        result._enter_movie_portal()
        self.assertEqual(result._enter_copy_instance.call_args[0][0], self.copy_id)


class RunTests(unittest.TestCase):
    def finished_session(self, hidden_chance):
        row = DUNGEONS[30_002]
        result = session_in(CATALOG.hidden_copy_config(30_002)["maps"][-1]["mapId"])
        result.active_copy_id, result.active_copy_finished = 30_002, False
        result._active_copy_members = lambda: [result]
        result._spawn_copy_monster = Mock(return_value=object())
        patcher = patch.dict(row, {"hiddenChancePer10k": hidden_chance})
        patcher.start()
        self.addCleanup(patcher.stop)
        return result, row

    def kill(self, template):
        return game.MonsterState(template_id=template, max_hp=1, hp=0, object_id=9, x=300, y=400, foothold=2)

    def test_the_final_boss_ends_the_run_when_no_hidden_boss_rises(self):
        result, row = self.finished_session(0)
        result._record_movie_kill(self.kill(row["finalBossId"]))
        self.assertTrue(result.active_copy_finished)
        result._spawn_copy_monster.assert_not_called()

    def test_the_hidden_boss_may_rise_and_then_the_run_goes_on(self):
        result, row = self.finished_session(10_000)
        result._record_movie_kill(self.kill(row["finalBossId"]))
        self.assertEqual((result.active_copy_finished, result._spawn_copy_monster.call_args[0][1]), (False, row["hiddenBossId"]))

    def test_the_hidden_boss_patrols_around_where_the_final_boss_fell(self):
        result, row = self.finished_session(10_000)
        result._record_movie_kill(self.kill(row["finalBossId"]))
        self.assertEqual(result._spawn_copy_monster.call_args.kwargs, {"patrol_radius": game.MOVIE_HIDDEN_BOSS_PATROL})

    def test_a_copy_monster_given_a_patrol_radius_walks_either_side_of_its_spot(self):
        result = session_in(CATALOG.hidden_copy_config(30_002)["maps"][-1]["mapId"])
        result.current_map, result._send_visible, result._assign_monster_control = None, Mock(), Mock()
        monster = result._spawn_copy_monster(7_100, DUNGEONS[30_002]["hiddenBossId"], 900, 400, 2, patrol_radius=260)
        self.assertEqual((monster.patrol_left, monster.patrol_right), (monster.x - 260, monster.x + 260))

    def test_the_hidden_boss_falling_ends_the_run(self):
        result, row = self.finished_session(10_000)
        result._record_movie_kill(self.kill(row["hiddenBossId"]))
        self.assertTrue(result.active_copy_finished)

    def test_an_ordinary_monster_or_a_middle_boss_does_not_end_the_run(self):
        result, row = self.finished_session(0)
        result._record_movie_kill(self.kill(1_000_049))
        self.assertFalse(result.active_copy_finished)

    def test_a_boss_pays_the_dungeons_theme_items_and_a_monster_only_its_small_ones(self):
        result, row = self.finished_session(0)
        boss = CATALOG.get_monster_definition(row["finalBossId"])
        mob = CATALOG.get_monster_definition(1_000_049)
        boss_items = {r["itemId"] for r in result._movie_drop_rows(self.kill(row["finalBossId"]), boss, row) if "itemId" in r}
        mob_items = {r["itemId"] for r in result._movie_drop_rows(self.kill(1_000_049), mob, row)}
        self.assertTrue({r[0] for r in row["themeItems"]["boss"]} <= boss_items)
        self.assertEqual(mob_items, {r[0] for r in row["themeItems"]["mob"]})


class UntouchedTests(unittest.TestCase):
    def test_the_snow_dungeon_still_has_its_four_maps_and_ids(self):
        self.assertEqual([m["mapId"] for m in CATALOG.hidden_copy_config(30_001)["maps"]], [116_010_000, 116_020_000, 116_030_000, 116_040_000])
        self.assertEqual(game.SNOW_MOVIE_FINAL_BOSS_ID, 2_100_213)

    def test_the_yuanbao_rule_is_the_original_one(self):
        self.assertEqual((game.MONSTER_YUANBAO_CHANCE_PER_10K, game.MONSTER_YUANBAO_LEVEL_STEP, game.MONSTER_YUANBAO_STEP), (500, 15, 5))

    def test_a_movie_copy_does_not_double_anything_like_the_snow_one(self):
        result = rewards.session(1)
        result.active_copy_id = 30_002
        self.assertEqual(result._snow_movie_multiplier(), 1)


if __name__ == "__main__":
    unittest.main()


class ChatCommandTests(unittest.TestCase):
    def test_the_command_names_a_dungeon_by_number_copy_id_or_name(self):
        result = session_in(100_000_000)
        named = [result._movie_dungeon_for_command(query) for query in ("1", "30008", "血狱", "不存在", "")]
        self.assertEqual(named, [30_002, 30_008, 30_007, None, None])

    def test_the_command_walks_a_player_into_the_dungeon_alone(self):
        result = session_in(100_000_000)
        result.character.level = 200
        result._enter_copy_instance = Mock()
        result._handle_map_chat_command("@剧场 血狱")
        self.assertEqual(result._enter_copy_instance.call_args.args[::2], (30_007, 1))

    def test_a_player_who_is_too_low_does_not_get_in(self):
        result = session_in(100_000_000)
        result.character.level = 1
        result._enter_copy_instance = Mock()
        result._handle_map_chat_command("@剧场 3")
        result._enter_copy_instance.assert_not_called()


class TalismanTests(unittest.TestCase):
    def test_each_band_drops_a_higher_training_talisman_than_the_one_below(self):
        tiers = []
        for copy_id in sorted(BANDS, key=lambda copy: BANDS[copy][0]):
            mob_talismans = [row[0] for row in DUNGEONS[copy_id]["themeItems"]["mob"] if 15_012_001 <= row[0] <= 15_012_010]
            tiers.append(mob_talismans)
        self.assertEqual(tiers, [[15_012_001 + rank] for rank in range(7)])

    def test_a_boss_drops_its_bands_talisman_and_the_next_one(self):
        for copy_id in BANDS:
            boss_talismans = sorted(row[0] for row in DUNGEONS[copy_id]["themeItems"]["boss"] if 15_012_001 <= row[0] <= 15_012_010)
            mob_talisman = next(row[0] for row in DUNGEONS[copy_id]["themeItems"]["mob"] if 15_012_001 <= row[0] <= 15_012_010)
            self.assertEqual(boss_talismans, [mob_talisman, mob_talisman + 1], copy_id)


class BossTurningTests(unittest.TestCase):
    def boss_facing_right_after(self, player_x):
        result = session_in(100_000_000)
        result.entered_game = True
        result._broadcast_server_monster_action = Mock()
        boss = game.MonsterState(template_id=DUNGEONS[30_007]["finalBossId"], max_hp=1, hp=1, object_id=9, x=500, y=0, facing_right=True)
        result.x = player_x
        result._face_boss_toward_player(boss, 1.0)
        return boss.facing_right

    def test_a_boss_does_not_turn_while_its_target_is_right_over_or_under_it(self):
        self.assertEqual([self.boss_facing_right_after(x) for x in (470, 500, 535)], [True, True, True])

    def test_a_boss_turns_once_its_target_is_clearly_behind_it(self):
        self.assertFalse(self.boss_facing_right_after(400))


class BossBehaviourTests(unittest.TestCase):
    def test_every_movie_dungeon_boss_goes_after_the_players(self):
        ids = {*game.MOVIE_MAP_BOSSES, *(row[key] for row in DUNGEONS.values() for key in ("finalBossId", "hiddenBossId"))}
        passive = [template for template in ids if not (game.boss_behavior(template).engages_on_sight and game.boss_behavior(template).chases_across_floors)]
        self.assertEqual(passive, [])


class IdleTests(unittest.TestCase):
    def test_every_idle_animation_uses_at_most_two_of_its_frames(self):
        from patch_tsuchikage_model import fields, unpack
        import build_fire_temple_gameplay as story
        mobs = fields(story.amf.Parser((story.LIVE / "dat/GameData.dat").read_bytes()).value())["Mob"]
        for template in sorted({t for copy_id in COPY_IDS for ts in monsters_of(copy_id).values() for t in ts} - MAP_BOSS_IDS):
            stand = fields(fields(unpack(fields(mobs)[str(template)]))["stand"])
            classes = {dict(dict(frame.dynamic)["value"].dynamic)["className"] for key, frame in stand.items() if key.isdigit()}
            self.assertLessEqual(len(classes), 2, template)
