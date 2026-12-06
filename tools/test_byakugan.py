"""白眼: its own page beside the 写轮眼, opened with 柔拳灵符 and filled with 叛忍精魄."""
import contextlib
import io
from pathlib import Path
import random
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
ROUQUAN_TALISMAN, REBEL_NINJA_SPIRIT = 16000057, 15022016     # the first stage is filled with 基础精华
TALISMANS_NEEDED, SPIRITS_NEEDED = 100, 600
SIX_PATHS_ESSENCE = 15022015
FULL_STATS = {'maxhp': 300_000, 'atk': 200_000, 'def': 100_000, 'damage_reduce': 10,      # the 800万 budget (docs/数值方案2); avd and bsk are per mille
              'damage_reflect': 10, 'avd': 200, 'bsk': 100, 'atkspeed': 300}


class ByakuganCase(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='byakugan-player-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.store.state.inventory.clear()
        self.sent, self.chat = [], []
        s.send_text = self.sent.append
        s.send_original_packet = lambda *args: None
        s._send_all_stats = lambda *args, **kwargs: None
        s._send_system_chat = self.chat.append
        s.random = random.Random(3)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def request(self, action):
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_byakugan(f'{game.op(game.ClientOpcode.BYAKUGAN_ACTION)}:{game.op(action)}')

    def set_rouquan_stage(self, stage):
        self.store.state.progression.stages['柔拳'] = stage

    def set_state(self, stage, progress=0):
        self.store.state.progression.stages[game.BYAKUGAN_STATE_KEY] = stage
        self.store.state.progression.stage_progress[game.BYAKUGAN_STATE_KEY] = progress


class ByakuganTests(ByakuganCase):
    def test_the_first_stage_is_filled_with_six_hundred_basic_essences(self):
        self.assertEqual(self.catalog.cultivation_max_stage(game.BYAKUGAN_CONFIG), 2)
        self.assertEqual(self.catalog.cultivation_progress_requirement(game.BYAKUGAN_CONFIG, 1), SPIRITS_NEEDED)

    def test_a_hundred_talismans_open_the_byakugan(self):
        self.set_rouquan_stage(game.BYAKUGAN_OPEN_ROUQUAN_STAGE)
        self.session._add_inventory_item(ROUQUAN_TALISMAN, TALISMANS_NEEDED)
        self.request(game.ByakuganRequest.OPEN)
        self.assertEqual(self.session._byakugan_stage(), game.BYAKUGAN_OPEN_STAGE)

    def test_ninety_nine_talismans_do_not(self):
        self.set_rouquan_stage(game.BYAKUGAN_OPEN_ROUQUAN_STAGE)
        self.session._add_inventory_item(ROUQUAN_TALISMAN, TALISMANS_NEEDED - 1)
        self.request(game.ByakuganRequest.OPEN)
        self.assertEqual(self.session._byakugan_stage(), 0)

    def test_a_fist_below_the_eight_trigrams_palm_wave_cannot_open_the_byakugan(self):
        self.set_rouquan_stage(game.BYAKUGAN_OPEN_ROUQUAN_STAGE - 1)
        self.session._add_inventory_item(ROUQUAN_TALISMAN, TALISMANS_NEEDED)
        self.request(game.ByakuganRequest.OPEN)
        self.assertEqual(self.session._byakugan_stage(), 0)

    def test_using_a_basic_essence_from_the_bag_fills_the_bar(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE)
        self.session._add_inventory_item(REBEL_NINJA_SPIRIT, 50)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._use_byakugan_essence(REBEL_NINJA_SPIRIT, 50)
        self.assertEqual(self.session._byakugan_progress(), 50)

    def test_the_six_paths_essence_is_refused_in_the_first_stage(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE)
        self.session._add_inventory_item(SIX_PATHS_ESSENCE, 5)
        self.session._use_byakugan_essence(SIX_PATHS_ESSENCE, 5)
        self.assertEqual(self.session._byakugan_progress(), 0)

    def test_spirits_fill_the_bar(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE)
        self.session._add_inventory_item(REBEL_NINJA_SPIRIT, 50)
        self.request(game.ByakuganRequest.FEED)
        self.assertEqual(self.session._byakugan_progress(), 50)

    def test_only_what_the_bar_still_takes_is_used(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED - 30)
        self.session._add_inventory_item(REBEL_NINJA_SPIRIT, 99)
        self.request(game.ByakuganRequest.FEED)
        self.assertEqual((self.session._byakugan_progress(), self.session._inventory_item_quantity(REBEL_NINJA_SPIRIT)),
                         (SPIRITS_NEEDED, 69))

    def test_feeding_before_opening_does_nothing(self):
        self.session._add_inventory_item(REBEL_NINJA_SPIRIT, 10)
        self.request(game.ByakuganRequest.FEED)
        self.assertEqual(self.session._inventory_item_quantity(REBEL_NINJA_SPIRIT), 10)

    def test_every_request_reports_the_status(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, 7)
        self.request(game.ByakuganRequest.STATUS)
        self.assertEqual(self.sent[-1], f'{game.op(game.ServerOpcode.BYAKUGAN_ACTION)}:0:1:7:0')

    def test_a_full_bar_grants_the_stated_stats(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        self.assertEqual(self.session._byakugan_attributes(), FULL_STATS)

    def test_the_stats_grow_with_the_bar(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED // 2)
        self.assertEqual(self.session._byakugan_attributes()['maxhp'], FULL_STATS['maxhp'] // 2)

    def test_a_full_byakugan_multiplies_the_fist_bonuses_by_five(self):
        self.store.state.progression.stages['柔拳'] = 3
        self.set_state(game.BYAKUGAN_OPEN_STAGE, 0)
        before = self.session._rouquan_current_attributes(3, '柔拳')
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        after = self.session._rouquan_current_attributes(3, '柔拳')
        self.assertEqual(after, {name: value * 5 for name, value in before.items()})

    def test_a_full_byakugan_leaves_the_fist_speeds_alone(self):
        self.store.state.progression.stages['柔拳'] = 11
        self.set_state(game.BYAKUGAN_OPEN_STAGE, 0)
        before = self.session._rouquan_current_attributes(11, '柔拳')
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        after = self.session._rouquan_current_attributes(11, '柔拳')
        self.assertEqual((after['wlkspeed'], after['atkspeed']), (before['wlkspeed'], before['atkspeed']))

    def test_walk_speed_never_passes_the_cap(self):
        self.session._editor_buff_bonus = lambda name: 5000
        self.assertEqual(self.session._current_walk_speed(), game.WALK_SPEED_CAP)

    def test_each_fist_stage_from_eight_to_eleven_adds_ten_walk_speed(self):
        added = [game.FakeFlashSession._cultivation_attributes_from_catalog('RouQuan', stage)['wlkspeed'] for stage in (8, 9, 10, 11)]
        self.assertEqual(added, [10, 10, 10, 10])

    def test_eight_trigrams_palm_does_double_damage_only_with_a_full_byakugan(self):
        palm = self.catalog.get_skill_definition(game.EIGHT_TRIGRAMS_PALM_SKILL_ID)
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED - 1)
        before = self.session._byakugan_skill_damage_multiplier(palm)
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        self.assertEqual((before, self.session._byakugan_skill_damage_multiplier(palm)), (1, 2))

    def test_an_opened_byakugan_earns_the_six_paths_descendant_title(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, 0)
        self.assertIn(23, self.session._ranking_title_ids())

    def test_a_closed_byakugan_earns_no_title(self):
        self.assertNotIn(23, self.session._ranking_title_ids())

ESSENCE, RINNEGAN_TALISMAN = 15_022_015, 16_000_062
TENSEIGAN = game.BYAKUGAN_TENSEIGAN_STAGE


class TenseiganTests(ByakuganCase):
    """The second stage: a stage-up with 轮回灵符 from a full 白眼, then 700 六道精华."""

    def set_blessing(self, value):
        self.store.state.progression.stage_progress[game.BYAKUGAN_BLESSING_KEY] = value

    def full_byakugan_with_talismans(self, blessing, talismans=10):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        self.set_blessing(blessing)
        self.session._add_inventory_item(RINNEGAN_TALISMAN, talismans)

    def test_a_bar_that_is_not_full_cannot_break_through(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED - 1)
        self.set_blessing(1_000)
        self.session._add_inventory_item(RINNEGAN_TALISMAN, 10)
        self.request(game.ByakuganRequest.BREAKTHROUGH)
        self.assertEqual(self.session._byakugan_stage(), game.BYAKUGAN_OPEN_STAGE)

    def test_a_thousand_blessing_breaks_through_and_costs_ten_talismans(self):
        self.full_byakugan_with_talismans(1_000, 12)
        self.request(game.ByakuganRequest.BREAKTHROUGH)
        self.assertEqual((self.session._byakugan_stage(), self.session._byakugan_progress(), self.session._inventory_item_quantity(RINNEGAN_TALISMAN)),
                         (TENSEIGAN, 0, 2))

    def test_below_nine_hundred_blessing_a_try_only_adds_one_to_three_blessing(self):
        self.full_byakugan_with_talismans(899)
        self.request(game.ByakuganRequest.BREAKTHROUGH)
        self.assertEqual((self.session._byakugan_stage(), 900 <= self.session._byakugan_blessing() <= 902), (game.BYAKUGAN_OPEN_STAGE, True))

    def test_without_ten_talismans_nothing_is_tried(self):
        self.full_byakugan_with_talismans(1_000, 9)
        self.request(game.ByakuganRequest.BREAKTHROUGH)
        self.assertEqual(self.session._byakugan_stage(), game.BYAKUGAN_OPEN_STAGE)

    def test_seven_hundred_essences_fill_the_tenseigan_bar(self):
        self.set_state(TENSEIGAN)
        self.session._add_inventory_item(ESSENCE, 800)
        self.request(game.ByakuganRequest.FEED)
        self.assertEqual((self.session._byakugan_progress(), self.session._inventory_item_quantity(ESSENCE)), (700, 100))

    def test_a_full_tenseigan_adds_the_rinnegan_sized_stats_to_the_full_byakugan(self):
        self.set_state(TENSEIGAN, 700)
        stats = self.session._byakugan_attributes()
        self.assertEqual((stats['maxhp'], stats['atk'], stats['def']), (300_000 + 1_800_000, 200_000 + 1_200_000, 100_000 + 550_000))

    def test_the_fist_bonus_and_the_palm_bonus_stay_after_the_breakthrough(self):
        palm = self.catalog.get_skill_definition(game.EIGHT_TRIGRAMS_PALM_SKILL_ID)
        self.set_state(TENSEIGAN, 0)
        self.assertEqual(self.session._byakugan_skill_damage_multiplier(palm), 2)

    def test_the_status_carries_the_blessing(self):
        self.set_state(game.BYAKUGAN_OPEN_STAGE, SPIRITS_NEEDED)
        self.set_blessing(321)
        self.request(game.ByakuganRequest.STATUS)
        self.assertEqual(self.sent[-1], f'{game.op(game.ServerOpcode.BYAKUGAN_ACTION)}:0:1:{SPIRITS_NEEDED}:321')


class EssenceDropTests(unittest.TestCase):
    def rows(self, level):
        return game.FakeFlashSession._world_boss_essence_rows(type('Definition', (), {'level': level}))

    def test_below_level_80_the_essence_is_the_basic_one(self):
        self.assertEqual([row['itemId'] for row in self.rows(79)], [game.BASIC_ESSENCE_ID])

    def test_level_20_drops_ten_basic_at_ten_percent(self):
        self.assertEqual([(row['count'], row['prob10000']) for row in self.rows(20)], [(10, 1_000)])

    def test_level_70_drops_sixty_basic_for_certain(self):
        self.assertEqual([(row['count'], row['prob10000']) for row in self.rows(70)], [(60, 10_000)])

    def test_level_80_drops_ten_at_ten_percent(self):
        self.assertEqual([(row['count'], row['prob10000']) for row in self.rows(80)], [(10, 1_000)])

    def test_level_180_and_above_drop_sixty_for_certain(self):
        self.assertEqual([(row['count'], row['prob10000']) for row in self.rows(200)], [(60, 10_000)])

    def test_neji_drops_twenty_for_certain(self):
        self.assertIn((game.SIX_PATHS_ESSENCE_ID, 20, 10_000), game.NEJI_PRIZES)

class BasicEssenceMonsterDropTests(ByakuganCase):
    MONSTER = 1_000_047

    def rolls(self, level, spirits, lucky=True):
        candidates = (15_022_001,) if spirits else ()
        with patch.object(self.catalog, 'normal_rare_drop_candidates', return_value=candidates),                 patch.object(self.session.random, 'randrange', return_value=0 if lucky else 9_999):
            return self.session._basic_essence_rolls(self.MONSTER, level)

    def test_a_monster_without_spirits_drops_one_basic_essence(self):
        self.assertEqual(self.rolls(50, spirits=False), [(game.BASIC_ESSENCE_ID, 2, 1)])

    def test_a_monster_that_drops_spirits_drops_none(self):
        self.assertEqual(self.rolls(50, spirits=True), [])

    def test_the_chance_is_one_percent_at_level_one_and_five_at_level_180(self):
        with patch.object(self.catalog, 'normal_rare_drop_candidates', return_value=()),                 patch.object(self.session.random, 'randrange', return_value=100) as roll:
            low = self.session._basic_essence_rolls(self.MONSTER, 1)
            roll.return_value = 499
            high = self.session._basic_essence_rolls(self.MONSTER, 180)
        self.assertEqual((low, len(high)), ([], 1))

    def test_a_bad_roll_drops_nothing(self):
        self.assertEqual(self.rolls(180, spirits=False, lucky=False), [])

