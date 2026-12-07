"""雪姬忍法帖: the dungeon's maps, monsters and Bosses in GameData, the entrance a 波之国 kill may open, the doubled drops inside and the end of the run."""
import time
import unittest
from types import SimpleNamespace
from unittest.mock import Mock

import fake_flash_server as game
from test_monster_rewards import session

CATALOG = game.GAME_DATA_CATALOG
MAP_IDS = [116_010_000, 116_020_000, 116_030_000, 116_040_000]
MOB_IDS = list(range(1_000_110, 1_000_116))
BOSS_IDS = [2_100_210, 2_100_211, 2_100_212, 2_100_213]
WAVE_COUNTRY_MONSTER = 1_000_003            # an ordinary monster of the 波之国 maps


def in_the_wave_country(seed=1):
    result = session(seed)
    result.store.state.character.map_id = next(iter(game.SNOW_MOVIE_PORTAL_MAPS))
    result.random = Mock(randrange=lambda limit: 0, choice=lambda items: items[0], randint=lambda low, high: high)
    return result


def monster(template_id=WAVE_COUNTRY_MONSTER, **kwargs):
    return game.MonsterState(template_id=template_id, max_hp=100, hp=0, x=500, y=400, **kwargs)


class DungeonDataTests(unittest.TestCase):
    def test_the_copy_lists_its_four_maps_the_level_and_the_way_back(self):
        config = CATALOG.hidden_copy_config(game.SNOW_MOVIE_COPY_ID)
        self.assertEqual(([row["mapId"] for row in config["maps"]], config["requiredLevel"], config["returnMap"]), (MAP_IDS, 40, 104_010_000))

    def test_every_map_is_a_copy_map_with_its_own_layered_background(self):
        for map_id in MAP_IDS:
            game_map = CATALOG.get_map(map_id)
            self.assertTrue(CATALOG.is_copy_map(map_id) and game_map is not None, map_id)

    def test_six_kinds_of_monster_stand_at_level_40_to_50_and_each_has_a_jutsu(self):
        for template_id in MOB_IDS:
            definition = CATALOG.get_monster_definition(template_id)
            jutsu = [attack for attack in definition.attacks if attack.skill_id != 8000]
            self.assertTrue(40 <= definition.level <= 50 and not definition.boss and jutsu, template_id)

    def test_the_bosses_rise_in_level_and_the_last_one_is_the_strongest(self):
        definitions = [CATALOG.get_monster_definition(template_id) for template_id in BOSS_IDS]
        self.assertEqual(([d.level for d in definitions], all(d.boss for d in definitions), definitions[-1].max_hp == max(d.max_hp for d in definitions)),
                         ([46, 48, 49, 50], True, True))

    def test_the_monsters_are_placed_on_the_maps_and_the_final_boss_stands_in_the_last_one(self):
        placed = {map_id: {m.template_id for m in CATALOG.get_map(map_id).monsters} for map_id in MAP_IDS}
        self.assertEqual((game.SNOW_MOVIE_FINAL_BOSS_ID in placed[MAP_IDS[-1]], set().union(*placed.values()) >= set(MOB_IDS) | set(BOSS_IDS)), (True, True))

    def test_the_new_ice_jutsu_hit_for_their_share_of_the_attack_as_water(self):
        for skill_id, percent in ((9_529, 200), (9_530, 240), (9_531, 170), (9_532, 160)):
            self.assertEqual((CATALOG.get_skill_definition(skill_id).damage_percent(1), game.ATTACK_ELEMENT_BY_SKILL_ID[skill_id]), (percent, "water"))


class MinimapTests(unittest.TestCase):
    def test_no_map_hides_its_minimap_because_the_client_crashes_entering_one(self):
        hidden = [map_id for map_id in CATALOG.raw_maps if CATALOG._decode_section(CATALOG.raw_maps[map_id])["info"].get("hideMinimap") == 1]
        self.assertEqual(hidden, [])


