"""Exercise actual map transitions with disposable saves, never player progress."""
from pathlib import Path
import socket
import tempfile
import time
import unittest

import fake_flash_server as game


class InstanceExitTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='instance-exit-regression-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.character.level = 100
        self.messages = []
        self.session.send_text = self.messages.append
        self.session.send_original_packet = lambda *args: None
        self.session._refresh_scheduled_map_bgm_config = lambda: None

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def ordinary_copy(self, copy_id=5):
        self.session.active_copy_id = copy_id
        self.session.copy_instance_id = 123
        self.session.active_copy_return_map_id = 100000000
        config = game.GAME_DATA_CATALOG.copy_config(copy_id)
        self.session.character.map_id = config['mapId']
        self.session.current_map = game.GAME_DATA_CATALOG.get_map(config['mapId'])
        self.session.active_copy_finished = True

    def test_copy_exit_portal_asks_first_and_leaves_only_on_confirm(self):
        self.ordinary_copy(1)
        self.session.active_copy_finished = False
        self.session.last_map_change_at = 0.0
        self.session._warp_to_map = lambda *args, **kwargs: None
        self.session._handle_change_map('33:2:1')
        pending = self.session.pending_map_confirmation
        self.assertIsNotNone(pending)
        self.assertEqual(self.session.active_copy_id, 1)
        self.session.handle_portal_panel_confirmation(f'{game.op(game.ClientOpcode.PORTAL_PANEL)}:{pending.request_id}:1')
        self.assertIsNone(self.session.active_copy_id)

    def test_treasure_scrolls_last_half_an_hour_and_one_day_cards_a_day(self):
        self.assertEqual(game._timed_item_lifetime_seconds(15_030_010), 30 * 60)
        self.assertEqual(game._timed_item_lifetime_seconds(1_210_289), 24 * 3600)
        self.assertEqual(game._timed_item_lifetime_seconds(15_029_001), 0)
        self.assertEqual(game._timed_item_lifetime_seconds(15_031_002), 30 * 60)  # 八卦封印卷轴

    def test_treasure_chests_stand_on_real_ground_and_mystery_ones_hold_three_rewards(self):
        self.session.current_map = game.GAME_DATA_CATALOG.get_map(441_000_000)
        positions = self.session._treasure_chest_positions(8)
        self.assertEqual(len(set(positions)), 8)
        for x, y in positions:
            floor = self.session.current_map.foothold_below(x, y - 2)
            self.assertIsNotNone(floor)
            self.assertAlmostEqual(floor.y_at(x), y, delta=2)

    def test_quick_sale_flags_sell_fragments_and_jade_chains_but_keep_protected_and_purple(self):
        import threading
        from types import SimpleNamespace
        from unittest.mock import Mock
        catalog = game.GAME_DATA_CATALOG
        fragments = [int(i) for i in catalog.raw_item_sections['JiNengCanJuan']]
        protected = next(
            i for i in fragments
            if (catalog.skill_fragment_recipe(i) or (0,))[0] in game.AUTO_SELL_PROTECTED_SKILL_BOOKS
        )
        plain = next(i for i in fragments if i != protected)
        item = game.InventoryItem
        bag = {
            1: item(slot=1, item_id=plain, quantity=2),
            2: item(slot=2, item_id=protected),
            3: item(slot=3, item_id=1_200_010, aptitude=3),
            4: item(slot=4, item_id=1_200_010, aptitude=4),
        }
        self.session.store = SimpleNamespace(
            lock=threading.RLock(), save=Mock(), state=SimpleNamespace(inventory=bag, money=0)
        )
        self.session._merchant_shop_config = lambda template: {"prices": {}, "sell_multiplier": 0.5}
        self.session.npcs, self.session.active_npc_object_id = {}, None
        for name in ("_send_inventory_clear", "_send_stats", "_send_shop_confirmation",
                     "_refresh_all_original_quests"):
            setattr(self.session, name, Mock())
        self.session._sell_matching_equipment(maximum_aptitude=4, maximum_strength=0, sell_flags=7)
        self.assertEqual(sorted(bag), [2, 4])

    def test_destroy_level_one_stones_removes_only_level_one_jade_and_gems(self):
        import threading
        from types import SimpleNamespace
        from unittest.mock import Mock
        item = game.InventoryItem
        bag = {
            1: item(slot=1, item_id=13_101_900, quantity=3),
            2: item(slot=2, item_id=13_101_901),
            3: item(slot=3, item_id=13_000_000, quantity=5),
            4: item(slot=4, item_id=13_000_001),
            5: item(slot=5, item_id=1_200_010),
        }
        self.session.store = SimpleNamespace(
            lock=threading.RLock(), save=Mock(), state=SimpleNamespace(inventory=bag, money=0)
        )
        for name in ("_send_inventory_clear", "_send_npc_dialog", "_send_system_chat",
                     "_refresh_all_original_quests"):
            setattr(self.session, name, Mock())
        self.session._destroy_level_one_stones(SimpleNamespace(template_id=1))
        self.assertEqual(sorted(bag), [2, 4, 5])

    def test_a_field_wealth_mouse_comes_back_after_half_an_hour(self):
        mouse = game.MonsterState(template_id=4_100_000, max_hp=10, hp=0)
        definition = game.GAME_DATA_CATALOG.get_monster_definition(4_100_000)
        self.assertEqual(self.session._monster_respawn_delay(mouse, definition), 1800)

    def test_elite_copy_monsters_do_not_respawn_inside_the_copy(self):
        self.session.active_hero_copy_id = 20001
        for template_id in (1_000_001, 5_200_003):
            monster = game.MonsterState(template_id=template_id, max_hp=10, hp=0)
            definition = game.GAME_DATA_CATALOG.get_monster_definition(template_id)
            self.assertEqual(self.session._monster_respawn_delay(monster, definition), float("inf"))

    def test_tailed_beast_copy_is_open_every_day_from_8_to_20(self):
        from unittest.mock import patch
        config = game.GAME_DATA_CATALOG.copy_config(6)
        for hour, expected in ((7, False), (8, True), (19, True), (20, False), (23, False)):
            with patch.object(game, "datetime") as fake_datetime:
                fake_datetime.now.return_value.hour = hour
                self.assertEqual(self.session._copy_open_now(6, config), expected, hour)

    def test_every_advancement_follows_the_blessing_threshold_bands(self):
        session = self.session
        self.assertTrue({"RouQuan", "XieLunYan", "LunHuiYan"} <= session.THRESHOLD_STAGE_UP_SYSTEMS)
        stage_up = {"zhufu_min": 100, "zhufu_max": 150}
        results = {
            blessing: {session._threshold_stage_up_success(stage_up, blessing, 10) for _ in range(300)}
            for blessing in (99, 150)
        }
        self.assertEqual(results, {99: {False}, 150: {True}})

    def test_pet_advancement_has_no_chance_below_the_blessing_minimum_and_is_certain_at_the_top(self):
        config = {"probability": 10, "zhufu": {"reqZhuFu1": 120, "reqZhuFu2": 180}}
        chances = {
            blessing: self.session._pet_evolution_success_chance(game.PetState(blessing=blessing), config)
            for blessing in (0, 119, 120, 150, 180, 500)
        }
        self.assertEqual((chances[0], chances[119], chances[120], chances[180], chances[500]), (0, 0, 10, 100, 100))
        self.assertTrue(10 < chances[150] < 100)
        early = {"probability": 50, "zhufu": {"reqZhuFu1": 0, "reqZhuFu2": 0}}
        self.assertEqual(self.session._pet_evolution_success_chance(game.PetState(), early), 50)

    def test_kage_world_bosses_are_allowed_on_every_public_line(self):
        self.assertEqual(self.session.RESTRICTED_WORLD_BOSS_LINES, tuple(range(1, game.PUBLIC_LINE_COUNT + 1)))

    def test_sharingan_blessing_pill_works_past_stage_8_and_stops_at_the_real_top(self):
        from types import SimpleNamespace
        from unittest.mock import Mock
        session = self.session
        session._send_system_chat = Mock()
        session._send_cultivation_blessing = Mock()
        session._consume_parameter_item = Mock(return_value=(object(), True))  # a stack of one
        pill = SimpleNamespace(parameters={"zhufu": 50})
        top = game.GAME_DATA_CATALOG.cultivation_max_stage("XieLunYan")
        for stage, accepted in ((9, True), (top, False)):
            session.store.state.progression.stages["写轮眼"] = stage
            session._send_system_chat.reset_mock()
            session._use_cultivation_blessing(1, pill, "写轮眼", "XieLunYan", game.ServerOpcode.XIELUNYAN_ACTION)
            self.assertEqual(session._send_system_chat.called, not accepted, stage)
        self.assertEqual(session.store.state.progression.stage_progress["写轮眼:祝福"], 50)

    def test_blessing_pills_are_used_as_a_whole_stack_until_the_blessing_is_full(self):
        from types import SimpleNamespace
        session = self.session
        left = {"count": 10}

        def consume(slot, definition):
            left["count"] -= 1
            return object(), left["count"] == 0

        session._consume_parameter_item = consume
        pill = SimpleNamespace()
        self.assertEqual(session._use_blessing_pills_until_full(1, pill, 0, 1000, 50), 500)
        self.assertEqual(left["count"], 0)
        left["count"] = 10
        self.assertEqual(session._use_blessing_pills_until_full(1, pill, 0, 120, 50), 120)
        self.assertEqual(left["count"], 7)

    def test_warp_packets_tell_the_client_the_line_it_is_really_on(self):
        import struct
        self.session.line_id = 3
        self.assertEqual(struct.unpack_from("<i", self.session._original_warp_to_map_payload())[0], 3)
        self.session.wire_mode = "text"
        self.messages.clear()
        self.session._send_warp()
        warp = next(m for m in self.messages if m.startswith(f"{game.op(game.ServerOpcode.WARP_TO_MAP)}:"))
        self.assertEqual(warp.split(":")[1], "3")

    def test_shuriken_breakthrough_is_announced_with_the_new_stage_name(self):
        from unittest.mock import Mock
        session = self.session
        session._broadcast_rare_event = Mock()
        progression = session.store.state.progression
        progression.stages["手里剑"] = 1
        progression.stage_progress["手里剑"] = 10_000
        progression.stage_progress["手里剑:祝福"] = 10  # guaranteed from here on
        session.store.state.money = 10**9
        session.character.zq = 10**9
        material = game.GAME_DATA_CATALOG.get_cultivation_stage("AnQi", 2)["stageUp"]["needItemId"]
        session.store.state.inventory[1] = game.InventoryItem(slot=1, item_id=material, quantity=99)
        session._advance_stage_cultivation("手里剑", "AnQi", game.AN_QI_MAX_STAGE, game.ServerOpcode.AN_QI)
        message = session._broadcast_rare_event.call_args.args[0]
        self.assertEqual(message, f"恭喜{session.character.name}玩家成功突破修炼瓶颈，掌握到了十字手里剑的使用门路。")

    @staticmethod
    def decode_stat_rows_like_the_client(payload):
        """Mirror CocoStatItemList.decode: EXP and the three money stats are doubles, the rest int32."""
        import struct
        count, position, rows = struct.unpack_from("<H", payload, 0)[0], 2, {}
        for _ in range(count):
            stat = payload[position]
            fmt = "<d" if stat in (25, 27, 28, 30) else "<i"
            rows[stat] = struct.unpack_from(fmt, payload, position + 1)[0]
            position += 1 + struct.calcsize(fmt)
        assert position == len(payload), "client would misread the packet"
        return rows

    def test_money_stats_reach_the_client_as_doubles_so_the_rows_after_them_stay_aligned(self):
        sent = []
        self.session.wire_mode = "original"
        self.session.send_text = game.FakeFlashSession.send_text.__get__(self.session)
        self.session.send_original_packet = lambda opcode, payload=b"": sent.append(bytes(payload))
        self.session.store.state.money = 3_000_000_000
        self.session._send_stats({game.StatType.MONEY: 3_000_000_000, game.StatType.WALK_SPEED: 899})
        self.assertEqual(self.decode_stat_rows_like_the_client(sent[-1]), {27: 3_000_000_000.0, 21: 899})
        login_rows = self.decode_stat_rows_like_the_client(self.session._original_update_stats_payload())
        self.assertEqual(login_rows[27], 3_000_000_000.0)
        self.assertIn(40, login_rows)  # rows after the money row survive

    def test_album_node_counts_follow_submissions_not_the_bag(self):
        level = game.GAME_DATA_CATALOG.card_levels[0]
        node = next(
            game.GAME_DATA_CATALOG.get_card_node(level, int(key))
            for key in game.GAME_DATA_CATALOG._decode_section(game.GAME_DATA_CATALOG.raw_cards[str(level)])
            if str(key).isdigit() and game.GAME_DATA_CATALOG.get_card_node(level, int(key))
        )
        requirement = node.items[0]
        self.session.store.state.inventory[1] = game.InventoryItem(
            slot=1, item_id=requirement.item_id, quantity=requirement.count)
        self.assertEqual(self.session._card_node_counts(node)[requirement.item_id], 0)
        self.session.store.state.card_submissions[f"{level}:{node.node_id}"] = {requirement.item_id: 1}
        self.assertEqual(self.session._card_node_counts(node)[requirement.item_id], 1)

    def test_one_key_sale_sells_milk_ramen_and_album_cards_only(self):
        from unittest.mock import Mock
        card = game.GAME_DATA_CATALOG.collection_card_candidates()[0]
        inventory = self.session.store.state.inventory
        inventory[1] = game.InventoryItem(slot=1, item_id=4_000_001, quantity=10)  # 牛奶（小）
        inventory[2] = game.InventoryItem(slot=2, item_id=3_000_006, quantity=5)   # 拉面（尊）
        inventory[3] = game.InventoryItem(slot=3, item_id=card, quantity=4)
        inventory[4] = game.InventoryItem(slot=4, item_id=11_000_319, quantity=3)  # unrelated item
        self.session._merchant_shop_config = lambda npc_template_id: {"prices": {}, "sell_multiplier": 0.5}
        self.session._send_inventory_clear = Mock()
        self.session._send_stats = Mock()
        self.session._send_bulk_sell_menu = Mock()
        npc = type("Npc", (), {"template_id": 1})()
        potions = dict(self.session._bulk_sell_groups("potions"))
        self.assertEqual(sorted(potions), ["拉面（尊）", "牛奶（小）"])
        self.assertEqual(list(dict(self.session._bulk_sell_groups("cards"))), ["图鉴卡片"])
        self.session._bulk_sell(npc, game.FakeFlashSession.BULK_SELL_ALL, "potions")
        self.assertEqual(sorted(inventory), [3, 4])
        self.session._bulk_sell(npc, game.FakeFlashSession.BULK_SELL_ALL, "cards")
        self.assertEqual(sorted(inventory), [4])

    def test_sharingan_has_three_susanoo_stages_and_scaled_attributes(self):
        catalog = game.GAME_DATA_CATALOG
        self.assertEqual(catalog.cultivation_max_stage("XieLunYan"), 14)
        names = [catalog.get_cultivation_stage("XieLunYan", stage)["name"] for stage in (6, 7, 8)]
        self.assertEqual(names, ["万花筒写轮眼-须佐之男一阶段", "万花筒写轮眼-须佐之男二阶段", "万花筒写轮眼-完全体须佐能乎"])
        self.assertEqual(self.session._cultivation_attributes("XieLunYan", 1)["maxhp"], 2_000)
        self.assertEqual(self.session._cultivation_attributes("XieLunYan", 5)["damage_reflect"], 2)  # not scaled
        self.assertEqual(catalog.get_skill_definition(4009).required_xielunyan, 11)  # 轮回眼 moved to stage 11
        self.session.store.state.progression.stages["写轮眼"] = 14
        self.session.store.state.progression.stage_progress["写轮眼"] = 0
        self.assertEqual(self.session._xielunyan_current_attributes(14)["maxhp"], 600_000)

    def test_130_and_140_gear_double_and_triple_the_120_stats_with_seven_lines_and_an_upgrade_chain(self):
        catalog = game.GAME_DATA_CATALOG
        base, mid, top = (catalog.get_equipment_definition(item_id) for item_id in (1010071, 1010081, 1010091))
        self.assertEqual((mid.required_level, top.required_level), (130, 140))
        self.assertEqual((mid.base_attr_value, top.base_attr_value), (base.base_attr_value * 2, base.base_attr_value * 3))
        self.assertEqual((len(mid.additional_attributes), len(top.additional_attributes)), (7, 7))
        self.assertEqual((base.next_item_id, mid.next_item_id, top.next_item_id), (1010081, 1010091, 0))
        quick = catalog.get_equipment_system_config("stageup120")["stage"]["needItem"]["upPercent"]
        self.assertEqual(-(-100 // quick), 8)  # eight 升阶灵石 fill the bar

    def test_claimed_album_nodes_add_their_points_times_ten_thousand_to_every_attribute(self):
        level = game.GAME_DATA_CATALOG.card_levels[0]
        node_id, node = next(
            (int(key), game.GAME_DATA_CATALOG.get_card_node(level, int(key)))
            for key in game.GAME_DATA_CATALOG._decode_section(game.GAME_DATA_CATALOG.raw_cards[str(level)])
            if str(key).isdigit() and game.GAME_DATA_CATALOG.get_card_node(level, int(key))
        )
        character = self.session.character
        character.ap_atk = character.ap_def = character.ap_dex = character.ap_phy = 0
        before = self.session._base_attribute_bonuses()
        self.session.store.state.card_claimed_nodes.append(f"{level}:{node_id}")
        after = self.session._base_attribute_bonuses()
        self.assertEqual(node.gain_ap % 10_000, 0)  # GameData already shows the x10000 number
        groups = node.gain_ap // 4 // 5
        self.assertEqual(game.FakeFlashSession._card_node_spendable_points(node), node.gain_ap // 10_000)
        self.assertEqual(after[game.CultivationAttribute.ATTACK] - before[game.CultivationAttribute.ATTACK], groups * 8)
        self.assertEqual(after[game.CultivationAttribute.MAX_HP] - before[game.CultivationAttribute.MAX_HP], groups * 40)
        self.assertEqual(character.ap_atk, 0)  # nothing leaks into the 16-bit spendable points

    def test_family_shop_sells_every_gift_pack_and_charges_50_only_for_tsunade_and_kazekage(self):
        rows = {item_id: price for item_id, _, price in self.session._family_shop_rows()}
        self.assertEqual(len(rows), len(game.GAME_DATA_CATALOG.raw_item_sections["LiBao"]))
        self.assertEqual({rows[11_010_014], rows[11_010_002], rows[11_010_007]}, {50})
        self.assertEqual({price for item_id, price in rows.items() if item_id not in (11_010_014, 11_010_002, 11_010_007)}, {20})
        progression = self.session.store.state.progression
        progression.family_contribution = 100
        self.session._buy_family_shop_item(11_010_014)
        self.assertEqual(progression.family_contribution, 50)
        self.assertEqual(sum(i.quantity for i in self.session.store.state.inventory.values() if i.item_id == 11_010_014), 1)

    def test_opening_the_family_shop_tells_the_client_the_contribution_it_owns(self):
        self.session.store.state.progression.family_contribution = 3_549_980
        self.messages.clear()
        self.session.handle_banghui(f"{game.op(game.ClientOpcode.BANGHUI)}:205")
        contribution = f"{game.op(game.ServerOpcode.BANGHUI)}:20:3549980"
        self.assertIn(contribution, self.messages)

    def test_direct_warp_home_clears_instance_and_keeps_unclaimed_completion_prize(self):
        self.ordinary_copy()
        self.store.state.progression.stage_progress['副本待领:5'] = 1
        self.session._warp_to_map(100000000)
        self.assertEqual(self.session.character.map_id, 100000000)
        self.assertIsNone(self.session.active_copy_id)
        self.assertEqual(self.session.copy_instance_id, 0)
        self.assertFalse(self.session.active_copy_finished)
        self.assertEqual(self.store.state.progression.stage_progress['副本待领:5'], 1)
        self.assertTrue(any(message.startswith(f'{game.op(game.ServerOpcode.COPY_ACTION)}:6:')
                            for message in self.messages))

    def test_internal_warp_keeps_copy_instance(self):
        self.ordinary_copy(1)
        self.session._warp_to_map(self.session.character.map_id)
        self.assertEqual((self.session.active_copy_id, self.session.copy_instance_id), (1, 123))

    def test_rejected_destination_does_not_clear_elite_context(self):
        self.session.active_hero_copy_id = 20205
        self.session.active_hero_map_id = 465070000
        self.session.copy_instance_id = 123
        self.session._warp_to_map(100000000, entry_portal_id='missing-portal')
        self.assertEqual(self.session.active_hero_copy_id, 20205)
        self.assertEqual(self.session.copy_instance_id, 123)

    def test_leaving_ordinary_elite_and_pve_contexts_returns_to_public_world(self):
        for kind in ('ordinary', 'elite', 'pve'):
            with self.subTest(kind=kind):
                if kind == 'ordinary':
                    self.ordinary_copy()
                elif kind == 'elite':
                    self.session.active_hero_copy_id = 20205
                    self.session.active_hero_map_id = 465070000
                    self.session.active_hero_boss_id = 5200009
                else:
                    self.session.active_pve_level = 1
                    self.session.active_pve_map_id = game.GAME_DATA_CATALOG.pve_levels()[1]['A']['mapid']
                self.session.copy_instance_id = 123
                self.session._warp_to_map(100000000)
                self.assertIsNone(self.session.active_copy_id)
                self.assertIsNone(self.session.active_hero_copy_id)
                self.assertEqual(self.session.active_pve_level, 0)
                self.assertEqual(self.session.copy_instance_id, 0)

    def test_arrival_home_removes_old_combat_and_allows_meditation(self):
        self.ordinary_copy()
        self.session.last_combat_at = time.monotonic()
        self.session.last_boss_fight_at = time.monotonic()
        self.session._warp_to_map(100000000)
        self.session.handle_heal_over_time('86:1')
        self.assertTrue(self.session.healing_active)
        self.assertEqual(self.session._boss_teleport_lock_remaining(), 0)

    def test_normal_exit_still_sends_exactly_one_exit_and_preserves_reward(self):
        self.ordinary_copy()
        self.store.state.progression.stage_progress['副本待领:5'] = 1
        self.session._leave_active_copy()
        self.assertEqual(self.session.character.map_id, 100000000)
        self.assertIsNone(self.session.active_copy_id)
        self.assertEqual(self.store.state.progression.stage_progress['副本待领:5'], 1)
        exits = [message for message in self.messages
                 if message.startswith(f'{game.op(game.ServerOpcode.COPY_ACTION)}:6:')]
        self.assertEqual(len(exits), 1)


    def test_skill_upgrade_costs_exist_up_to_the_soft_cap(self):
        definition = game.GAME_DATA_CATALOG.get_skill_definition(1_001_001) or game.GAME_DATA_CATALOG.get_skill_definition(2_001)
        for level in (121, 150):
            coins, essence = definition.upgrade_requirements(level)
            self.assertGreater(coins, 0)
            self.assertGreater(essence, 0)

    def test_unsealing_skill_at_or_above_the_attack_level_blocks_the_seal(self):
        seal = game.GAME_DATA_CATALOG.get_skill_definition(2_001)
        self.store.state.skills[seal.opposite_skill_id] = game.SkillState(seal.opposite_skill_id, level=120)
        self.assertTrue(self.session._outranks_attack_skill(seal, 114))
        self.assertFalse(self.session._outranks_attack_skill(seal, 121))
        self.assertFalse(
            all(self.session._skill_status_triggered(seal, 114, player_target=self.session) for _ in range(200))
            and True
        )


    def test_six_paths_starts_at_double_the_outer_path_and_grows_with_the_bar(self):
        progression = self.store.state.progression
        progression.stages['轮眼'] = 9
        progression.stage_progress['轮眼'] = 0
        start = self.session._lunhuiyan_current_attributes(9)
        self.assertEqual((start['maxhp'], start['atk'], start['def'], start['avd']), (6_000, 1_200, 600, 60))
        progression.stage_progress['轮眼'] = 37_500
        half = self.session._lunhuiyan_current_attributes(9)
        self.assertEqual((half['maxhp'], half['maxmp']), (30_033_000, 1_500_000))
        progression.stage_progress['轮眼'] = 75_000
        full = self.session._lunhuiyan_current_attributes(9)
        self.assertEqual(
            (full['maxhp'], full['maxmp'], full['atk'], full['def']),
            (60_060_000, 3_000_000, 6_012_000, 6_006_000),
        )

    def test_a_boss_kill_adds_half_a_percent_of_the_six_paths_bar(self):
        progression = self.store.state.progression
        progression.stages['轮眼'] = 9
        progression.stage_progress['轮眼'] = 0
        self.session._advance_six_paths_on_boss_kill()
        self.assertEqual(progression.stage_progress['轮眼'], 375)

    def test_orochimaru_clone_runs_away_from_a_nearby_player(self):
        moves = []
        monster = game.MonsterState(object_id=1, template_id=game.OROCHIMARU_CLONE_TEMPLATE_ID, x=1000, y=100, foothold=1)
        floor = type('Floor', (), {'left': 0, 'right': 2000, 'foothold_id': 1, 'y_at': lambda self, x: 100})()
        self.session._broadcast_server_monster_move = lambda m, x, y, ms, now: moves.append(x)
        player = type('Player', (), {'x': 900, 'y': 100})()
        handled = self.session._tick_orochimaru_clone_flee(monster, floor, 1000, 100, [player], 10.0)
        self.assertTrue(handled)
        self.assertGreater(moves[0], 1000)
        far_player = type('Player', (), {'x': 100, 'y': 100})()
        self.assertFalse(self.session._tick_orochimaru_clone_flee(monster, floor, 1000, 100, [far_player], 20.0))


if __name__ == '__main__':
    unittest.main(verbosity=2)
