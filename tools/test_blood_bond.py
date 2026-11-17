"""Blood Bond regressions with real map/catalog data and disposable sessions."""
import os
from pathlib import Path
import sys
import tempfile
import time
import unittest
from unittest.mock import Mock, patch
import struct

_sandbox = tempfile.TemporaryDirectory(prefix="blood-bond-tests-")
os.environ["NARUTO_MULTIPLAYER_ROOT"] = str(Path(_sandbox.name) / "accounts")
os.environ["NARUTO_SAVE_PATH"] = str(Path(_sandbox.name) / "default.json")
sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))

import fake_flash_server as game
import amf3rt as amf
import patch_blood_bond as data_patch
from test_monster_rewards import session, kill
from test_training_arena import prepare_ai


def bond():
    result = session()
    del result._record_copy_kill
    result.character.level = 124
    result.character.map_id = 402_000_000
    result.current_map = game.GAME_DATA_CATALOG.get_map(result.character.map_id)
    result.active_copy_id = 7
    result.active_copy_finished = False
    result.active_copy_wave_index = -1
    result.active_copy_kills = result.active_copy_target_kills = 0
    result.active_copy_affinity = 0
    result.active_copy_last_affinity_notice = 0.0
    result.active_copy_waves = game.GAME_DATA_CATALOG.copy_wave_plan(7, 124)
    result._complete_active_copy = Mock(side_effect=lambda: setattr(result, "active_copy_finished", True))
    result.wire_mode = "text"
    return result


def commons(result):
    return [m for m in result.monsters.values() if m.hp > 0 and m.copy_affinity >= 0]


def bosses(result):
    return [m for m in result.monsters.values() if m.hp > 0 and
            game.GAME_DATA_CATALOG.get_monster_definition(m.template_id).boss]


class BloodBondTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(prefix="blood-bond-catalog-")
        cls.source = (data_patch.ROOT / "dat/GameData.dat").read_bytes()
        cls.candidate = data_patch.patch(cls.source)
        cls.path = Path(cls.temp.name) / "GameData.dat"
        cls.path.write_bytes(cls.candidate)
        cls.catalog_patch = patch.object(game, "GAME_DATA_CATALOG", game.GameDataCatalog(cls.path))
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()
        cls.temp.cleanup()

    def test_data_patch_is_idempotent_and_leaves_other_sections_unchanged(self):
        self.assertEqual(data_patch.patch(self.candidate), self.candidate)
        before = data_patch.fields(amf.Parser(self.source).value())
        after = data_patch.fields(amf.Parser(self.candidate).value())
        for key in before.keys() - {"Mob", "String", "Etc"}:
            self.assertEqual(amf.write(before[key]), amf.write(after[key]), key)
        for section, allowed in (("Etc", {"FuBen"}), ("String", {"Mob"})):
            for key, value in data_patch.fields(before[section]).items():
                if key not in allowed:
                    self.assertEqual(amf.write(value), amf.write(data_patch.fields(after[section])[key]), key)
        old_copies = data_patch.fields(data_patch.unpack(data_patch.fields(before["Etc"])["FuBen"]))
        new_copies = data_patch.fields(data_patch.unpack(data_patch.fields(after["Etc"])["FuBen"]))
        for key in old_copies.keys() - {"6"}:
            self.assertEqual(amf.write(old_copies[key]), amf.write(new_copies[key]), key)
        old_mobs, new_mobs = data_patch.fields(before["Mob"]), data_patch.fields(after["Mob"])
        changed = {str(base + index) for base in (5_800_000, 5_900_000) for index in range(101)}
        self.assertEqual(new_mobs.keys() - old_mobs.keys(), changed - old_mobs.keys())
        for key in old_mobs.keys() - changed:
            self.assertEqual(old_mobs[key], new_mobs[key], key)

    def test_three_waves_have_twenty_commons_and_one_mizuki_from_entry(self):
        for level in (50, 110, 124, 150):
            plan = game.GAME_DATA_CATALOG.copy_wave_plan(7, level)
            self.assertEqual(len(plan), 3)
            self.assertEqual([sum(not game.GAME_DATA_CATALOG.get_monster_definition(mid).boss for mid in row)
                              for row in plan], [20, 20, 20])
            boss = [game.GAME_DATA_CATALOG.get_monster_definition(mid) for mid in plan[0]
                    if game.GAME_DATA_CATALOG.get_monster_definition(mid).boss]
            self.assertEqual([(row.name, row.level, row.can_jump) for row in boss], [("【BOSS】水木", level, False)])
            self.assertTrue(all(len(row) == 20 for row in plan[1:]))

    def test_only_full_wave_clear_advances_and_sixtieth_kill_unlocks_same_boss(self):
        result = bond()
        result._spawn_next_copy_wave([result])
        boss = bosses(result)[0]
        self.assertEqual((boss.foothold, boss.y), (13, 640))
        for wave in range(3):
            self.assertTrue(boss.copy_invincible)
            self.assertEqual(result.active_copy_wave_index, wave)
            self.assertEqual(len(commons(result)), 20)
            self.assertEqual({m.foothold for m in commons(result)}, {3})
            self.assertEqual([sum(m.copy_affinity == color for m in commons(result)) for color in (0, 1)], [10, 10])
            for index, monster in enumerate(list(commons(result))):
                monster.hp = 0
                result._record_copy_kill(monster)
                if index < 19:
                    self.assertEqual(result.active_copy_wave_index, wave)
                    self.assertFalse(result._spawn_next_copy_wave([result]))
            self.assertFalse(result.active_copy_finished)
        self.assertIs(bosses(result)[0], boss)
        self.assertFalse(boss.copy_invincible)
        self.assertEqual(len(commons(result)), 0)
        unlock = f"{int(game.ServerOpcode.MOB_INVINCIBLE)}:{boss.object_id}:false"
        self.assertEqual(result.messages.count(unlock), 1)
        boss.hp = 0
        result._record_copy_kill(boss)
        self.assertTrue(result.active_copy_finished)
        result._complete_active_copy.assert_called_once()

    def test_native_client_cannot_bypass_boss_immunity_even_with_a_death_claim(self):
        result = bond()
        result._spawn_next_copy_wave([result])
        boss = bosses(result)[0]
        old_hp = boss.hp
        for damage, alive in ((old_hp, False), (0, False), (old_hp, True)):
            hit = result._settle_client_pve_claim(boss, (damage, True, alive))
            self.assertEqual((hit.damage, boss.hp), (0, old_hp))
        self.assertEqual(result._apply_copy_damage_rules(boss, old_hp), 0)

    def test_actors_stay_on_their_platform_even_when_target_is_on_other_floor(self):
        for player_floor in (3, 13):
            result = bond()
            prepare_ai(result)
            result.monster_motion_signatures = {}
            result._spawn_next_copy_wave([result])
            floor = result.current_map.footholds[player_floor]
            result.x = (floor.left + floor.right) // 2
            result.y, result.character.foothold = floor.y_at(result.x), player_floor
            original_floors = {m.object_id: m.foothold for m in result.monsters.values()}
            for monster in result.monsters.values():
                monster.target_character_id = result.character.character_id
                monster.engaged_character_ids.add(result.character.character_id)
            now = time.monotonic()
            for tick in range(200):
                result._tick_server_monsters(now + tick * .1)
            self.assertEqual({m.object_id: m.foothold for m in result.monsters.values()}, original_floors)

    def test_fatal_critical_wave_clear_sends_removal_before_spawning_next_wave(self):
        result = bond()
        result._spawn_next_copy_wave([result])
        defeated = list(commons(result))
        for monster in defeated:
            monster.hp = 0
            result._handle_monster_killed(monster, critical=True)
        self.assertEqual(result.active_copy_wave_index, 1)
        self.assertEqual(len(commons(result)), 20)
        self.assertEqual(result.pending_monster_kills, {})
        for monster in defeated:
            removal = f"{int(game.ServerOpcode.KILL_MONSTER)}:{monster.object_id}:"
            self.assertEqual(sum(message.startswith(removal) for message in result.messages), 1)
            self.assertNotIn(monster.object_id, result.monsters)

    def test_area_kill_unlocks_boss_and_notifies_only_once(self):
        result = bond()
        result._spawn_next_copy_wave([result])
        for wave in range(3):
            defeated = list(commons(result))
            for monster in defeated:
                monster.hp = 0
            for monster in defeated:
                result._handle_monster_killed(monster)
            self.assertEqual(result.active_copy_wave_index, min(wave + 1, 2))
        self.assertFalse(bosses(result)[0].copy_invincible)
        self.assertEqual(sum("三波普通怪物已经清光" in text for text in result.messages), 1)

    def test_native_mismatched_chakra_shows_notice_and_does_not_trust_death_flag(self):
        result = bond()
        monster = game.MonsterState(hp=10_000, max_hp=10_000, copy_affinity=1)
        hit = result._settle_client_pve_claim(monster, (1000, False, False))
        self.assertEqual((hit.damage, monster.hp), (100, 9900))
        self.assertTrue(any("查克拉属性不符，请攻击黄色" in text for text in result.messages))
        notices = len(result.messages)
        result._settle_client_pve_claim(monster, (1000, False, True))
        self.assertEqual(len(result.messages), notices)
        result.active_copy_affinity = 1
        result._settle_client_pve_claim(monster, (1000, False, True))
        self.assertEqual(monster.hp, 8800)

    def test_native_colour_and_immunity_packets_match_flash_decoders(self):
        result = bond()
        packets = []
        result.send_original_packet = lambda opcode, body: packets.append((int(opcode), body))
        self.assertTrue(result._send_original_core_text(2310, ["2310", "1015", "2"]))
        self.assertEqual(packets[-1], (2310, struct.pack("<iB", 1015, 2)))
        self.assertTrue(result._send_original_core_text(2311, ["2311", "6020", "false"]))
        self.assertEqual(packets[-1], (2311, struct.pack("<iB", 6020, 0)))
        result._spawn_next_copy_wave([result])
        boss = bosses(result)[0]
        self.assertEqual(result._monster_spawn_payload(boss).split(":")[21:23], ["0", "true"])
        self.assertEqual(result._monster_spawn_payload(commons(result)[0]).split(":")[21:23], ["1", "false"])

    def test_only_three_percent_of_commons_roll_the_five_times_money_variant(self):
        result = bond()
        normal = game.GAME_DATA_CATALOG.get_monster_definition(5_800_060)
        boss = game.GAME_DATA_CATALOG.get_monster_definition(5_900_060)
        result.random.randrange = lambda stop: 299
        self.assertEqual(result._roll_elite_affixes(normal), (game.EliteAffix(0, 5, 10_000),))
        self.assertEqual(result._roll_elite_affixes(boss), ())
        result.random.randrange = lambda stop: 300
        self.assertEqual(result._roll_elite_affixes(normal), ())

    def test_commons_drop_only_gold_bags_and_mutants_get_five_times(self):
        for mutant, roll, expected in ((False, 499, 11000), (False, 500, None), (True, 9999, 55000)):
            result = session()
            result.active_copy_id = 7
            result.random.randrange = lambda *args: roll
            affixes = (game.EliteAffix(0, 5, 10_000),) if mutant else ()
            drops = kill(result, 5_800_060, elite_affixes=affixes)
            self.assertEqual([drop.item_id for drop in drops], [] if expected is None else [expected])
            self.assertTrue(all(drop.is_money for drop in drops))

    def test_party_uses_highest_level_and_receives_opposite_colours(self):
        low, high = bond(), bond()
        low.character.level, high.character.level = 50, 150
        low.character.character_id, high.character.character_id = 10, 20
        members = [low, high]
        low.pending_copy_id = 7
        low._copy_party_members = lambda config: members
        for member in members:
            member._consume_copy_entry = lambda copy_id: True
            def warp(map_id, member=member):
                member.character.map_id = map_id
                member.current_map = game.GAME_DATA_CATALOG.get_map(map_id)
                member.monsters = low.monsters
            member._warp_to_map = warp
        low._enter_pending_copy()
        self.assertEqual({low.active_copy_affinity, high.active_copy_affinity}, {0, 1})
        self.assertIs(low.monsters, high.monsters)
        self.assertEqual(game.GAME_DATA_CATALOG.get_monster_definition(bosses(low)[0].template_id).level, 150)
        self.assertTrue(any("你获得了" in text for text in low.messages))
        self.assertTrue(any("你获得了" in text for text in high.messages))
        high._active_copy_members = lambda: members
        for monster in list(commons(high)):
            monster.hp = 0
            high._record_copy_kill(monster)
        self.assertEqual((low.active_copy_wave_index, high.active_copy_wave_index), (1, 1))
        self.assertEqual((low.active_copy_target_kills, high.active_copy_target_kills), (20, 20))


if __name__ == "__main__":
    unittest.main(verbosity=2)
