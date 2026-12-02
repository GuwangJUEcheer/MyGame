"""Training reserve, level catalog and floor-boundary regressions; no player saves."""
import copy
from dataclasses import replace
from pathlib import Path
import shutil
import tempfile
import time
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game
import patch_skill_effects_gamedata as data_patch
from build_language_packs import read_amf
from test_monster_rewards import session


def arena():
    result = session()
    del result._record_copy_kill
    result.character.level = 150
    result.character.map_id = 401000000
    result.current_map = game.GAME_DATA_CATALOG.get_map(401000000)
    result.active_copy_id = 1
    result.active_copy_finished = False
    result.active_copy_wave_index = -1
    result.active_copy_waves = game.GAME_DATA_CATALOG.copy_wave_plan(1, 150)
    result._copy1_spawn_cache = None
    result._complete_active_copy = Mock(side_effect=lambda: setattr(result, 'active_copy_finished', True))
    result.wire_mode = 'text'
    result.entered_game = True
    result.monster_motion_signatures = {}
    return result


def pump(result):
    """Run one refill tick of the first-arena spawner."""
    result._flush_copy1_refill()


def start_arena(result):
    result._start_copy1_wave([result])
    pump(result)


def enemies(result, boss=False):
    return [m for m in result.monsters.values() if m.hp > 0
            and game.GAME_DATA_CATALOG.get_monster_definition(m.template_id).boss == boss]


def defeat(result, monster):
    monster.hp = 0
    result._record_copy_kill(monster)


def prepare_ai(result):
    result.entered_game = True
    result.shadow_clones = {}
    result._is_dead = lambda: False
    result._has_active_skill_buff = lambda *args: False
    result._tick_world_skill_effects = Mock()
    result._tick_monster_skill_statuses = Mock()
    result._broadcast_server_monster_attack = Mock()


class TrainingTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(prefix='training-regression-')
        cls.path = Path(cls.temp.name) / 'GameData.dat'
        shutil.copy2(data_patch.DEFAULT_GAME_DATA, cls.path)
        cls.before = read_amf(cls.path)
        data_patch.patch_game_data(cls.path)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', game.GameDataCatalog(cls.path))
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()
        cls.temp.cleanup()

    def test_level_catalog_matches_character_and_keeps_original_combat_stats(self):
        catalog = game.GAME_DATA_CATALOG
        original = data_patch._decode_section(catalog.raw_mobs['5000104'])[0]
        for level in (15, 115, 116, 130, 150):
            wave = catalog.copy_wave_plan(1, level)[0]
            common = next(mid for mid in wave if not catalog.get_monster_definition(mid).boss)
            self.assertEqual(catalog.get_monster_definition(common).level, level)
            self.assertEqual(catalog.mob_names[common], catalog.mob_names[5000104])
            if level > 115:
                expected = copy.deepcopy(original)
                expected['info']['level'] = level
                self.assertEqual(data_patch._decode_section(catalog.raw_mobs[str(common)])[0], expected)

    def test_data_patch_is_idempotent_and_only_extends_training_entries(self):
        self.assertFalse(data_patch.patch_game_data(self.path))
        after = read_amf(self.path)
        before = self.before
        for key in before:
            if key not in ('Mob', 'Etc', 'String'):
                self.assertEqual(after[key], before[key], key)
        for section, allowed in (('Mob', set(map(str, range(5000105, 5000140)))),
                                 ('Etc', {'FuBen'}), ('String', {'Mob'})):
            for key, value in before[section].items():
                if key not in allowed:
                    self.assertEqual(after[section][key], value, (section, key))
        for section, key in (('Etc', 'FuBen'), ('String', 'Mob')):
            old = data_patch._decode_section(before[section][key])[0]
            new = data_patch._decode_section(after[section][key])[0]
            if section == 'Etc':
                for level in range(116, 151):
                    new['0']['mobs']['common'].pop(f'level{level}', None)
                    old['0']['mobs']['common'].pop(f'level{level}', None)
            else:
                for mid in range(5000105, 5000140):
                    new.pop(str(mid), None)
                    old.pop(str(mid), None)
            self.assertEqual(new, old)

    def test_arena_is_eighteen_waves_of_one_hundred_trainees_with_an_instructor_each(self):
        result = arena()
        cache = result._copy1_spawn_cache_build()
        self.assertEqual(len(cache["waves"]), 18)
        self.assertTrue(all(len(wave["common"]) == 100 and len(wave["boss"]) == 1 for wave in cache["waves"]))
        self.assertEqual((cache["total_common"], cache["total_boss"]), (1800, 18))

    def test_arena_is_stocked_on_distinct_well_spaced_slots_away_from_the_player(self):
        result = arena()
        positions = result._copy1_spawn_cache_build()["common_positions"]
        result.x, result.y = positions[10][0], positions[10][1]
        result._start_copy1_wave([result])
        trainees = enemies(result)
        xs = sorted(m.x for m in trainees)
        self.assertEqual(len({m.copy_slot for m in trainees}), len(trainees))
        self.assertGreaterEqual(min(b - a for a, b in zip(xs, xs[1:])), 40)
        self.assertTrue(all(abs(x - result.x) >= result.COPY1_SAFE_SPAWN_DISTANCE[0] for x in xs))

    def test_a_killed_trainee_is_replaced_only_after_its_slot_has_rested(self):
        result = arena()
        result._start_copy1_wave([result])
        before = len(enemies(result))
        defeat(result, enemies(result)[7])
        pump(result)
        resting = len(enemies(result))
        result._copy1_spawn_cache_build()["slot_ready_at"].clear()
        pump(result)
        self.assertEqual((resting, len(enemies(result))), (before - 1, before))

    def test_no_more_than_the_refill_batch_appears_in_one_tick(self):
        result = arena()
        result._start_copy1_wave([result])
        for victim in enemies(result)[:6]:
            defeat(result, victim)
        result._copy1_spawn_cache_build()["slot_ready_at"].clear()
        before = len(enemies(result))
        pump(result)
        self.assertEqual(len(enemies(result)) - before, result.COPY1_REFILL_BATCH)

    def test_no_trainee_appears_next_to_a_player_and_a_new_one_waits_before_attacking(self):
        result = arena()
        result._start_copy1_wave([result])
        for victim in enemies(result):
            defeat(result, victim)
        result._copy1_spawn_cache_build()["slot_ready_at"].clear()
        result.x, result.y = result._copy1_spawn_cache_build()["common_positions"][5][:2]
        pump(result)
        reach_x, _ = result.COPY1_SAFE_SPAWN_DISTANCE
        fresh = enemies(result)
        self.assertTrue(fresh and all(abs(m.x - result.x) >= reach_x for m in fresh))
        self.assertTrue(all(m.next_attack_at > time.monotonic() for m in fresh))

    def test_full_run_clears_eighteen_hundred_trainees_and_eighteen_instructors(self):
        result = arena()
        result._start_copy1_wave([result])
        for _ in range(20_000):
            if result.active_copy_finished:
                break
            result._copy1_spawn_cache_build()["slot_ready_at"].clear()
            pump(result)
            self.assertLessEqual(len(enemies(result)), result.COPY1_MOBS_ON_MAP)
            if getattr(result, '_copy1_next_boss_at', 0.0):
                result._copy1_next_boss_at = 1.0
            bosses = enemies(result, True)
            if bosses:
                defeat(result, bosses[0])
            elif enemies(result):
                defeat(result, enemies(result)[0])
        self.assertEqual(result.active_copy_commons_spawned, 1800)
        self.assertEqual(result.active_copy_bosses_killed, 18)
        self.assertEqual(result.active_copy_kills, 1818)
        result._complete_active_copy.assert_called_once()

    def test_a_dead_instructor_brings_the_next_one_on_after_a_short_pause(self):
        result = arena()
        start_arena(result)
        defeat(result, enemies(result, True)[0])
        self.assertEqual(enemies(result, True), [])
        result._copy1_next_boss_at = 1.0  # the pause is over
        pump(result)
        self.assertEqual(result.active_copy_wave_index, 1)
        self.assertEqual(len(enemies(result, True)), 1)

    def test_late_trainees_learn_seal_then_shinra_bansho_and_dark_senbon(self):
        result = arena()
        start_arena(result)
        monster = enemies(result)[0]
        definition = game.GAME_DATA_CATALOG.get_monster_definition(monster.template_id)
        skills = lambda: {a.skill_id for a in result._monster_attack_pool(monster)}
        monster.copy_serial = 299
        self.assertEqual(skills(), {8000})
        monster.copy_serial = 300
        self.assertEqual(skills(), {8000, 2001})
        monster.copy_serial = 500
        self.assertEqual(skills(), {8000, 2001})
        monster.copy_serial = 501
        self.assertEqual(skills(), {8000, 2001, 2004, 2002})
        seal = next(a for a in result._monster_attack_pool(monster) if a.skill_id == 2001)
        self.assertEqual(seal.skill_level, definition.level)

    def test_trainees_only_drop_gold_bags_and_instructors_drop_milk_ramen_and_five_bags(self):
        result = arena()
        start_arena(result)
        trainee = enemies(result)[0]
        trainee.elite_affixes = ()
        level = game.GAME_DATA_CATALOG.get_monster_definition(trainee.template_id).level
        rows = result._copy1_drop_rows(trainee, game.GAME_DATA_CATALOG.get_monster_definition(trainee.template_id))
        self.assertEqual(rows, ({"kind": "money", "count": level * 100, "prob10000": result.COPY1_COMMON_BAG_PER_10K},))
        trainee.elite_affixes = (game.EliteAffix(game.op(game.EliteAttribute.MONEY), 5, 10_000),)
        rows = result._copy1_drop_rows(trainee, game.GAME_DATA_CATALOG.get_monster_definition(trainee.template_id))
        self.assertEqual(rows, ({"kind": "money", "count": level * 500, "prob10000": 10_000},))
        boss = enemies(result, True)[0]
        boss_definition = game.GAME_DATA_CATALOG.get_monster_definition(boss.template_id)
        rows = result._copy1_drop_rows(boss, boss_definition)
        self.assertEqual([r["itemId"] for r in rows if r["kind"] == "item"], [4_000_006, 3_000_006])
        self.assertEqual([r["count"] for r in rows if r["kind"] == "money"], [boss_definition.level * 500] * result.COPY1_BOSS_BAG_COUNT)
        self.assertTrue(all(r["prob10000"] == 10_000 for r in rows))

    def test_money_variant_rate_and_instructors_never_mutate(self):
        result = arena()
        start_arena(result)
        trainee_definition = game.GAME_DATA_CATALOG.get_monster_definition(enemies(result)[0].template_id)
        boss_definition = game.GAME_DATA_CATALOG.get_monster_definition(enemies(result, True)[0].template_id)
        rolls = [result._roll_elite_affixes(trainee_definition) for _ in range(20_000)]
        variants = [r for r in rolls if r]
        self.assertTrue(all(r[0].value == 5 for r in variants))
        self.assertTrue(300 < len(variants) < 900)
        self.assertTrue(all(result._roll_elite_affixes(boss_definition) == () for _ in range(500)))

    def test_spawn_and_teleport_keep_trainees_below_boss_platform(self):
        result = arena()
        start_arena(result)
        for monster in enemies(result):
            self.assertIn(monster.foothold, {1, 2, 3, 4, 5})
        monster = enemies(result)[0]
        original = (monster.x, monster.y, monster.foothold)
        result._broadcast_server_monster_teleport(monster, 1000, 705, 15)
        self.assertEqual((monster.x, monster.y, monster.foothold), original)
        result._broadcast_server_monster_teleport(monster, 1000, 987, 3)
        self.assertEqual((monster.x, monster.y, monster.foothold), (1000, 987, 3))

    def test_upstairs_shadow_clone_is_not_a_valid_trainee_target(self):
        result = arena()
        start_arena(result)
        monster = enemies(result)[0]
        clone = SimpleNamespace(actor_id=-10, hp=100, x=1000, y=705, foothold=15)
        result.shadow_clones = {-10: clone}
        result._is_dead = lambda: False
        self.assertFalse(result._tick_monster_shadow_clone_target(
            monster, game.GAME_DATA_CATALOG.get_monster_definition(monster.template_id),
            result, clone, result.current_map.footholds[monster.foothold], monster.x, monster.y,
            time.monotonic()))

    def test_max_level_trainee_kill_reaches_combo_handler(self):
        result = arena()
        start_arena(result)
        monster = enemies(result)[0]
        monster.hp = 0
        result._handle_monster_killed(monster)
        result._advance_lianzhan_kill.assert_called_once_with(defer_save=True)

    def test_trainees_ignore_upstairs_player_but_follow_downstairs_player(self):
        result = arena()
        prepare_ai(result)
        start_arena(result)
        monster = min(enemies(result), key=lambda m: abs(m.x - 1000))
        result.monsters = {monster.object_id: monster}
        result.x, result.y, result.character.foothold = 1000, 705, 15
        monster.target_character_id = result.character.character_id
        result._tick_server_monsters(time.monotonic())
        self.assertEqual(monster.target_character_id, 0)
        self.assertTrue(result._copy1_is_lower_floor(monster.foothold))
        result.x, result.y, result.character.foothold = 1000, 987, 3
        result._tick_server_monsters(time.monotonic() + 1)
        self.assertEqual(monster.target_character_id, result.character.character_id)
        self.assertTrue(result._copy1_is_lower_floor(monster.foothold))

    def test_client_claim_of_death_kills_and_a_living_claim_only_scratches(self):
        result = arena()
        start_arena(result)
        boss = enemies(result, True)[0]
        before = boss.hp
        result._settle_client_pve_claim(boss, (1_000, True, True))
        self.assertEqual(boss.hp, before - 1_000)
        result._settle_client_pve_claim(boss, (1, True, False))
        self.assertEqual(boss.hp, 0)

    def test_skilled_trainee_casts_its_jutsu_at_a_distant_player(self):
        result = arena()
        prepare_ai(result)
        start_arena(result)
        monster = min(enemies(result), key=lambda m: abs(m.x - 700))
        monster.copy_serial = 400
        monster.next_attack_at = 0.0
        result.monsters = {monster.object_id: monster}
        result.x, result.y, result.character.foothold = 1250, 987, 3
        result._broadcast_server_monster_attack = Mock()
        result._tick_server_monsters(time.monotonic() + 1)
        self.assertTrue(result._broadcast_server_monster_attack.call_args.kwargs["jutsu_only"])

    def test_all_pve_bosses_engage_on_entry_and_reach_lower_floor_player(self):
        for number, level in game.GAME_DATA_CATALOG.pve_levels().items():
            with self.subTest(level=number):
                result = arena()
                prepare_ai(result)
                result.active_copy_id = None
                result.active_pve_level = number
                battle = level['A']
                result.character.map_id = int(battle['mapid'])
                result.current_map = game.GAME_DATA_CATALOG.get_map(result.character.map_id)
                result.monsters = {m.object_id: copy.deepcopy(m) for m in result.current_map.monsters}
                # Use the real per-floor replacement path, including reused maps.
                result._configure_active_pve_monsters()
                boss = next(m for m in result.monsters.values()
                            if game.GAME_DATA_CATALOG.get_monster_definition(m.template_id).boss)
                result.monsters = {boss.object_id: boss}
                boss.x, boss.y, boss.foothold = result.current_map.ground_position(boss.x, boss.y, 0)
                boss.spawn_x, boss.spawn_y, boss.spawn_foothold = boss.x, boss.y, boss.foothold
                ground = max((f for f in result.current_map.footholds.values() if f.x1 != f.x2),
                             key=lambda f: f.y_at((f.left + f.right) // 2))
                result.x = (ground.left + ground.right) // 2
                result.y = ground.y_at(result.x)
                result.character.foothold = ground.foothold_id
                now = time.monotonic()
                result._tick_server_monsters(now)
                self.assertEqual(boss.target_character_id, result.character.character_id)
                for tick in range(1, 1201):
                    result._tick_server_monsters(now + tick * .05)
                    if result._broadcast_server_monster_attack.called:
                        break
                self.assertTrue(result._broadcast_server_monster_attack.called,
                                (number, boss.x, boss.y, boss.foothold))

    def test_training_instructor_keeps_existing_passive_aggro(self):
        result = arena()
        prepare_ai(result)
        start_arena(result)
        boss = enemies(result, True)[0]
        result.monsters = {boss.object_id: boss}
        result.x, result.y = boss.x - 200, boss.y
        result.character.foothold = boss.foothold
        result._tick_server_monsters(time.monotonic())
        self.assertEqual(boss.target_character_id, 0)
        result._broadcast_server_monster_attack.assert_not_called()

    def test_pain_event_bosses_seek_and_attack_players_across_konoha_platforms(self):
        event = next(e for e in game.GAME_DATA_CATALOG.scheduled_monster_events()
                     if e['groupId'] == 8)
        for mid in event['mobs']:
            with self.subTest(template=mid):
                result = arena()
                prepare_ai(result)
                result.active_copy_id = None
                result.character.map_id = event['maps'][0]
                result.current_map = game.GAME_DATA_CATALOG.get_map(result.character.map_id)
                spawn = result.current_map.spawn_portal()
                result._install_scheduled_monsters(
                    'monster-event:8', 'test-round', True, (mid,), ((spawn.x, spawn.y),),
                    first_attack=event['firstAttack'], publish=False)
                boss = next(iter(result.monsters.values()))
                # Deliberately choose the farthest other platform beyond the
                # authored small patrol span to reproduce the public event.
                ground = max((f for f in result.current_map.footholds.values() if f.x1 != f.x2),
                             key=lambda f: abs((f.left + f.right) // 2 - boss.x))
                result.x = (ground.left + ground.right) // 2
                result.y = ground.y_at(result.x)
                result.character.foothold = ground.foothold_id
                now = time.monotonic()
                result._tick_server_monsters(now)
                self.assertEqual(boss.target_character_id, result.character.character_id)
                for tick in range(1, 2401):
                    result._tick_server_monsters(now + tick * .05)
                    if result._broadcast_server_monster_attack.called:
                        break
                self.assertTrue(result._broadcast_server_monster_attack.called,
                                (mid, boss.x, boss.y, boss.foothold))

    def test_event_template_outside_scheduled_instance_does_not_get_mapwide_aggro(self):
        result = arena()
        prepare_ai(result)
        result.active_copy_id = None
        result.active_hero_copy_id = 1
        result.character.map_id = 100000000
        result.current_map = game.GAME_DATA_CATALOG.get_map(100000000)
        floor = next(f for f in result.current_map.footholds.values() if f.x1 != f.x2)
        x = (floor.left + floor.right) // 2
        boss = result._spawn_copy_monster(7000, 2200019, x, floor.y_at(x), floor.foothold_id)
        result.x, result.y = x + 200, floor.y_at(x + 200)
        result._tick_server_monsters(time.monotonic())
        self.assertEqual(boss.target_character_id, 0)

    def test_public_world_bosses_attack_nearby_players_without_first_attack_flag(self):
        for row in game.GAME_DATA_CATALOG.wang_boss_entries():
            with self.subTest(template=row['mobId']):
                result = arena()
                prepare_ai(result)
                result.active_copy_id = None
                result.copy_instance_id = 0
                result.character.map_id = row['mapId']
                result.current_map = game.GAME_DATA_CATALOG.get_map(row['mapId'])
                boss = copy.deepcopy(next(m for m in result.current_map.monsters
                                          if m.template_id == row['mobId']))
                result.monsters = {boss.object_id: boss}
                self.assertFalse(boss.first_attack)
                floor = result.current_map.foothold_below(boss.x, boss.y)
                result.x = max(floor.left, min(floor.right, boss.x - 200))
                result.y = floor.y_at(result.x)
                result.character.foothold = floor.foothold_id
                now = time.monotonic()
                result._tick_server_monsters(now)
                self.assertEqual(boss.target_character_id, result.character.character_id)
                for tick in range(1, 601):
                    result._tick_server_monsters(now + tick * .05)
                    if result._broadcast_server_monster_attack.called:
                        break
                self.assertTrue(result._broadcast_server_monster_attack.called)

    def test_world_boss_does_not_acquire_players_outside_chase_radius(self):
        result = arena()
        prepare_ai(result)
        result.active_copy_id = None
        result.copy_instance_id = 0
        result.character.map_id = 102030000
        result.current_map = game.GAME_DATA_CATALOG.get_map(102030000)
        boss = copy.deepcopy(next(m for m in result.current_map.monsters if m.template_id == 2100001))
        result.monsters = {boss.object_id: boss}
        result.x, result.y = boss.x + 5000, boss.y
        result.character.foothold = boss.foothold
        result._tick_server_monsters(time.monotonic())
        self.assertEqual(boss.target_character_id, 0)
        result._broadcast_server_monster_attack.assert_not_called()

    def test_every_public_world_boss_acquires_and_keeps_targets_up_to_double_radius(self):
        entries = [(row['mobId'], row['mapId']) for row in game.GAME_DATA_CATALOG.wang_boss_entries()]
        entries.append((game.FakeFlashSession.WORLD_BOSS_TEMPLATE_ID, game.FakeFlashSession.WORLD_BOSS_MAP_ID))
        for template_id, map_id in entries:
            with self.subTest(template=template_id):
                result = arena()
                prepare_ai(result)
                result.active_copy_id = None
                result.copy_instance_id = 0
                result.character.map_id = map_id
                result.current_map = None  # Isolate distance from map/platform path restrictions.
                result._monster_world_sessions = lambda: [result]
                unit = game.MonsterState(object_id=7000, template_id=template_id, hp=100, max_hp=100,
                                         x=0, y=0, spawn_x=0, spawn_y=0, next_move_at=float('inf'))
                result.monsters = {unit.object_id: unit}
                result.world_state = game.WorldMapState(result.monsters, result.drops, result.chests)
                self.assertFalse(unit.first_attack)
                result.x, result.y = 1500, 0  # Beyond the old 999-pixel radius.
                now = time.monotonic()
                result._tick_server_monsters(now)
                self.assertEqual(unit.target_character_id, result.character.character_id)
                result.x = 1998
                result._tick_server_monsters(now + .1)
                self.assertEqual(unit.target_character_id, result.character.character_id)
                result.x = 1999
                result._tick_server_monsters(now + .2)
                self.assertEqual(unit.target_character_id, 0)
                result._tick_server_monsters(now + .3)
                self.assertEqual(unit.target_character_id, 0)
                result._broadcast_server_monster_attack.assert_not_called()

    def test_world_boss_custom_default_and_frenzy_radii_are_doubled(self):
        result = arena()
        result.active_copy_id = None
        result.copy_instance_id = 0
        result.character.map_id = 102030000
        unit = game.MonsterState(template_id=2100001)
        definition = game.GAME_DATA_CATALOG.get_monster_definition(unit.template_id)
        self.assertEqual(result._monster_chase_distance(definition, unit), 1998)
        self.assertEqual(result._monster_chase_distance(replace(definition, area_chase=1400), unit), 2800)
        self.assertEqual(result._monster_chase_distance(replace(definition, area_chase=0), unit), 3200)
        unit.frenzied, unit.frenzy_chase_distance = True, 2200
        self.assertEqual(result._monster_chase_distance(definition, unit), 4400)

    def test_copy_trial_and_ordinary_monster_chase_ranges_are_preserved(self):
        result = arena()
        unit = game.MonsterState(template_id=2100001)
        definition = game.GAME_DATA_CATALOG.get_monster_definition(unit.template_id)
        result.character.map_id = 102030000
        for context in ('active_copy_id', 'active_hero_copy_id', 'active_pve_level', 'copy_instance_id'):
            with self.subTest(context=context):
                result.active_copy_id = result.active_hero_copy_id = None
                result.active_pve_level = result.copy_instance_id = 0
                setattr(result, context, 1)
                self.assertEqual(result._monster_chase_distance(definition, unit), 999)
        result.active_copy_id = result.active_hero_copy_id = None
        result.active_pve_level = result.copy_instance_id = 0
        for template_id in (5200017, 5200200, 5200201, 5200202, 2200019):
            unit = game.MonsterState(template_id=template_id)
            definition = game.GAME_DATA_CATALOG.get_monster_definition(template_id)
            self.assertEqual(result._monster_chase_distance(definition, unit), definition.area_chase)
        ordinary = replace(definition, boss=False, area_chase=999)
        self.assertEqual(result._monster_chase_distance(ordinary, unit), 320)

    def test_primary_madara_attacks_nearby_player_using_authored_floor_identity(self):
        result = arena()
        prepare_ai(result)
        del result._is_primary_world_boss_instance
        result.active_copy_id = None
        result.copy_instance_id = 0
        result.character.map_id = result.WORLD_BOSS_MAP_ID
        result.current_map = game.GAME_DATA_CATALOG.get_map(result.character.map_id)
        x, y = result.WORLD_BOSS_POSITION
        definition = game.GAME_DATA_CATALOG.get_monster_definition(result.WORLD_BOSS_TEMPLATE_ID)
        boss = game.MonsterState(
            object_id=result.WORLD_BOSS_OBJECT_ID, template_id=result.WORLD_BOSS_TEMPLATE_ID,
            x=x, y=y, foothold=result.WORLD_BOSS_FOOTHOLD,
            spawn_x=x, spawn_y=y, spawn_foothold=result.WORLD_BOSS_FOOTHOLD,
            max_hp=definition.max_hp, hp=definition.max_hp)
        result.monsters = {boss.object_id: boss}
        floor = result.current_map.foothold_below(x, y)
        result.x = x - 50
        result.y = floor.y_at(result.x)
        result.character.foothold = floor.foothold_id
        result._tick_server_monsters(time.monotonic())
        self.assertEqual(boss.target_character_id, result.character.character_id)
        result._broadcast_server_monster_attack.assert_called_once()


if __name__ == '__main__':
    unittest.main(verbosity=2)