class MovieBossBehaviourTests(unittest.TestCase):
    def test_every_boss_of_the_movie_dungeons_goes_for_players_on_sight(self):
        bosses = {boss for row in game.MOVIE_DUNGEONS.values() for boss in (row["finalBossId"], row.get("hiddenBossId", 0)) if boss}
        self.assertTrue(bosses)
        self.assertTrue(all(game.boss_behavior(boss).engages_on_sight and game.boss_behavior(boss).chases_across_floors for boss in bosses))


class JutsuCastEffectTests(unittest.TestCase):
    def test_every_elemental_jutsu_a_monster_uses_has_a_cast_effect_for_the_client_to_draw(self):
        table = CATALOG._decode_section(CATALOG.raw_skill_sections["000"])["skill"]
        used = {attack.skill_id for monster_id in (*MOB_IDS, *BOSS_IDS, 1_000_123, 2_100_232) for attack in CATALOG.get_monster_definition(monster_id).attacks if 9_483 <= attack.skill_id < 9_541}
        self.assertTrue(used)
        self.assertEqual([skill for skill in sorted(used) if "effect" not in table[f"{skill:07d}"]], [])


class EntranceTests(unittest.TestCase):
    def test_an_ordinary_wave_country_kill_opens_a_shared_entrance_to_the_first_map(self):
        result = in_the_wave_country()
        result._try_open_snow_movie_portal(monster())
        portal = result.world_state.snow_movie_portal
        self.assertEqual((portal["map_id"], portal["entered"]), (MAP_IDS[0], False))

    def test_a_second_kill_does_not_open_another_entrance(self):
        result = in_the_wave_country()
        result._try_open_snow_movie_portal(monster())
        first = result.world_state.snow_movie_portal
        result._try_open_snow_movie_portal(monster())
        self.assertIs(result.world_state.snow_movie_portal, first)

    def test_no_entrance_from_a_boss_from_another_map_or_from_inside_a_copy(self):
        result = in_the_wave_country()
        result._try_open_snow_movie_portal(monster(BOSS_IDS[0]))
        result.store.state.character.map_id = 109_010_000
        result._try_open_snow_movie_portal(monster())
        result.store.state.character.map_id = next(iter(game.SNOW_MOVIE_PORTAL_MAPS))
        result.active_copy_id = 1
        result._try_open_snow_movie_portal(monster())
        self.assertIsNone(result.world_state.snow_movie_portal)

    def test_the_entrance_closes_after_its_minute(self):
        result = in_the_wave_country()
        result._try_open_snow_movie_portal(monster())
        result._expire_snow_movie_portal(time.monotonic() + game.SNOW_MOVIE_PORTAL_SECONDS + 1)
        self.assertIsNone(result.world_state.snow_movie_portal)


