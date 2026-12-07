"""Isolated reward regressions using real GameData and editor rules, never player saves."""
import contextlib
import copy
import io
from pathlib import Path
import random
import struct
import threading
import time
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game
import patch_money_drop_icons as icons


def session(seed=1):
    result = game.FakeFlashSession.__new__(game.FakeFlashSession)
    result.store = SimpleNamespace(
        lock=threading.RLock(), save=Mock(),
        state=SimpleNamespace(
            character=SimpleNamespace(map_id=109_010_000, level=100, name="test", character_id=1, hp=100),
            pets={}, original_quests={}, inventory={}, money=0,
            quest=SimpleNamespace(state=0),
            progression=SimpleNamespace(
                total_monster_kills=0, trial_active=False, trial_kills=0,
                stage_progress={}, stages={},
            ),
        ),
    )
    result.random = random.Random(seed)
    result.combat_lock = threading.RLock()
    result.hub = None
    result.line_id = 1
    result.active_copy_id = result.active_hero_copy_id = None
    result.active_pve_level = 0
    result.arena_monster = result.arena_opponent = None
    result.copy_instance_id = 0
    result.pending_monster_kills = {}
    result.next_drop_object_id = 1
    result.monsters, result.drops, result.chests = {}, {}, {}
    result.world_state = game.WorldMapState(result.monsters, result.drops, result.chests)
    result.x, result.y = 435, 441
    result.messages = []
    result.send_text = result._send_visible = result.messages.append
    result._send_system_chat = result.messages.append
    result._send_drop = Mock()
    result._next_drop_position = lambda x, y, foothold, **kwargs: (x, y, foothold)
    result._scheduled_monster_event_for_instance = lambda monster: None
    result._is_primary_world_boss_instance = lambda monster: False
    result._monster_respawn_delay = lambda *args: 30
    result._monster_experience_reward = lambda amount: amount
    result._monster_drop_rate_multiplier = lambda *args: 1.0
    for name in (
        "_record_world_boss_kill", "_handle_battlefield_monster_reward",
        "_clear_boss_teleport_locks_after_kill", "_reduce_crime_for_monster",
        "_refresh_wave_memorial_music_config", "_advance_lianzhan_kill",
        "_grant_experience", "_trigger_editor_events", "_absorb_lunhuiyan_soul",
        "_grant_party_kill_credit", "_record_hero_copy_kill", "_record_copy_kill",
        "_check_tower_clear", "_broadcast_rare_event", "_advance_activity",
        "_send_npc_quest_status", "_complete_active_pve_if_ready",
    ):
        setattr(result, name, Mock())
    return result




def kill(result, template_id, extras=False, **kwargs):
    if not extras:  # the budget tests measure the original pools, not the guaranteed extras
        for name in ("_world_boss_bonus_rows", "_named_boss_extra_rows", "_guaranteed_insect_rows",
                     "_world_boss_yuanbao_rows", "_world_boss_eye_rows"):
            setattr(result, name, lambda *args, **kwargs: ())
    definition = game.GAME_DATA_CATALOG.get_monster_definition(template_id)
    monster = game.MonsterState(template_id=template_id, max_hp=definition.max_hp, hp=0, **kwargs)
    with contextlib.redirect_stdout(io.StringIO()):
        result._handle_monster_killed(monster)
    return list(result.drops.values())


