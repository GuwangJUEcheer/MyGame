"""准六道 and 六道 gear: huge base values, ten extra attributes, 20 stars of strengthening and refining with 精炼锤 up to 25."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
WEAPON_GOD, WEAPON_SHADOW, WEAPON_SIX = 1_010_091, 1_010_101, 1_010_111
WEAPON_FINAL = 1_010_121
CLOAK_SHADOW, CLOAK_SIX = 1_120_100, 1_120_110
BEADS, STAGE_BEADS, HAMMER = 16_000_016, 16_000_019, 15_028_002
STONE = 16_000_122
NPC = SimpleNamespace(template_id=game.SIX_PATHS_NPC_ID)


class FixedRoll:
    """A random source whose every percent roll lands on `value` (0 always succeeds, 99 always fails)."""
    def __init__(self, value):
        self.value = value

    def randrange(self, stop):
        return self.value

    def randint(self, low, high):
        return low


class SixPathsStatsDataTests(unittest.TestCase):
    def setUp(self):
        patcher = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        patcher.start()
        self.addCleanup(patcher.stop)

    def definition(self, item_id):
        return CATALOG.get_equipment_definition(item_id)

    def test_the_super_shadow_base_value_is_one_and_a_half_times_the_god_tier_and_not_one(self):
        self.assertEqual((self.definition(WEAPON_SHADOW).base_attr_value, self.definition(WEAPON_SHADOW).max_endure),
                         (round(self.definition(WEAPON_GOD).base_attr_value * 1.5), 460))

    def test_a_six_paths_weapon_has_one_and_a_half_times_the_super_shadow_base_attack(self):
        weapon = self.definition(WEAPON_SIX)
        self.assertEqual((weapon.stage, weapon.required_level, weapon.base_attr_type, weapon.base_attr_value),
                         (11, 160, int(game.EquipmentAttribute.ATTACK), round(self.definition(WEAPON_SHADOW).base_attr_value * 1.5)))

    def test_a_final_six_paths_weapon_has_one_and_a_half_times_the_quasi_base_and_its_25_stars_fit_a_32_bit_value(self):
        final = self.definition(WEAPON_FINAL)
        self.assertEqual((final.stage, final.required_level, final.base_attr_value),
                         (12, 180, round(self.definition(WEAPON_SIX).base_attr_value * 1.5)))
        item = game.InventoryItem(item_id=WEAPON_FINAL, slot=1, strength_level=25, base_attr_value=final.base_attr_value)
        self.assertLess(game.FakeFlashSession._equipment_strength_value(item, final), 2 ** 31)

    def test_twenty_stars_add_seventy_percent_of_the_base_on_every_tier(self):
        for item_id, share in ((WEAPON_SHADOW, 1), (WEAPON_SIX, 1), (WEAPON_FINAL, 1)):
            definition = self.definition(item_id)
            item = game.InventoryItem(item_id=item_id, slot=1, strength_level=20, base_attr_value=definition.base_attr_value)
            self.assertEqual(game.FakeFlashSession._equipment_strength_value(item, definition), round(definition.base_attr_value * 0.7 * share), item_id)

    def test_no_part_loses_base_value_star_bonus_or_extras_on_the_way_up_from_the_super_shadow_tier(self):
        basic = CATALOG.get_equipment_system_config('basic')
        plus = CATALOG.get_equipment_system_config('plus')

        def extras_by_type(stage, part):
            sums = {}
            for row in plus[f'stage{stage}'][part].values():
                sums[row['type']] = sums.get(row['type'], 0) + row['valueTo']
            return sums

        for part, row in basic.items():
            if not isinstance(row, dict) or 'stage10' not in row or 'stage11' not in row:
                continue
            for below, above in ((10, 11), (11, 12)):
                self.assertGreaterEqual(row[f'stage{above}']['attribute'], row[f'stage{below}']['attribute'], (part, above))
                lower, higher = extras_by_type(below, part), extras_by_type(above, part)
                for kind, total in lower.items():
                    self.assertGreaterEqual(higher.get(kind, 0), total, (part, above, kind))

    def test_every_refined_star_adds_a_lot_more(self):
        definition = self.definition(WEAPON_SIX)
        values = []
        for star in range(20, 26):
            item = game.InventoryItem(item_id=WEAPON_SIX, slot=1, strength_level=star, base_attr_value=definition.base_attr_value)
            values.append(game.FakeFlashSession._equipment_strength_value(item, definition))
        steps = [after - before for before, after in zip(values, values[1:])]
        self.assertTrue(all(step > definition.base_attr_value * 0.04 for step in steps), steps)      # 3 to 5 per cent of the base per star

    def test_a_six_paths_piece_has_ten_extra_attributes(self):
        for part in ('EquipA', 'EquipC', 'EquipL'):
            self.assertEqual(len(CATALOG.get_equipment_system_config('plus')['stage11'][part]), 10, part)

    def test_the_star_rows_run_to_25_with_beads_for_the_strengthening_and_a_hammer_for_the_refining(self):
        rows = CATALOG.get_equipment_system_config('strength')
        for star in range(12, 21):
            self.assertEqual((rows[f'level{star}']['needItemId'], rows[f'level{star}']['stageItemId']), (BEADS, STAGE_BEADS), star)
        for star in range(21, 26):
            self.assertEqual((rows[f'level{star}']['needItemId'], rows[f'level{star}']['needItemCnt']), (HAMMER, 1), star)


class SixPathsStarsTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        session.random = FixedRoll(0)
        session.sent = []
        session.send_text = session.sent.append
        for name in ('send_original_packet', '_send_stats', '_send_all_stats', '_send_system_chat', '_send_npc_dialog',
                     '_send_inventory_add', '_send_inventory_update', '_send_inventory_clear', '_clamp_resources_after_equipment_change',
                     '_send_equipment_slot_update'):
            setattr(session, name, Mock())
        self.store.state.inventory.clear()
        self.store.state.money = 10_000_000

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def give(self, item_id, quantity=1, slot=None, **fields):
        slot = slot or max([0, *[s for s in self.store.state.inventory if s > 0]]) + 1
        item = game.InventoryItem(item_id=item_id, slot=slot, quantity=quantity, **fields)
        self.store.state.inventory[slot] = item
        return item

    def piece(self, item_id, star, aptitude=4):
        definition = CATALOG.get_equipment_definition(item_id)
        item = self.give(item_id, aptitude=aptitude, base_attr_type=definition.base_attr_type, base_attr_value=definition.base_attr_value,
                         strength_level=star, strength_info=[True] * star)
        item.strength_value = game.FakeFlashSession._equipment_strength_value(item, definition)
        return item

    def left(self, item_id):
        return sum(i.quantity for i in self.store.state.inventory.values() if i.item_id == item_id)

    def strengthen(self, item):
        self.session._forge_strength_level(item, CATALOG.get_equipment_definition(item.item_id), ['0', str(item.slot), '0'])

    def refine(self, item):
        self.session._forge_level_eleven(item, CATALOG.get_equipment_definition(item.item_id), ['0', str(item.slot)])

    def test_a_six_paths_piece_strengthens_from_11_to_20_for_beads_and_four_stage_beads(self):
        item = self.piece(WEAPON_SIX, 11)
        self.give(BEADS, 500)
        self.give(STAGE_BEADS, 40)
        self.strengthen(item)
        self.assertEqual((item.strength_level, self.left(BEADS), self.left(STAGE_BEADS)), (12, 500 - 180, 36))

    def test_strengthening_stops_at_20_and_refining_continues_to_25(self):
        item = self.piece(WEAPON_SIX, 20)
        self.give(BEADS, 500)
        self.give(STAGE_BEADS, 40)
        self.give(HAMMER, 10)
        self.strengthen(item)
        self.assertEqual((item.strength_level, self.left(BEADS)), (20, 500))
        for expected in (21, 22, 23, 24, 25):
            self.refine(item)
            self.assertEqual(item.strength_level, expected)
        self.refine(item)
        self.assertEqual((item.strength_level, self.left(HAMMER)), (25, 5))

    def test_every_refined_star_raises_the_pieces_stat_by_a_lot(self):
        item = self.piece(WEAPON_SIX, 20)
        self.give(HAMMER, 5)
        before = item.strength_value
        self.refine(item)
        self.assertGreater(item.strength_value - before, CATALOG.get_equipment_definition(WEAPON_SIX).base_attr_value * 0.04)

    def test_a_failed_refine_keeps_the_star_and_takes_the_hammer(self):
        item = self.piece(WEAPON_SIX, 22)
        self.give(HAMMER, 3)
        self.session.random = FixedRoll(99)
        self.refine(item)
        self.assertEqual((item.strength_level, self.left(HAMMER)), (22, 2))

    def test_the_lower_tiers_cannot_go_past_their_old_limits(self):
        item = self.piece(WEAPON_SHADOW, 11)
        self.give(BEADS, 500)
        self.give(STAGE_BEADS, 40)
        self.strengthen(item)
        self.assertEqual((item.strength_level, self.left(BEADS)), (11, 500))
        twenty = self.piece(WEAPON_SHADOW, 20)
        self.give(HAMMER, 3)
        self.refine(twenty)
        self.assertEqual((twenty.strength_level, self.left(HAMMER)), (20, 3))

    def test_a_piece_made_in_the_forge_gets_ten_extra_attributes_and_the_big_base_value(self):
        piece = self.piece(WEAPON_SHADOW, 12)
        piece.stageup120_percent = 99
        self.give(STONE, 1)
        self.session._send_equipment_slot_update = Mock()
        self.session._forge_stage_up_120(piece, CATALOG.get_equipment_definition(WEAPON_SHADOW), ['', '', str(next(s for s, i in self.store.state.inventory.items() if i.item_id == STONE))])
        target = CATALOG.get_equipment_definition(WEAPON_SIX)
        extras = CATALOG.get_equipment_system_config('plus')['stage11']['EquipA']
        self.assertEqual((piece.item_id, piece.base_attr_value, len(piece.plus_attributes)), (WEAPON_SIX, target.base_attr_value, 10))
        for (attribute, value), row in zip(piece.plus_attributes, [extras[str(i)] for i in range(10)]):
            self.assertTrue(row['valueFrom'] <= value <= row['valueTo'], (attribute, value, row))
        self.assertEqual(piece.strength_value, game.FakeFlashSession._equipment_strength_value(piece, target))

    def test_an_old_super_shadow_piece_with_a_base_value_of_one_is_repaired(self):
        piece = self.give(WEAPON_SHADOW, aptitude=4, base_attr_type=int(game.EquipmentAttribute.ATTACK), base_attr_value=1, max_endure=100, endure=100)
        self.session._normalize_tier_equipment()
        definition = CATALOG.get_equipment_definition(WEAPON_SHADOW)
        self.assertEqual((piece.base_attr_value, piece.max_endure), (definition.base_attr_value, 460))


if __name__ == '__main__':
    unittest.main()