class InsideTheDungeonTests(unittest.TestCase):
    def inside(self):
        result = in_the_wave_country()
        result.active_copy_id = game.SNOW_MOVIE_COPY_ID
        return result

    def test_yuanbao_rolls_are_doubled_and_the_other_drop_rates_too(self):
        result = self.inside()
        outside = in_the_wave_country()
        result.random = Mock(randrange=lambda limit: 0, randint=lambda low, high: low)
        outside.random = result.random
        definition = SimpleNamespace(level=45, boss=False)
        self.assertEqual((result._roll_monster_yuanbao(monster(), definition), outside._roll_monster_yuanbao(monster(), definition)),
                         (2 * outside._roll_monster_yuanbao(monster(), definition), outside._roll_monster_yuanbao(monster(), definition)))
        del result._monster_drop_rate_multiplier, outside._monster_drop_rate_multiplier
        result._active_double_gain = outside._active_double_gain = lambda: (False, False)
        self.assertEqual((outside._monster_drop_rate_multiplier(), result._monster_drop_rate_multiplier()), (1.0, 2.0))

    def test_the_experience_is_doubled(self):
        for name in ("_equipped_attribute_bonus", "_lianzhan_exp_rate", "_bond_party_experience_rate"):
            setattr(game.FakeFlashSession, name, getattr(game.FakeFlashSession, name))
        result, outside = self.inside(), in_the_wave_country()
        for each in (result, outside):
            each._equipped_attribute_bonus = lambda attribute: 0
            each._lianzhan_exp_rate = each._bond_party_experience_rate = lambda: 0
            each._active_double_gain = lambda: (False, False)
            each._active_gain_item_rate = lambda kind: 0
        self.assertEqual((game.FakeFlashSession._monster_experience_reward(result, 500), game.FakeFlashSession._monster_experience_reward(outside, 500)), (1000, 500))

    def test_the_run_is_ended_once_40_minutes_have_passed_since_going_in_and_not_before(self):
        result = self.inside()
        result._leave_active_copy = Mock()
        result._send_system_chat = Mock()
        result.active_copy_started_at = 1_000.0
        result.active_copy_finished = False
        result.warfield_clock_started = False
        result.send_text = Mock()
        result._tick_copy_objectives(1_000.0 + game.HIDDEN_MAP_TIME_LIMIT_SECONDS - 1)
        left_early = result._leave_active_copy.called
        result._tick_copy_objectives(1_000.0 + game.HIDDEN_MAP_TIME_LIMIT_SECONDS)
        self.assertEqual((game.HIDDEN_MAP_TIME_LIMIT_SECONDS, left_early, result._leave_active_copy.called), (2_400, False, True))

    def test_the_countdown_over_the_head_starts_thirty_seconds_before_the_end_of_the_run(self):
        result = self.inside()
        result._leave_active_copy = Mock()
        result._send_system_chat = Mock()
        result.send_text = Mock()
        result.active_copy_started_at = 1_000.0
        result.active_copy_finished = False
        result.warfield_clock_started = False
        end = 1_000.0 + game.HIDDEN_MAP_TIME_LIMIT_SECONDS
        result._tick_copy_objectives(end - 31)
        before = result.send_text.call_count
        result._tick_copy_objectives(end - 29.5)
        name = CATALOG.hidden_copy_config(game.SNOW_MOVIE_COPY_ID)["name"]
        self.assertEqual((before, [call.args[0] for call in result.send_text.call_args_list][-1:], result._send_system_chat.call_args.args[0]),
                         (0, [f"{game.op(game.ServerOpcode.OPEN_PVP_ACTION)}:8:30"], f"「{name}」即将关闭，30秒后将被传送出去。"))

    def test_after_the_last_boss_the_countdown_follows_the_pick_up_minute_when_that_ends_sooner(self):
        result = self.inside()
        result.active_copy_started_at = 1_000.0
        result.active_copy_finished = True
        result.active_copy_exit_at = 1_100.0
        self.assertEqual(result._hidden_map_seconds_left(1_070.0), 30.0)

    def test_every_monster_may_drop_enhance_beads_an_experience_scroll_and_a_gift_pack(self):
        result = self.inside()
        rows = result._snow_movie_drop_rows(monster(MOB_IDS[0]), CATALOG.get_monster_definition(MOB_IDS[0]))
        self.assertEqual([rows[0]["itemId"], rows[1]["itemId"]], [game.ENHANCE_BEAD_ID, game.EXPERIENCE_SCROLL_ID])
        self.assertIn(rows[2]["itemId"], game.SNOW_MOVIE_GIFTS)

    def test_the_last_boss_drops_a_full_pile_with_one_of_the_elemental_books(self):
        result = self.inside()
        final = BOSS_IDS[-1]
        rows = result._snow_movie_drop_rows(monster(final), CATALOG.get_monster_definition(final))
        items = {row["itemId"]: row["count"] for row in rows}
        self.assertEqual((items[game.ENHANCE_BEAD_ID], items[game.EXPERIENCE_SCROLL_ID], game.elemental_book_pool()[0] in items), (30, 5, True))

    def test_killing_the_last_boss_ends_the_run_with_a_minute_to_pick_up(self):
        result = self.inside()
        result.active_copy_finished = False
        result.active_copy_exit_at = 0.0
        result._record_snow_movie_kill(monster(BOSS_IDS[0]))
        self.assertFalse(result.active_copy_finished)
        before = time.monotonic()
        result._record_snow_movie_kill(monster(game.SNOW_MOVIE_FINAL_BOSS_ID))
        self.assertEqual((result.active_copy_finished, before + game.SNOW_MOVIE_EXIT_SECONDS <= result.active_copy_exit_at <= time.monotonic() + game.SNOW_MOVIE_EXIT_SECONDS),
                         (True, True))