class RewardTests(unittest.TestCase):
    def test_world_boss_bonus_books_and_jade_scale_with_boss_rank(self):
        for template_id, books, jade in ((2_100_001, 4, False), (2_100_009, 12, True)):
            drops = kill(session(1), template_id, extras=True)
            self.assertEqual(sum(d.quantity for d in drops if d.item_id in game.SEASON_BOOK_ITEM_IDS) >= books, True)
            self.assertEqual(any(d.item_id == game.INARI_JADE_CHAIN_ID for d in drops), jade)
            self.assertEqual(any(d.item_id == game.HEAVEN_CURSE_MARK_GOUYU_ID for d in drops), jade)

    def test_killing_a_bagua_seal_reel_boss_is_announced_with_its_full_name(self):
        result = session(5)
        result.store.state.character.name = "测试玩家"
        result._broadcast_scrolling_announcement = Mock()
        kill(result, 2_200_051, summoned_by_boss_reel=True)
        result._broadcast_scrolling_announcement.assert_any_call("测试玩家玩家杀死了【封印BOSS】迪达拉")
        result = session(5)
        result._broadcast_scrolling_announcement = Mock()
        kill(result, 2_200_051)
        self.assertFalse(any("杀死了" in str(call) for call in result._broadcast_scrolling_announcement.call_args_list))

    def test_a_copy_boss_in_the_orochimaru_base_drops_like_its_world_boss_plus_cards_and_is_announced(self):
        cards = set(game.GAME_DATA_CATALOG.collection_card_candidates())
        result = session(9)
        result.store.state.character.name = "测试玩家"
        result.active_copy_id = game.MICE_BOSS_COPY_ID
        result._broadcast_scrolling_announcement = Mock()
        drops = kill(result, 4_400_015, extras=True)  # 复制体の大蛇丸 <-> world Boss 大蛇丸
        self.assertGreaterEqual(sum(not drop.is_money for drop in drops), 15)
        self.assertGreaterEqual(sum(drop.item_id in cards for drop in drops), 3)
        result._broadcast_scrolling_announcement.assert_any_call(
            "恭喜测试玩家玩家成功突入大蛇丸秘密基地，击杀了【BOSS】复制体の大蛇丸"
        )

    def test_only_world_bosses_get_the_kill_announcement_and_madara_has_its_own_line(self):
        def announcements(template_id, primary=False, event=None):
            result = session(2)
            result.store.state.character.name = "测试玩家"
            result._broadcast_rare_event = Mock()
            result._is_primary_world_boss_instance = lambda monster: primary
            result._scheduled_monster_event_for_instance = lambda monster: event
            kill(result, template_id)
            return [call.args[0] for call in result._broadcast_rare_event.call_args_list]

        self.assertIn("恭喜玩家测试玩家在1线成功击杀了宇智波斑，太无敌了，已经是六道级别了！",
                      announcements(5_400_099, primary=True))
        self.assertIn("恭喜玩家测试玩家在1线击杀了【BOSS】白", announcements(2_100_003))  # an ordinary world Boss
        clone = announcements(game.OROCHIMARU_CLONE_TEMPLATE_ID, event=({"killNotice": "#mob#被击退"}, "monster-event:1"))
        self.assertFalse(any("击杀了" in line and "恭喜" in line for line in clone))

    def test_madara_drops_twenty_cards_and_twenty_each_of_the_first_eight_spirits_once(self):
        cards = set(game.GAME_DATA_CATALOG.collection_card_candidates())
        result = session(21)
        result._is_wild_boss = lambda monster, definition: True
        result.WORLD_BOSS_MUTANT_CHANCE_PER_10K = 0
        drops = kill(result, 5_400_099)
        for item_id in range(15_022_001, 15_022_009):
            self.assertEqual(sum(drop.quantity for drop in drops if drop.item_id == item_id), 20, item_id)
        self.assertEqual(sum(drop.item_id in cards for drop in drops), 20)

    def test_a_world_boss_mutant_pays_the_mutant_reward_table_and_never_respawns_or_chains(self):
        result = session(13)
        cards = set(game.GAME_DATA_CATALOG.collection_card_candidates())
        rows = result._world_boss_mutant_rows()
        quantity = {}
        for row in rows:
            quantity[row["itemId"]] = quantity.get(row["itemId"], 0) + row["count"]
        self.assertEqual(quantity[15_036_001], 100)  # 轮回精魄
        self.assertTrue(all(quantity[item_id] == 1 for item_id in range(15_022_001, 15_022_013)))
        self.assertTrue(all(quantity[item_id] == 10 for item_id in result.MUTANT_BEAD_ITEM_IDS))
        self.assertEqual(quantity[16_000_015], 20)  # 幸运符
        self.assertEqual(sum(quantity.get(item_id, 0) for item_id in result.MUTANT_ARCANE_FRAGMENT_IDS), 2)
        self.assertEqual(sum(count for item_id, count in quantity.items() if item_id in cards), 30)
        mutant = game.MonsterState(template_id=2_100_003, world_boss_mutant=True)
        self.assertEqual(game.FakeFlashSession._monster_respawn_delay(result, mutant, game.GAME_DATA_CATALOG.get_monster_definition(2_100_003)),
                         float("inf"))

    def test_killing_a_world_boss_has_a_five_percent_chance_to_spawn_a_x5_mutant(self):
        result = session(1)
        result._is_wild_boss = lambda monster, definition: True
        result._broadcast_scrolling_announcement = Mock()
        result._monster_spawn_payload = Mock(return_value="spawn")
        result.WORLD_BOSS_MUTANT_CHANCE_PER_10K = 10_000  # the roll always succeeds
        kill(result, 2_100_003)
        mutants = [monster for monster in result.monsters.values() if monster.world_boss_mutant]
        self.assertEqual(len(mutants), 1)
        base = game.GAME_DATA_CATALOG.get_monster_definition(2_100_003)
        self.assertEqual(mutants[0].max_hp, base.max_hp * 5)
        self.assertTrue(all(affix.value == 5 for affix in mutants[0].elite_affixes))
        result = session(1)
        result._is_wild_boss = lambda monster, definition: True
        result.WORLD_BOSS_MUTANT_CHANCE_PER_10K = 0  # the roll never succeeds
        kill(result, 2_100_003)
        self.assertFalse(any(monster.world_boss_mutant for monster in result.monsters.values()))

    def test_a_boss_from_a_bagua_seal_reel_drops_ten_extra_album_cards(self):
        cards = set(game.GAME_DATA_CATALOG.collection_card_candidates())
        summoned = kill(session(3), 2_200_050, summoned_by_boss_reel=True)
        ordinary = kill(session(3), 2_200_050)
        self.assertEqual(sum(drop.item_id in cards for drop in summoned)
                         - sum(drop.item_id in cards for drop in ordinary), 10)

    def test_level_100_plus_world_bosses_roll_forbidden_books_and_rinnegan_books(self):
        groups = game.HIGH_LEVEL_WORLD_BOSS_BOOK_GROUPS
        self.assertEqual([chance for _, chance in groups], [500, 50, 100])
        for template_id, expected in ((2_100_009, 3), (2_100_003, 0)):
            result = session(1)
            definition = game.GAME_DATA_CATALOG.get_monster_definition(template_id)
            monster = game.MonsterState(template_id=template_id, max_hp=definition.max_hp, hp=0)
            rows = result._named_boss_extra_rows(monster, definition)
            book_rows = [row for row in rows if any(row["itemId"] in ids for ids, _ in groups)]
            self.assertEqual(len(book_rows), expected)

    def test_all_album_cards_have_their_authored_source_including_node_zero(self):
        catalog = game.GAME_DATA_CATALOG
        self.assertEqual(len(catalog.collection_card_candidates()), 225)
        self.assertIn(12100000, catalog.collection_card_candidates(1000017))
        self.assertNotIn(12100000, catalog.collection_card_candidates(1000018))
        self.assertIn(12100224, catalog.collection_card_candidates(1000034))
        self.assertEqual(catalog.normal_rare_drop_candidates(
            "card", "ignored-name", 100, monster_template_id=1000034,
        ), catalog.collection_card_candidates(1000034))

    def test_clone_complete_override_never_adds_world_boss_items(self):
        result = session()
        for mid in (2200001, 2200055):
            rows = result._monster_drop_override_rows(mid)
            allowed = {row["itemId"] for row in rows if "itemId" in row}
            for _ in range(12):
                result.drops.clear()
                drops = kill(result, mid)
                self.assertTrue(drops)
                self.assertTrue(all(not drop.is_money and drop.item_id in allowed for drop in drops))
            self.assertTrue(any(12100000 <= drop.item_id <= 12100224 for drop in drops))

    def test_elite_is_not_given_the_world_boss_level_bonus_or_money(self):
        result = session()
        spy = Mock(wraps=result._roll_monster_item_drop)
        result._roll_monster_item_drop = spy
        drops = kill(result, 2000001)
        self.assertLessEqual(spy.call_count, 1)
        if spy.call_count:
            self.assertFalse(spy.call_args.args[2])
        self.assertTrue(all(drop.item_id <= 120 for drop in drops if drop.is_money))
        for drop in drops:
            if game.GAME_DATA_CATALOG.is_equipment_item(drop.item_id):
                self.assertLessEqual(game.GAME_DATA_CATALOG.get_item_definition(drop.item_id).required_level, 15)

    def test_event_boss_uses_its_configured_rewards_without_generic_equipment(self):
        result = session()
        result._roll_monster_item_drop = Mock(side_effect=AssertionError("generic event loot"))
        drops = kill(result, 2200019)
        items = [drop for drop in drops if not drop.is_money]
        self.assertEqual(len(items), 6)
        self.assertTrue({16000053, 15009003, 16000016, 16000035}.issubset(
            {drop.item_id for drop in items}))
        self.assertTrue(any(drop.item_id in range(11000277, 11000283) for drop in items))
        self.assertTrue(any(drop.item_id in game.GAME_DATA_CATALOG.special_drop_candidates(
            'boss_jade_level1', 2200019) for drop in items))

    def test_normal_copy_bosses_pay_completion_prizes_without_ground_items(self):
        for copy_id in range(2, 10):
            result = session()
            result.active_copy_id = copy_id
            result._roll_monster_item_drop = Mock(side_effect=AssertionError("world loot in copy"))
            ground = kill(result, 2100009)
            cards = game.EDO_TENSEI_BOSS_CARD_COUNT if copy_id == game.EDO_TENSEI_COPY_ID else 0
            self.assertEqual(len(ground), cards, copy_id)    # only the 秽土转生 boss drops (album cards)
            result._record_copy_kill.assert_called_once()
        self.assertEqual(game.GAME_DATA_CATALOG.copy_rewards(5), ((15029001, 50), (11010091, 800), (15040001, 5)))

    def test_every_pve_boss_drops_three_bags_of_level_times_one_hundred(self):
        catalog = game.GAME_DATA_CATALOG
        for level, row in catalog.pve_levels().items():
            result = session()
            result.active_pve_level = level
            result.character.map_id = int(row['A']['mapid'])
            mid = row['A']['bossid']
            drops = kill(result, mid)
            bags = [drop for drop in drops if drop.is_money]
            self.assertEqual(len(bags), 3, level)
            self.assertEqual([bag.item_id for bag in bags],
                             [catalog.get_monster_definition(mid).level * 100] * 3)

    def test_pve_normal_mobs_do_not_get_the_boss_money_bags(self):
        result = session()
        result.active_pve_level = 1
        drops = kill(result, 5300008)
        self.assertEqual(sum(drop.is_money for drop in drops), 1)

    def test_completion_prize_is_retained_and_cannot_be_claimed_twice(self):
        result = session()
        result.active_copy_id = 5
        result.active_copy_finished = False
        result.active_copy_started_at = time.monotonic() - 30
        result._send_copy_notice = Mock()
        result._complete_active_copy()
        result._complete_active_copy()
        self.assertEqual(result.store.state.progression.stage_progress['副本待领:5'], 1)
        m = game.COPY_REWARD_MULTIPLIER
        self.assertEqual(sum(f'15029001&{50 * m}@11010091&100@15040001&{5 * m}' in message for message in result.messages), 1)
        result._has_inventory_capacity = Mock(return_value=True)
        result._add_inventory_item = Mock(side_effect=lambda i, n: (SimpleNamespace(item_id=i, quantity=n), True))
        result._send_inventory_add = Mock()
        result._claim_copy_reward(5)
        result._claim_copy_reward(5)
        granted = {}
        for call in result._add_inventory_item.call_args_list:     # a prize bigger than one stack comes as several stacks
            granted[call.args[0]] = granted.get(call.args[0], 0) + call.args[1]
        self.assertEqual(granted, {15029001: 50 * m, 11010091: 100, 15040001: 5 * m})
        self.assertEqual(result.store.state.progression.stage_progress['副本待领:5'], 0)

    def test_full_inventory_keeps_the_completion_prize_pending(self):
        result = session()
        result.store.state.progression.stage_progress['副本待领:5'] = 1
        result._has_inventory_capacity = Mock(return_value=False)
        result._add_inventory_item = Mock()
        result._claim_copy_reward(5)
        self.assertEqual(result.store.state.progression.stage_progress['副本待领:5'], 1)
        result._add_inventory_item.assert_not_called()

    def test_other_hero_copy_bosses_keep_their_existing_equipment_and_materials(self):
        catalog = game.GAME_DATA_CATALOG
        for tab in catalog._decode_section(catalog.raw_etc['Hero']).values():
            for copy_id, row in tab['maps'].items():
                if row['boss'] == 5200009:
                    continue
                result = session()
                result.active_hero_copy_id = int(copy_id)
                result.active_hero_boss_id = row['boss']
                result._roll_monster_item_drop = Mock(side_effect=AssertionError('world loot in hero copy'))
                drops = kill(result, row['boss'])
                equipment = [drop for drop in drops if catalog.is_equipment_item(drop.item_id)]
                materials = set(catalog.special_drop_candidates('boss_forging_material', row['boss']))
                self.assertEqual(len(equipment), 1, copy_id)
                self.assertLessEqual(catalog.get_item_definition(equipment[0].item_id).required_level,
                                     catalog.get_monster_definition(row['boss']).level)
                self.assertTrue(any(not drop.is_money and drop.item_id in materials for drop in drops), copy_id)

    def test_akatsuki_pain_has_eight_money_bags_chain_jade_gem_and_gate_charm(self):
        catalog = game.GAME_DATA_CATALOG
        books, fragments = set(), set()
        for seed in range(60):
            result = session(seed)
            result.active_hero_copy_id, result.active_hero_boss_id = 20205, 5200009
            result._roll_monster_item_drop = Mock(side_effect=AssertionError('world loot in hero copy'))
            drops = kill(result, 5200009)
            money = [drop for drop in drops if drop.is_money]
            items = [drop for drop in drops if not drop.is_money]
            self.assertEqual([drop.item_id for drop in money], [10000] * 8)
            self.assertEqual(sum(drop.item_id == 1200010 for drop in items), 1)
            self.assertEqual(sum(drop.item_id == 16000027 for drop in items), 1)
            for pool in ('boss_jade_level1', 'hero_gem_level1'):
                self.assertEqual(sum(drop.item_id in catalog.special_drop_candidates(pool, 5200009)
                                     for drop in items), 1)
            for section, found in (('JiNengShu', books), ('JiNengCanJuan', fragments)):
                rewards = [drop.item_id for drop in items
                           if catalog.get_item_definition(drop.item_id).section == section]
                self.assertLessEqual(len(rewards), 1)
                found.update(rewards)
            self.assertEqual([drop.item_id for drop in items if catalog.is_equipment_item(drop.item_id)
                              and drop.item_id not in game.KUN_CHONG_ITEM_IDS],
                             [1200010])
        self.assertTrue(books, 'the optional book pool must be reachable')
        self.assertTrue(fragments, 'the optional fragment pool must be reachable')

    def test_akatsuki_pain_sweep_uses_the_same_chain_and_material_pool(self):
        result = session()
        result.active_hero_boss_id = 0
        with contextlib.redirect_stdout(io.StringIO()):
            rewards = result._roll_vip_elite_sweep_items(20205, 5200009)
        self.assertIn(1200010, {row['itemId'] for row in rewards})
        self.assertIn(16000027, {row['itemId'] for row in rewards})
        self.assertIsNone(result.active_hero_copy_id)
        self.assertEqual(result.active_hero_boss_id, 0)

    def test_akatsuki_pain_sweep_keeps_a_reward_pending_when_the_bag_is_full(self):
        result = session()
        result.active_hero_boss_id = 0
        result.store.state.vip_sweep_pending = []
        result.store.state.bag_capacity = 0
        result.store.state.progression.hero_enter_counts = {
            int(copy_id): 3
            for tab in result._hero_config().values() if isinstance(tab, dict)
            for copy_id in tab.get('maps', {})
        }
        result.store.state.progression.hero_enter_counts[20205] = 0
        result._has_active_vip = lambda: True
        result._refresh_hero_day = Mock()
        result._send_vip_action_result = Mock()
        result._send_stats = Mock()
        with contextlib.redirect_stdout(io.StringIO()):
            result._handle_vip_elite_sweep(2)
        pending = result.store.state.vip_sweep_pending
        self.assertEqual(len(pending), 1)
        self.assertEqual((pending[0]['copyId'], pending[0]['goldReward']),
                         (20205, round(80000 * 3 * game.HERO_COPY_GOLD_MULTIPLIER)))
        self.assertTrue(pending[0]['items'])
        self.assertEqual(result.store.state.money, 0)

    def test_vip_sweep_uses_the_hero_pool_and_restores_instance_context(self):
        result = session()
        result.active_hero_boss_id = 0
        result._roll_monster_item_drop = Mock(side_effect=AssertionError('world loot in sweep'))
        with contextlib.redirect_stdout(io.StringIO()):
            rewards = result._roll_vip_elite_sweep_items(20001, 5200010)
        self.assertEqual(sum(game.GAME_DATA_CATALOG.is_equipment_item(row['itemId']) for row in rewards), 1)
        self.assertTrue(any(row['itemId'] in game.GAME_DATA_CATALOG.special_drop_candidates(
            'boss_forging_material', 5200010) for row in rewards))
        self.assertIsNone(result.active_hero_copy_id)
        self.assertEqual(result.active_hero_boss_id, 0)

    def test_cave_bosses_keep_their_essence_experience_jade_equipment_categories(self):
        catalog = game.GAME_DATA_CATALOG
        for tier, copy_id in enumerate((10001, 10004, 10007)):
            for category in range(4):
                mid = 5700001 + tier * 4 + category
                result = session()
                result.active_copy_id = copy_id
                result._roll_monster_item_drop = Mock(side_effect=AssertionError('world loot in cave'))
                drops = [drop for drop in kill(result, mid, experience=100) if not drop.is_money]
                if category == 0:
                    self.assertEqual([(drop.item_id, drop.quantity) for drop in drops], [(15009003, 1)])
                elif category == 1:
                    self.assertEqual(drops, [])
                    self.assertEqual(result._grant_experience.call_args.args[0], 1000)
                elif category == 2:
                    self.assertEqual(len(drops), 1)
                    self.assertIn(drops[0].item_id, catalog.special_drop_candidates('boss_jade_level1', mid))
                else:
                    self.assertEqual(len(drops), 1)
                    self.assertTrue(catalog.is_equipment_item(drops[0].item_id))
                    self.assertLessEqual(catalog.get_item_definition(drops[0].item_id).required_level,
                                         catalog.get_monster_definition(mid).level)

    def test_field_boss_still_has_its_equipment_rewards(self):
        drops = kill(session(5), 2100004)
        self.assertTrue(any(game.GAME_DATA_CATALOG.is_equipment_item(drop.item_id) for drop in drops))

    def test_public_bosses_never_fill_the_map_with_generic_skill_books(self):
        catalog = game.GAME_DATA_CATALOG
        mids = {row['mobId'] for row in catalog.wang_boss_entries()} | {5400099}
        for mid in mids:
            rounds = game.FakeFlashSession.PRIMARY_WORLD_BOSS_REWARD_ROUNDS if mid == 5400099 else 1
            madara_bonus = (game.FakeFlashSession.MADARA_BONUS_CARD_COUNT + len(game.FakeFlashSession.MADARA_BONUS_SPIRIT_IDS)) if mid == 5400099 else 0
            kage_bonus = game.KAGE_BONUS_CARD_COUNT if mid in game.KAGE_LEVEL_BOSS_IDS else 0
            kage_bonus += 100 if mid in game.FIVE_KAGE_REWARD_TEMPLATES else 0     # the 10 bags and 70-80 prizes of a 【四战】 Kage
            for seed in range(40):
                result = session(seed)
                spy = Mock(wraps=result._roll_monster_item_drop)
                result._roll_monster_item_drop = spy
                drops = kill(result, mid)
                books = [drop for drop in drops if not drop.is_money
                         and catalog.get_item_definition(drop.item_id).section == 'JiNengShu']
                self.assertLessEqual(len(books), rounds, (mid, seed))
                self.assertLessEqual(spy.call_count, rounds, (mid, seed))
                items = [drop for drop in drops if not drop.is_money]
                equipment = [drop for drop in items if catalog.is_equipment_item(drop.item_id)]
                pets = [drop for drop in items if catalog.get_item_definition(drop.item_id).use_type == 'petcard']
                fragments = [drop for drop in items if catalog.get_item_definition(drop.item_id).section == 'JiNengCanJuan']
                transform_cards = 3 if mid in game.FIVE_KAGE_REWARD_TEMPLATES else 0      # a 【四战】 Kage's own transform cards are equipment
                self.assertIn(len(equipment), range(2 * rounds, 3 * rounds + 1 + transform_cards), (mid, seed))
                self.assertEqual(sum(drop.quantity for drop in pets), rounds, (mid, seed))
                scrolls = 3 if mid in game.FIVE_KAGE_REWARD_TEMPLATES else 0      # a 【四战】 Kage's pool holds the three forbidden scrolls
                self.assertLessEqual(sum(drop.quantity for drop in fragments), 3 * rounds + scrolls, (mid, seed))
                self.assertGreaterEqual(len(items), 15 * rounds, (mid, seed))
                self.assertLessEqual(len(items), 20 * rounds + madara_bonus + kage_bonus, (mid, seed))
                self.assertTrue(all(catalog.get_item_definition(drop.item_id).required_level
                                    <= catalog.get_monster_definition(mid).level + 5
                                    for drop in equipment))

    def test_boss_optional_book_roll_is_not_retried_to_fill_material_slots(self):
        result = session(2)    # a seed on which the Boss's own tables roll no book
        result._roll_monster_item_drop = Mock(return_value=None)
        result._roll_pack_drop = Mock(return_value=None)    # the pack roll draws random numbers too, and this seeded test is about books
        drops = kill(result, 2100001)
        self.assertEqual(result._roll_monster_item_drop.call_count, 1)
        dropped_books = [drop.item_id for drop in drops if not drop.is_money
                         and game.GAME_DATA_CATALOG.get_item_definition(drop.item_id).section == 'JiNengShu']
        self.assertEqual(dropped_books, [])

    def test_world_boss_caps_include_special_pet_equipment_books_and_fragment_stacks(self):
        result = session()
        catalog = game.GAME_DATA_CATALOG
        equipment = catalog.drop_candidates_by_kind(100, True)['equipment'][:4]
        books = catalog.drop_candidates_by_kind(50, True)['skill'][:2]
        self.assertEqual(len(books), 2)
        rows = tuple((item_id, 4, 1, True) for item_id in equipment)
        rows += tuple((item_id, 2, 4, True) for item_id in books)
        rows += ((15005109, 2, 5, True), (15005110, 2, 2, True), (8000026, 2, 10, True))
        rewards = result._roll_world_boss_rewards(2100004, 50, rows)
        self.assertIn(sum(catalog.is_equipment_item(row[0]) for row in rewards), (2, 3))
        self.assertEqual(sum(row[2] for row in rewards if catalog.get_item_definition(row[0]).use_type == 'petcard'), 1)
        self.assertEqual(sum(row[2] for row in rewards if catalog.get_item_definition(row[0]).section == 'JiNengShu'), 1)
        self.assertEqual(sum(row[2] for row in rewards if catalog.get_item_definition(row[0]).section == 'JiNengCanJuan'), 3)

    def test_world_boss_fillers_use_only_level_available_common_materials(self):
        catalog = game.GAME_DATA_CATALOG
        for mid in (2100001, 2100004, 5400099):
            level = catalog.get_monster_definition(mid).level
            allowed = {16000004, 16000016, 16000018, 16000019, 16000015}
            if level >= 40:
                allowed.add(16000033)
            if level >= 50:
                allowed.add(16000035)
            for seed in range(20):
                result = session(seed)
                result._roll_monster_item_drop = Mock(return_value=None)
                rewards = result._roll_world_boss_rewards(mid, level, ())
                filler = [row for row in rewards if not catalog.is_equipment_item(row[0])
                          and catalog.get_item_definition(row[0]).use_type != 'petcard'
                          and catalog.get_item_definition(row[0]).section != 'JiNengCanJuan']
                self.assertTrue(filler)
                self.assertTrue(all(row[0] in allowed and row[2] == 1 for row in filler))

    def test_world_boss_pet_cards_follow_the_20_30_30_20_quality_split(self):
        catalog = game.GAME_DATA_CATALOG
        counts = {1: 0, 2: 0, 3: 0, 4: 0}
        result = session(7)
        pool = catalog.special_drop_candidates("boss_summon_scroll", 5400099)
        for _ in range(4000):
            card = result._roll_world_boss_pet_card(pool)
            counts[int(catalog.get_item_definition(card).parameters["aptitude"])] += 1
        shares = [round(counts[quality] / 40) for quality in (1, 2, 3, 4)]
        for share, expected in zip(shares, (20, 30, 30, 20)):
            self.assertAlmostEqual(share, expected, delta=3)

    def test_world_boss_pet_cards_are_toads_or_dogs_and_orochimaru_adds_snakes_of_stages_3_to_8(self):
        catalog = game.GAME_DATA_CATALOG
        result = session(11)
        pool = catalog.special_drop_candidates("boss_summon_scroll", 2100009)

        def species_of(card):
            return catalog.get_item_definition(card).name.split("的")[1][:2]

        shares = {"蛤蟆": 0, "忍犬": 0}
        for _ in range(4000):
            shares[species_of(result._roll_world_boss_pet_card(pool, 2100009))] += 1
        self.assertAlmostEqual(shares["蛤蟆"] / 4000, 0.5, delta=0.04)
        self.assertEqual(shares["蛤蟆"] + shares["忍犬"], 4000)

        pool = catalog.special_drop_candidates("boss_summon_scroll", 2100007)
        species, stages = {"蛤蟆": 0, "忍犬": 0, "忍蛇": 0}, {}
        for _ in range(6000):
            card = result._roll_world_boss_pet_card(pool, 2100007)
            species[species_of(card)] += 1
            if species_of(card) == "忍蛇":
                name = catalog.get_item_definition(card).name
                stage = int(name.split("（")[1][0])
                stages[stage] = stages.get(stage, 0) + 1
        for count in species.values():
            self.assertAlmostEqual(count / 6000, 1 / 3, delta=0.04)
        self.assertEqual(sorted(stages), [3, 4, 5, 6, 7, 8])
        for count in stages.values():
            self.assertAlmostEqual(count / species["忍蛇"], 1 / 6, delta=0.04)

    def test_primary_world_boss_keeps_its_unique_tail_souls_within_budget(self):
        result = session()
        result._is_primary_world_boss_instance = lambda monster: True
        drops = kill(result, 5400099)
        rounds = game.FakeFlashSession.PRIMARY_WORLD_BOSS_REWARD_ROUNDS  # 宇智波斑 pays everything twice
        self.assertEqual(sum(drop.quantity for drop in drops if drop.item_id == 16000178), 20 * rounds)
        madara_bonus = game.FakeFlashSession.MADARA_BONUS_CARD_COUNT + len(game.FakeFlashSession.MADARA_BONUS_SPIRIT_IDS)
        self.assertIn(sum(not drop.is_money for drop in drops), range(15 * rounds, 20 * rounds + madara_bonus + 1))

    def test_frenzy_card_is_reserved_inside_the_total_item_budget(self):
        with patch.object(game, 'FRENZY_TRANSFORM_CARD_PER_10K', 10_000):          # the chance is one in five; here it is certain
            for mid, card_id in game.FRENZY_TRANSFORM_CARD_DROPS.items():
                for seed in range(10):
                    drops = kill(session(seed), mid, frenzied=True)
                    self.assertEqual(sum(drop.item_id == card_id for drop in drops), 1)
                    self.assertIn(sum(not drop.is_money for drop in drops), range(15, 21))

    def test_all_twenty_mouse_variants_drop_five_money_piles_only(self):
        for mid in range(4100000, 4100020):
            result = session()
            drops = kill(result, mid)
            self.assertEqual(len(drops), 5, mid)
            self.assertTrue(all(drop.is_money for drop in drops), mid)

    def test_ordinary_and_mutated_mobs_never_roll_purple_equipment(self):
        result = session()
        equipment_count = 0
        for elite in (False, True):
            for _ in range(1500):
                item = result._roll_monster_item_drop(1000033, 80, False, elite=elite)
                if item and game.GAME_DATA_CATALOG.is_equipment_item(item[0]):
                    equipment_count += 1
                    self.assertLessEqual(item[1], 3)
        self.assertGreater(equipment_count, 100)

    def test_ordinary_mob_complete_override_cannot_bypass_quality_cap(self):
        result = session()
        item = game.GAME_DATA_CATALOG.drop_candidates_by_kind(60, False)["equipment"][0]
        with contextlib.redirect_stdout(io.StringIO()):
            result._spawn_monster_drop_overrides(game.MonsterState(template_id=1000025), (
                {"itemId": item, "prob10000": 10000, "aptitude": 4},
            ), [])
        self.assertEqual(next(iter(result.drops.values())).aptitude, 3)

    def test_secret_base_roll_is_exactly_twenty_of_one_hundred_outcomes(self):
        opened = 0
        for roll in range(100):
            result = session()
            result.random = SimpleNamespace(randrange=lambda n, value=roll: value)
            result._try_open_mice_boss_portal(game.MonsterState(template_id=4100019))
            opened += result.world_state.mice_boss_portal is not None
        self.assertEqual(opened, 20)

    def test_portal_expiration_and_distance_are_enforced(self):
        result = session()
        result.random = SimpleNamespace(randrange=lambda n: 0)
        result._try_open_mice_boss_portal(game.MonsterState(template_id=4100001))
        portal = result.world_state.mice_boss_portal
        result._enter_copy_instance = Mock()
        result.x += 5000
        result._enter_mice_boss_portal()
        result._enter_copy_instance.assert_not_called()
        result.x = portal["x"]
        result._enter_mice_boss_portal()
        result._enter_copy_instance.assert_called_once()
        self.assertTrue(result._enter_copy_instance.call_args.kwargs["initialize_instance"])
        result._expire_mice_boss_portal(portal["expires_at"])
        result._enter_mice_boss_portal()
        self.assertEqual(result._enter_copy_instance.call_count, 1)

    def test_copy_mouse_cannot_create_another_secret_entrance(self):
        result = session()
        result.active_copy_id = 2
        result._try_open_mice_boss_portal(game.MonsterState(template_id=4100000))
        self.assertIsNone(result.world_state.mice_boss_portal)

    def test_secret_base_cannot_be_entered_from_the_normal_copy_menu(self):
        result = session()
        result.pending_copy_id = None
        result._request_copy_entry(game.MICE_BOSS_COPY_ID)
        self.assertIsNone(result.pending_copy_id)
        config = game.GAME_DATA_CATALOG.hidden_copy_config(game.MICE_BOSS_COPY_ID)
        self.assertTrue(game.GAME_DATA_CATALOG.is_copy_map(config['mapId']))

    def test_failed_portal_entry_does_not_mark_the_base_initialized(self):
        result = session()
        result.random = SimpleNamespace(randrange=lambda n: 0)
        result._try_open_mice_boss_portal(game.MonsterState(template_id=4100001))
        result._enter_copy_instance = Mock()
        result._enter_mice_boss_portal()
        self.assertFalse(result.world_state.mice_boss_portal['entered'])

    def test_same_portal_initializes_shared_base_only_once(self):
        result = session()
        result.random = SimpleNamespace(randrange=lambda n: 0)
        result._try_open_mice_boss_portal(game.MonsterState(template_id=4100001))
        world = result.world_state
        def enter(*args, **kwargs):
            result.active_copy_id = game.MICE_BOSS_COPY_ID
            result.world_state = game.WorldMapState()
        result._enter_copy_instance = Mock(side_effect=enter)
        result._enter_mice_boss_portal()
        self.assertTrue(world.mice_boss_portal['entered'])
        other = session()
        other.world_state = world
        other._enter_copy_instance = Mock()
        other._enter_mice_boss_portal()
        self.assertFalse(other._enter_copy_instance.call_args.kwargs['initialize_instance'])

    @patch.object(game, "RAIKAGE_AY_CHANCE_PER_10K", 0)  # these two count the usual three; 雷影·艾 has his own tests
    def test_secret_base_spawns_one_real_and_two_fake_bosses(self):
        result = session()
        config = game.GAME_DATA_CATALOG.hidden_copy_config(game.MICE_BOSS_COPY_ID)
        result.current_map = game.GAME_DATA_CATALOG.get_map(config["mapId"])
        result.character.foothold = 1
        result._clear_copy_monsters = Mock()
        result._spawn_copy_monster = Mock()
        result._configure_hidden_copy_map(config)
        ids = [call.args[1] for call in result._spawn_copy_monster.call_args_list]
        self.assertEqual(len(ids), 3)
        self.assertEqual(sum(str(mid) in config["raw"]["realBossList"].split(",") for mid in ids), 1)

    @patch.object(game, "RAIKAGE_AY_CHANCE_PER_10K", 0)
    def test_real_instance_entry_exit_and_reentry_preserve_boss_state(self):
        result = session(1)
        result.copy_instance_id = 0
        result.character.foothold = 1
        origin_map = result.character.map_id
        worlds = {(0, origin_map): result.world_state}
        def warp(map_id, *, exact_position=None):
            result.character.map_id = map_id
            result.current_map = game.GAME_DATA_CATALOG.get_map(map_id)
            key = (result.copy_instance_id, map_id)
            if key not in worlds:
                worlds[key] = game.WorldMapState(monsters={
                    monster.object_id: copy.deepcopy(monster) for monster in result.current_map.monsters
                })
            result.world_state = worlds[key]
            result.monsters, result.drops, result.chests = (
                result.world_state.monsters, result.world_state.drops, result.world_state.chests,
            )
            if exact_position:
                result.x, result.y = exact_position
        result._warp_to_map = warp
        result._try_open_mice_boss_portal(game.MonsterState(template_id=4100001))
        self.assertIsNotNone(result.world_state.mice_boss_portal)
        result._enter_mice_boss_portal()
        self.assertEqual(result.active_copy_id, game.MICE_BOSS_COPY_ID)
        self.assertEqual(len(result.monsters), 3)
        self.assertEqual(result.active_copy_target_kills, 3)
        instance_id = result.copy_instance_id
        next(iter(result.monsters.values())).hp = 0
        result._leave_active_copy()
        self.assertEqual(result.character.map_id, origin_map)
        self.assertIsNone(result.active_copy_id)
        result._enter_mice_boss_portal()
        self.assertEqual(result.copy_instance_id, instance_id)
        self.assertEqual(sum(monster.hp > 0 for monster in result.monsters.values()), 2)
        self.assertFalse(any(message.startswith(f'{game.op(game.ServerOpcode.COPY_ACTION)}:')
                             for message in result.messages))

    def test_secret_base_fake_boss_pays_its_world_boss_reward_budget(self):
        result = session()
        result.active_copy_id = game.MICE_BOSS_COPY_ID
        drops = kill(result, 4400009)
        self.assertGreaterEqual(sum(not drop.is_money for drop in drops), 15)

    def test_secret_base_real_boss_has_one_level_matched_equipment_reward(self):
        result = session()
        result.active_copy_id = game.MICE_BOSS_COPY_ID
        drops = kill(result, 4400000)
        equipment = [drop for drop in drops if game.GAME_DATA_CATALOG.is_equipment_item(drop.item_id)]
        self.assertEqual(len(equipment), 1)
        self.assertEqual(equipment[0].aptitude, 4)
        self.assertLessEqual(game.GAME_DATA_CATALOG.get_item_definition(equipment[0].item_id).required_level, 20)

    def test_native_portal_packet_matches_the_client_decoder(self):
        result = session()
        result.send_original_packet = Mock()
        self.assertTrue(result._send_original_text("64:2:900001234:32000:109010000:506000000:435:441"))
        opcode, payload = result.send_original_packet.call_args.args
        self.assertEqual(opcode, game.ServerOpcode.SPAWN_PORTAL)
        self.assertEqual(struct.unpack("<5i2h", payload), (2, 900001234, 32000, 109010000, 506000000, 435, 441))

    def test_a_client_claim_of_millions_still_costs_a_messenger_only_two_hp(self):
        monster = game.MonsterState(template_id=2200002, hp=1600, max_hp=1600)
        self.assertEqual(game.FakeFlashSession._monster_damage_amount(monster, 5_000_000), 2)

    def test_monsters_with_a_small_fix_damage_lose_exactly_that_from_every_hit(self):
        for mid in (2200001, 2200055, 2200002, 2200003, 2200004, 2200005):
            monster = game.MonsterState(template_id=mid, hp=100, max_hp=100)
            self.assertEqual(game.FakeFlashSession._monster_damage_amount(monster, 9999999), 2)
        monster = game.MonsterState(template_id=2200049, hp=20000000, max_hp=20000000)
        self.assertEqual(game.FakeFlashSession._monster_damage_amount(monster, 50000), 50000)

    def test_killer_bee_hp_follows_variable_hit_amounts(self):
        for mid in (2200049,):
            for damage in (100, 500):
                monster = game.MonsterState(template_id=mid, hp=2000, max_hp=2000)
                self.assertEqual(game.FakeFlashSession._monster_damage_amount(monster, damage), damage)
                hit = session()._settle_client_pve_claim(monster, (damage, False, True))
                self.assertEqual(hit.damage, damage)
                self.assertEqual(monster.hp, 2000 - damage)


