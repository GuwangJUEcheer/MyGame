"""准六道 (level 160) and 六道 (level 180) equipment, made one tier at a time by 六道仙人 from 神 and 超影 pieces."""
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
STONE, BEAD = 16_000_122, 16_000_019
FINAL_STONES, FINAL_BEADS = 40, 50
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
        self.assertIn('六道仙人', CATALOG.get_item_definition(QUASI_SIX_PATHS[0]).description)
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

    def test_he_offers_the_upgrade_menu(self):
        self.assertEqual(game.FakeFlashSession.NPC_SERVICE_MENUS[game.SIX_PATHS_NPC_ID],
                         (('六道升阶', game.NpcMenuAction.SIX_PATHS_UPGRADE),))


class SixPathsUpgradeTests(unittest.TestCase):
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
                     '_send_equipment_slot_update'):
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

    def materials(self, pieces=1, extra_stones=0, extra_beads=0):
        self.give(STONE, 15 * pieces + extra_stones)
        self.give(BEAD, 20 * pieces + extra_beads)

    def left(self, item_id):
        return sum(i.quantity for i in self.store.state.inventory.values() if i.item_id == item_id)

    def menu_rows(self):
        return self.session._send_npc_dialog.call_args.args[2].split('@')

    def test_the_menu_lists_god_super_shadow_and_quasi_pieces_worn_ones_first_and_never_a_six_paths_piece(self):
        bag = self.give(SUPER_SHADOW[0])
        god = self.give(GOD_IDS[1])
        self.give(SIX_PATHS[2])
        worn = self.give(SUPER_SHADOW[5], slot=-1)
        self.session._send_six_paths_menu(NPC)
        self.assertEqual((self.session.six_paths_slots, len(self.menu_rows())), ([worn.slot, bag.slot, god.slot], 4))
        self.assertIn('身上', self.menu_rows()[0])

    def test_a_god_piece_becomes_the_super_shadow_piece_for_the_same_stones_and_beads(self):
        piece = self.give(GOD_IDS[0])
        self.materials(extra_stones=2, extra_beads=1)
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((piece.item_id, self.left(STONE), self.left(BEAD)), (SUPER_SHADOW[0], 2, 1))

    def test_the_way_from_god_to_quasi_six_paths_takes_two_sets(self):
        piece = self.give(GOD_IDS[0])
        self.materials(pieces=2)
        for _ in range(2):
            self.session._send_six_paths_menu(NPC)
            self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((piece.item_id, self.left(STONE), self.left(BEAD)), (QUASI_SIX_PATHS[0], 0, 0))

    def test_the_speech_and_the_stones_descriptions_say_where_to_go(self):
        speech = next(value[1] for key, value in CATALOG.npc_strings.items() if str(key) in ('82', '00000082'))
        self.assertIn('神装', speech)
        self.assertIn('快速进阶', CATALOG.item_strings['FuZhuWuPin'][str(STONE)]['desc'])
        self.assertIn('六道仙人', CATALOG.item_strings['FuZhuWuPin'][str(BEAD)]['desc'])

    def test_one_piece_costs_fifteen_stones_and_twenty_beads_and_becomes_the_quasi_six_paths_piece(self):
        piece = self.give(SUPER_SHADOW[0])
        self.materials(extra_stones=3, extra_beads=4)
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((piece.item_id, self.left(STONE), self.left(BEAD)), (QUASI_SIX_PATHS[0], 3, 4))

    def test_a_worn_piece_is_upgraded_in_place(self):
        worn = self.give(SUPER_SHADOW[5], slot=-3)
        self.materials()
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((worn.item_id, worn.slot, self.left(STONE), self.left(BEAD)), (QUASI_SIX_PATHS[5], -3, 0, 0))

    def test_it_keeps_the_pieces_star_level_and_gives_the_new_base_values(self):
        piece = self.give(SUPER_SHADOW[0])
        piece.strength_level = 7
        self.materials()
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        target = CATALOG.get_equipment_definition(QUASI_SIX_PATHS[0])
        self.assertEqual((piece.strength_level, piece.base_attr_value, piece.max_endure), (7, target.base_attr_value, target.max_endure))

    def test_without_enough_of_either_material_nothing_is_taken(self):
        piece = self.give(SUPER_SHADOW[0])
        self.give(STONE, 15)
        self.give(BEAD, 19)
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((piece.item_id, self.left(STONE), self.left(BEAD)), (SUPER_SHADOW[0], 15, 19))
        self.assertIn('升阶灵珠×1', self.session._send_npc_dialog.call_args.args[0])

    def test_two_pieces_need_two_sets_and_each_is_upgraded_separately(self):
        first, second = self.give(SUPER_SHADOW[0]), self.give(SUPER_SHADOW[1])
        self.materials(pieces=1)
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.session._upgrade_to_six_paths(NPC, 1)
        self.assertEqual(sorted([first.item_id, second.item_id]), sorted([QUASI_SIX_PATHS[0], SUPER_SHADOW[1]]))

    def test_a_quasi_piece_becomes_the_six_paths_piece_for_forty_stones_and_fifty_beads(self):
        piece = self.give(QUASI_SIX_PATHS[0])
        self.give(STONE, FINAL_STONES + 3)
        self.give(BEAD, FINAL_BEADS + 4)
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((piece.item_id, len(piece.plus_attributes), self.left(STONE), self.left(BEAD)),
                         (SIX_PATHS[0], game.SIX_PATHS_EXTRA_ATTRIBUTE_COUNT, 3, 4))

    def test_the_small_set_of_materials_is_not_enough_for_the_last_step(self):
        piece = self.give(QUASI_SIX_PATHS[0])
        self.materials()
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((piece.item_id, self.left(STONE), self.left(BEAD)), (QUASI_SIX_PATHS[0], 15, 20))
        self.assertIn(f'升阶灵石×{FINAL_STONES - 15}', self.session._send_npc_dialog.call_args.args[0])

    def test_a_six_paths_piece_cannot_be_upgraded_and_a_stale_row_is_refused(self):
        piece = self.give(QUASI_SIX_PATHS[0])
        self.give(STONE, FINAL_STONES * 2)
        self.give(BEAD, FINAL_BEADS * 2)
        self.session._send_six_paths_menu(NPC)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.session._upgrade_to_six_paths(NPC, 0)
        self.assertEqual((piece.item_id, self.left(STONE)), (SIX_PATHS[0], FINAL_STONES))

    def test_the_menu_row_ids_do_not_collide_with_the_other_menus(self):
        base = game.FakeFlashSession.SIX_PATHS_MENU_BASE
        others = (7_000, 7_100, 7_200, 7_300, 7_400, 7_500, 7_600, 7_700, 7_800)
        self.assertTrue(all(not (other <= base < other + 100 or base <= other < base + game.FakeFlashSession.SIX_PATHS_MENU_MAX_ROWS)
                            for other in others))


if __name__ == '__main__':
    unittest.main()
