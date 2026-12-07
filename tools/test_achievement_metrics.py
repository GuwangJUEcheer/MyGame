"""Achievements whose GameData condition used to be computed from the wrong metric: pet stage / rarity / savvy / potential / skills,
insect stage = strength level, spare weapons / 忍服, 结印 completion and 全身满星 now follow what the node description asks for."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
PET_TABLE, EQUIPMENT_TABLE, SEAL_TABLE = 4, 4, 3
PET_STAGE_NODES = {4: 14, 5: 15, 6: 16, 7: 17, 8: 18, 9: 19, 10: 20}      # stage -> node
RARE_PET, FULL_SAVVY, FULL_POTENTIAL, EIGHT_SKILLS, INSECT_11, INSECT_12, FULL_STAR_SET = 21, 22, 23, 24, 25, 26, 5
SEAL_NODES = {1: 26, 5: 27, 9: 28, 12: 29}                                  # seals finished -> node
INSECT_ID = 1_310_001
SIXTH_STAGE_WEAPON, SIXTH_STAGE_CLOTHES = 1_010_061, 1_030_061
WEAPON_5_STAR, WEAPON_10_STAR, CLOTHES_5_STAR, WEAPON_STAGE_6, CLOTHES_STAGE_6, WU_GONG_100 = 1, 2, 3, 9, 10, 11
LOGIN_2_DAYS, LOGIN_4_DAYS, STREAK_100, STREAK_200, STREAK_300 = 5, 6, 15, 16, 17
SAME_STAGE_SET, JOIN_FAMILY = 11, 5


class AchievementMetricTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='achievement-metrics-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.state = self.store.state
        self.state.pets.clear()
        self.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def earned(self, tab, nodes):
        by_index = {d.index: d for d in self.catalog.achievement_definitions(tab)}
        return [node for node in nodes if self.session._achievement_is_gained(by_index[node])]

    def add_pet(self, unique_id=90_002, **fields):
        self.state.pets[unique_id] = game.PetState(unique_id=unique_id, **fields)

    def test_pet_stage_counts_every_line_not_only_item_ids_1xx(self):
        self.add_pet(item_id=207)          # a 2xx line pet of stage 7
        self.assertEqual(self.earned(PET_TABLE, PET_STAGE_NODES.values()), [14, 15, 16, 17])

    def test_rare_pet_is_not_granted_by_the_starter_companion(self):
        self.add_pet(game.STARTER_PET_UNIQUE_ID, aptitude=4)
        self.assertEqual(self.earned(PET_TABLE, [RARE_PET]), [])
        self.add_pet(aptitude=4)
        self.assertEqual(self.earned(PET_TABLE, [RARE_PET]), [RARE_PET])

    def test_full_savvy_needs_the_savvy_cap(self):
        self.add_pet(savvy=99)
        self.assertEqual(self.earned(PET_TABLE, [FULL_SAVVY]), [])
        self.state.pets[90_002].savvy = 100
        self.assertEqual(self.earned(PET_TABLE, [FULL_SAVVY]), [FULL_SAVVY])

    def test_full_potential_needs_all_four_potentials_at_their_cap(self):
        self.add_pet(potential_real_atk=80, potential_real_def=80, potential_real_dex=80, potential_real_str=79)
        self.assertEqual(self.earned(PET_TABLE, [FULL_POTENTIAL]), [])
        self.state.pets[90_002].potential_real_str = 80
        self.assertEqual(self.earned(PET_TABLE, [FULL_POTENTIAL]), [FULL_POTENTIAL])

    def test_eight_skills_are_counted_on_one_pet(self):
        self.add_pet(skills={skill: game.SkillState(skill) for skill in range(101, 108)})
        self.assertEqual(self.earned(PET_TABLE, [EIGHT_SKILLS]), [])
        self.state.pets[90_002].skills[108] = game.SkillState(108)
        self.assertEqual(self.earned(PET_TABLE, [EIGHT_SKILLS]), [EIGHT_SKILLS])

    def test_insect_stage_is_the_strength_level_of_an_insect_anywhere_in_the_bag_warehouse_or_equipped(self):
        self.state.storage[7] = game.InventoryItem(INSECT_ID, 7, strength_level=11)
        self.assertEqual(self.earned(PET_TABLE, [INSECT_11, INSECT_12]), [INSECT_11])
        self.state.inventory[-200] = game.InventoryItem(INSECT_ID, -200, strength_level=12)
        self.assertEqual(self.earned(PET_TABLE, [INSECT_11, INSECT_12]), [INSECT_11, INSECT_12])

    def test_a_spare_ten_star_weapon_in_the_bag_or_warehouse_counts_for_the_weapon_node(self):
        self.state.inventory[7] = game.InventoryItem(SIXTH_STAGE_WEAPON, 7, strength_level=10)
        self.assertEqual(self.earned(EQUIPMENT_TABLE, [WEAPON_5_STAR, WEAPON_10_STAR, CLOTHES_5_STAR]), [WEAPON_5_STAR, WEAPON_10_STAR])

    def test_stage_six_gear_is_matched_to_its_kind_wherever_it_is_held(self):
        self.state.storage[3] = game.InventoryItem(SIXTH_STAGE_CLOTHES, 3)
        self.assertEqual(self.earned(EQUIPMENT_TABLE, [WEAPON_STAGE_6, CLOTHES_STAGE_6]), [CLOTHES_STAGE_6])

    def test_wu_gong_needs_strictly_more_levels_than_the_threshold(self):
        self.state.skills[1] = game.SkillState(1, 100)
        self.assertEqual(self.earned(SEAL_TABLE, [WU_GONG_100]), [])
        self.state.skills[1].level = 101
        self.assertEqual(self.earned(SEAL_TABLE, [WU_GONG_100]), [WU_GONG_100])

    def test_consecutive_login_node_needs_a_run_of_days_not_just_a_count_of_days(self):
        progression = self.state.progression
        progression.weekly_login_week_key = self.session._weekly_login_key()
        progression.weekly_login_dates = ['2026-12-01', '2026-12-03', '2026-12-05']
        self.assertEqual(self.earned(1, [LOGIN_2_DAYS, LOGIN_4_DAYS]), [])
        progression.weekly_login_dates = ['2026-12-01', '2026-12-02', '2026-12-04']
        self.assertEqual(self.earned(1, [LOGIN_2_DAYS, LOGIN_4_DAYS]), [LOGIN_2_DAYS])

    def test_streak_nodes_follow_the_best_single_kill_streak(self):
        self.state.progression.lianzhan_best = 250
        self.assertEqual(self.earned(5, [STREAK_100, STREAK_200, STREAK_300]), [STREAK_100, STREAK_200])

    def test_same_stage_set_needs_all_twelve_slots_worn_at_one_stage(self):
        for slot in range(-1, -13, -1):
            self.state.inventory[slot] = game.InventoryItem(SIXTH_STAGE_WEAPON, slot)
        self.assertEqual(self.earned(EQUIPMENT_TABLE, [SAME_STAGE_SET]), [SAME_STAGE_SET])
        self.state.inventory[-5] = game.InventoryItem(1_010_071, -5)
        self.assertEqual(self.earned(EQUIPMENT_TABLE, [SAME_STAGE_SET]), [])

    def test_family_node_is_earned_while_in_a_family(self):
        self.assertEqual(self.earned(2, [JOIN_FAMILY]), [])
        self.state.progression.family_joined = True
        self.assertEqual(self.earned(2, [JOIN_FAMILY]), [JOIN_FAMILY])

    def test_a_seal_counts_only_when_its_training_is_finished(self):
        progression = self.state.progression
        self.assertEqual(self.earned(SEAL_TABLE, SEAL_NODES.values()), [])          # stage 1: still training 子印
        progression.stages['结印'] = 2
        self.assertEqual(self.earned(SEAL_TABLE, SEAL_NODES.values()), [26])
        progression.stages['结印'] = 12
        self.assertEqual(self.earned(SEAL_TABLE, SEAL_NODES.values()), [26, 27, 28])      # 11 seals done
        progression.stage_progress['结印'] = self.session._jie_yin_stage_requirements(12)[1]
        self.assertEqual(self.earned(SEAL_TABLE, SEAL_NODES.values()), [26, 27, 28, 29])

    def test_full_star_set_needs_twelve_body_slots_at_ten_stars(self):
        for slot in range(-1, -13, -1):
            self.state.inventory[slot] = game.InventoryItem(11_000_000 + abs(slot), slot, strength_level=10)
        self.assertEqual(self.earned(EQUIPMENT_TABLE, [FULL_STAR_SET]), [FULL_STAR_SET])
        self.state.inventory[-12].strength_level = 9
        self.assertEqual(self.earned(EQUIPMENT_TABLE, [FULL_STAR_SET]), [])


if __name__ == '__main__':
    unittest.main()