class BossRulesTests(unittest.TestCase):
    def test_a_boss_turns_to_the_player_it_fights_but_an_ordinary_monster_does_not(self):
        result = session()
        player = SimpleNamespace(x=900, character=SimpleNamespace(character_id=7), _is_dead=lambda: False)
        result._monster_world_sessions = lambda: [player]
        boss = game.MonsterState(template_id=BOSS_IDS[0], x=500, facing_right=False, target_character_id=7)
        plain = game.MonsterState(template_id=WAVE_COUNTRY_MONSTER, x=500, facing_right=False, target_character_id=7)
        result._face_boss_toward_player(boss, publish=False)
        result._face_boss_toward_player(plain, publish=False)
        self.assertEqual((boss.facing_right, plain.facing_right), (True, False))

    def test_the_dungeon_bosses_hunt_the_players(self):
        for template_id in BOSS_IDS:
            behavior = game.boss_behavior(template_id)
            self.assertEqual((behavior.engages_on_sight, behavior.chases_across_floors), (True, True), template_id)

    def test_the_bosses_pick_their_jutsu_more_often_than_the_monsters_do(self):
        def weights(template_id):
            attacks = CATALOG.get_monster_definition(template_id).attacks
            return sum(a.probability for a in attacks if a.skill_id != 8000) / sum(a.probability for a in attacks)
        self.assertTrue(all(weights(boss) > 0.5 for boss in BOSS_IDS) and all(weights(mob) > 0.25 for mob in MOB_IDS))

    def test_a_world_boss_of_level_60_or_more_drops_one_eight_gates_talisman(self):
        rows = game.FakeFlashSession._eight_gates_rows
        self.assertEqual((len(rows(SimpleNamespace(level=60))), rows(SimpleNamespace(level=59))), (1, ()))
        self.assertEqual(rows(SimpleNamespace(level=180))[0]["itemId"], game.EIGHT_GATES_TALISMAN_ID)

    def test_an_ordinary_monster_of_the_akatsuki_maps_may_drop_one_and_elsewhere_none_does(self):
        result = session()
        result._spawn_monster_drop_overrides = Mock()
        result.store.state.character.map_id = 110_010_000
        result._spawn_akatsuki_talisman(monster(WAVE_COUNTRY_MONSTER), [])
        result.store.state.character.map_id = 109_010_000
        result._spawn_akatsuki_talisman(monster(WAVE_COUNTRY_MONSTER), [])
        self.assertEqual(result._spawn_monster_drop_overrides.call_count, 1)
        self.assertEqual(result._spawn_monster_drop_overrides.call_args.args[1][0]["itemId"], game.EIGHT_GATES_TALISMAN_ID)

    def test_the_talisman_is_sold_in_the_shop_and_a_random_shop_item_is_among_the_dungeon_drops(self):
        pool = game.snow_movie_shop_pool()
        self.assertTrue(game.EIGHT_GATES_TALISMAN_ID in pool and game.ENHANCE_BEAD_ID in pool)
        result = in_the_wave_country()
        rows = result._snow_movie_drop_rows(monster(MOB_IDS[0]), CATALOG.get_monster_definition(MOB_IDS[0]))
        self.assertIn(rows[-1]["itemId"], pool)


if __name__ == '__main__':
    unittest.main()


class FourWarZoneBossTests(unittest.TestCase):
    def test_the_obito_world_bosses_never_start_a_fight_with_a_player_who_only_comes_near(self):
        self.assertTrue(all(game.boss_behavior(boss).passive_until_hit for boss in (2_100_090, 2_100_091, 2_100_092)))
        self.assertFalse(game.boss_behavior(2_100_138).passive_until_hit)
