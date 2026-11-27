"""准六道 (level 160) and 六道 (level 180) equipment, made one tier at a time in the forge window with 升阶灵石, which 六道仙人 sells."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
GOD_IDS = (*range(1_010_091, 1_010_095), 1_020_090, *range(1_030_091, 1_030_095), *range(1_040_091, 1_040_095),
           *range(1_050_091, 1_050_095), *range(1_060_091, 1_060_095), 1_070_090, 1_080_090, 1_090_090, 1_100_090,
           1_110_090, 1_120_090)
SUPER_SHADOW = tuple(i + 10 for i in GOD_IDS)
QUASI_SIX_PATHS = tuple(i + 20 for i in GOD_IDS)
SIX_PATHS = tuple(i + 30 for i in GOD_IDS)
STONE, DIVINE_STONE = 16_000_122, 16_000_123
NPC = SimpleNamespace(template_id=game.SIX_PATHS_NPC_ID)


def stats(item_id):
    record = CATALOG._decode_section(CATALOG.raw_equipment[f'0{item_id}'])
    return {name: int(value) for name, value in (pair.split(':') for pair in record['info']['addAttr'].split(';'))}


class SixPathsTierDataTests(unittest.TestCase):
    def test_the_sets_are_called_super_shadow_quasi_six_paths_and_six_paths(self):
        for god, shadow, quasi, six in zip(GOD_IDS, SUPER_SHADOW, QUASI_SIX_PATHS, SIX_PATHS):
            god_name = CATALOG.get_item_definition(god).name
            self.assertEqual(CATALOG.get_item_definition(shadow).name, god_name.replace('(神)', '(超影)'), shadow)
            self.assertEqual(CATALOG.get_item_definition(quasi).name, god_name.replace('(神)', '(准六道)'), quasi)
            self.assertEqual(CATALOG.get_item_definition(six).name, god_name.replace('(神)', '(六道)'), six)

    def test_the_new_set_is_level_160_in_the_same_slots_and_classes(self):
        for shadow, six in zip(SUPER_SHADOW, QUASI_SIX_PATHS):
            before, after = CATALOG.get_equipment_definition(shadow), CATALOG.get_equipment_definition(six)
            self.assertEqual((after.required_level, after.position, after.required_job), (160, before.position, before.required_job), six)
            self.assertGreater(CATALOG.get_item_definition(six).price, CATALOG.get_item_definition(shadow).price)

    def test_every_fixed_stat_is_ten_times_the_super_shadow_piece_and_ignore_def_is_30(self):
        for shadow, six in zip(SUPER_SHADOW, QUASI_SIX_PATHS):
            before, after = stats(shadow), stats(six)
            self.assertEqual(after, {name: 30 if name == 'ignore_def' else value * 10 for name, value in before.items()}, six)

    def test_the_final_set_is_level_180_stage_12_with_stats_twice_the_quasi_pieces_and_ignore_def_40(self):
        for quasi, six in zip(QUASI_SIX_PATHS, SIX_PATHS):
            before, after = CATALOG.get_equipment_definition(quasi), CATALOG.get_equipment_definition(six)
            self.assertEqual((after.required_level, after.stage, after.position, after.required_job),
                             (180, 12, before.position, before.required_job), six)
            self.assertEqual(stats(six), {name: 40 if name == 'ignore_def' else value * 2 for name, value in stats(quasi).items()}, six)
            self.assertGreater(CATALOG.get_item_definition(six).price, CATALOG.get_item_definition(quasi).price)

    def test_stage_12_has_a_base_value_a_hundred_times_the_god_pieces_and_extras_twice_the_quasi_ranges(self):
        basic = CATALOG.get_equipment_system_config('basic')['EquipA']
        self.assertEqual(basic['stage12']['attribute'], basic['stage9']['attribute'] * 100)
        plus = CATALOG.get_equipment_system_config('plus')
        eleven, twelve = plus['stage11']['EquipA'], plus['stage12']['EquipA']
        self.assertEqual({key: (2 * value['valueFrom'], 2 * value['valueTo']) for key, value in eleven.items()},
                         {key: (value['valueFrom'], value['valueTo']) for key, value in twelve.items()})

    def test_the_icons_exist_and_the_description_says_where_they_come_from(self):
        self.assertEqual([i for i in QUASI_SIX_PATHS + SIX_PATHS if not (WWW / f'swf/ZhuangBei/ZhuangBei_0{i}_info.swf').exists()], [])
        self.assertIn('快速进阶', CATALOG.get_item_definition(QUASI_SIX_PATHS[0]).description)
        self.assertIn('准六道装备', CATALOG.get_item_definition(SIX_PATHS[0]).description)

    def test_monsters_and_bosses_never_drop_the_new_set_however_strong(self):
        for level, boss in ((150, False), (160, True), (200, True), (300, True)):
            pool = set(CATALOG.drop_candidates_by_kind(level, boss)['equipment'])
            self.assertEqual(pool & set(QUASI_SIX_PATHS + SIX_PATHS), set(), (level, boss))
        self.assertEqual(set(CATALOG.drop_candidates_by_kind(200, True)['equipment']), set(SUPER_SHADOW))

    def test_the_sage_stands_in_konoha_and_is_named(self):
        konoha = CATALOG.get_map(100_000_000)
        self.assertIn(game.SIX_PATHS_NPC_ID, [npc.template_id for npc in konoha.npcs])
        self.assertEqual(CATALOG.npc_strings[game.SIX_PATHS_NPC_ID][0], '六道仙人')

    def test_he_sells_the_stones(self):
        self.assertEqual(game.FakeFlashSession.NPC_SERVICE_MENUS[game.SIX_PATHS_NPC_ID],
                         (('购买升阶灵石', game.NpcMenuAction.STONE_SHOP),))


class StoneShopTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        for name in ('send_text', 'send_original_packet', '_send_stats', '_send_all_stats', '_send_system_chat', '_send_npc_dialog',
                     '_send_inventory_add', '_send_inventory_update', '_send_inventory_clear', '_clamp_resources_after_equipment_change',
                     '_send_equipment_slot_update', '_send_czhuodong_inventory_changes'):
            setattr(session, name, Mock())
        self.store.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def give(self, item_id, quantity=1, slot=None):
        slot = slot or max([0, *[s for s in self.store.state.inventory if s > 0]]) + 1
        self.store.state.inventory[slot] = game.InventoryItem(item_id=item_id, slot=slot, quantity=quantity)
        return self.store.state.inventory[slot]

    def left(self, item_id):
        return sum(i.quantity for i in self.store.state.inventory.values() if i.item_id == item_id)

    def menu_rows(self):
        return self.session._send_npc_dialog.call_args.args[2].split('@')

    def shop_row(self, item_id, count):
        return next(i for i, (item, number, _) in enumerate(game.STONE_SHOP) if (item, number) == (item_id, count))

    def test_the_speech_says_where_the_stones_are_used(self):
        speech = next(value[1] for key, value in CATALOG.npc_strings.items() if str(key) in ('82', '00000082'))
        self.assertIn('快速进阶', speech)
        self.assertIn('快速进阶', CATALOG.item_strings['FuZhuWuPin'][str(STONE)]['desc'])

    def test_ten_stones_cost_a_million_gold(self):
        self.store.state.money = 1_500_000
        self.session._buy_stones(NPC, self.shop_row(STONE, 10))
        self.assertEqual((self.left(STONE), self.store.state.money), (10, 500_000))

    def test_without_the_gold_nothing_is_sold(self):
        self.store.state.money = 99_999
        self.session._buy_stones(NPC, self.shop_row(STONE, 1))
        self.assertEqual((self.left(STONE), self.store.state.money), (0, 99_999))
        self.assertIn('金币不够', self.session._send_npc_dialog.call_args.args[0])

    def test_the_divine_stone_is_sold_too(self):
        self.store.state.money = 300_000
        self.session._buy_stones(NPC, self.shop_row(DIVINE_STONE, 1))
        self.assertEqual((self.left(DIVINE_STONE), self.store.state.money), (1, 0))

    def test_the_shop_rows_do_not_collide_with_the_other_menus(self):
        base = game.FakeFlashSession.STONE_SHOP_MENU_BASE
        others = (7_000, 7_100, 7_200, 7_300, 7_400, 7_500, 7_600, 7_700, 7_800)
        self.assertTrue(all(not (other <= base < other + 100 or base <= other < base + len(game.STONE_SHOP)) for other in others))

    def test_a_worn_piece_above_the_characters_level_goes_back_to_the_bag_at_login(self):
        self.session.character.level = 170
        worn = self.give(SIX_PATHS[5], slot=-3)
        self.session._normalize_tier_equipment()
        self.assertEqual((worn.slot > 0, -3 in self.store.state.inventory), (True, False))

    def test_a_worn_piece_within_the_level_stays_on(self):
        self.session.character.level = 180
        worn = self.give(SIX_PATHS[5], slot=-3)
        self.session._normalize_tier_equipment()
        self.assertEqual(worn.slot, -3)


if __name__ == '__main__':
    unittest.main()