class MoneyIconTests(unittest.TestCase):
    def test_actual_patched_bytecode_selects_coin_through_one_thousand(self):
        # Interpret the small selection prefix from the actual replacement code.
        for amount in (1, 99, 499, 500, 999, 1000, 1001, 5000000):
            pc, stack, image_id = 2, [], None
            code = icons.NEW_CODE
            while pc < len(code):
                op = code[pc]
                pc += 1
                if op == 0xD1:
                    stack.append(amount)
                elif op in (0x25, 0x2D):
                    value = shift = 0
                    while True:
                        byte = code[pc]; pc += 1
                        value |= (byte & 127) << shift; shift += 7
                        if byte < 128:
                            break
                    stack.append({627: 90000001, 628: 90000002}[value] if op == 0x2D else value)
                elif op in (0x17, 0x10):
                    offset = int.from_bytes(code[pc:pc + 3], "little", signed=True)
                    pc += 3
                    if op == 0x10:
                        pc += offset
                    else:
                        right, left = stack.pop(), stack.pop()
                        if left > right:
                            pc += offset
                elif op == 0x73:
                    pass
                elif op == 0xD7:
                    image_id = stack.pop()
                elif op == 0x5D:
                    break
                else:
                    self.fail(f"unexpected opcode {op:x}")
            self.assertEqual(image_id, 90000002 if amount > 1000 else 90000001, amount)

    def test_patch_is_idempotent_and_rejects_an_unrecognized_client(self):
        path = Path(game.PROJECT_ROOT) / "www/act_web_nya_208_isolated/asset/MainLib.swf"
        patched = icons.patch_swf(path.read_bytes())
        self.assertEqual(icons.patch_swf(patched), patched)
        with self.assertRaises(ValueError):
            icons.patch_swf(b"invalid")


if __name__ == "__main__":
    unittest.main(verbosity=2)
