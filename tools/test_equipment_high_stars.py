"""Exercise the real forge handlers and disposable JSON saves, never player progress."""
from pathlib import Path
import os
import socket
import tempfile
import unittest
from unittest.mock import patch

# Importing the server must not initialize the live account directory.
_environment = tempfile.TemporaryDirectory(prefix="high-star-import-")
os.environ["NARUTO_MULTIPLAYER_ROOT"] = str(Path(_environment.name) / "accounts")
os.environ["NARUTO_SAVE_PATH"] = str(Path(_environment.name) / "default.json")
os.environ.setdefault("NARUTO_GAME_DATA_PATH", str(
    Path(__file__).resolve().parents[1] / "output/equipment-high-stars/candidate/GameData.dat"))

import fake_flash_server as game


class FixedRoll:
    def __init__(self, value):
        self.value = value

    def randrange(self, stop):
        assert stop == 100
        return self.value


CANDIDATE_DATA = Path(__file__).resolve().parents[1] / "output/equipment-high-stars/candidate/GameData.dat"


class EquipmentHighStarsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # These rules (120-level gear: 20 stars, refined to 21) live in the staged candidate data, whatever
        # data an earlier test module loaded into the server.
        cls.catalog_patch = patch.object(game, "GAME_DATA_CATALOG", game.GameDataCatalog(CANDIDATE_DATA))
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="equipment-high-stars-")
        self.path = Path(self.temp.name) / "player.json"
        self.conn = socket.socket()
        self.conn.bind(("127.0.0.1", 0))
        self.store = game.SinglePlayerStore(self.path)
        self.session = game.FakeFlashSession(self.conn, ("127.0.0.1", 0), "127.0.0.1", store=self.store)
        self.session.wire_mode = "original"
        self.messages = []
        self.packets = []
        self.session.send_text = self.messages.append
        self.session.send_original_packet = lambda opcode, body: self.packets.append((opcode, body))
        self.session.random = FixedRoll(0)
        self.store.state.inventory.clear()
        self.store.state.money = 1_000_000
        self.definition = game.GAME_DATA_CATALOG.get_equipment_definition(1010071)
        self.item = game.InventoryItem(
            slot=1, item_id=self.definition.item_id, aptitude=4,
            base_attr_type=self.definition.base_attr_type,
            base_attr_value=self.definition.base_attr_value, strength_level=11,
            strength_info=[True] * 11, forge_additive_ratio=35,
            plus_attributes=[[int(game.EquipmentAttribute.ATTACK), 13]],
            inlays=[[1, 1, int(game.EquipmentAttribute.ATTACK), 1, 9]],
        )
        self.item.strength_value = self.session._equipment_strength_value(self.item, self.definition)
        self.store.state.inventory[1] = self.item
        self.material(2, 16_000_016, 5000)
        self.material(3, 16_000_019, 100)
        self.material(4, 15_028_002, 10)

    def tearDown(self):
        self.store.flush_background_writes()
        self.conn.close()
        self.temp.cleanup()

    def material(self, slot, item_id, quantity):
        self.store.state.inventory[slot] = game.InventoryItem(slot=slot, item_id=item_id, quantity=quantity)

    def act(self, action, help_count=0):
        self.session.handle_item_change(f"{int(game.ClientOpcode.ITEM_CHANGE)}:{int(action)}:1:{help_count}")

    def quantity(self, item_id):
        return self.session._inventory_item_quantity(item_id)

    def test_all_nine_steps_consume_both_materials_and_reach_exactly_ten_times(self):
        # Use an odd base as well, so ratio rounding cannot break the exact multiplier.
        self.item.base_attr_value += 1
        self.item.strength_value = self.session._equipment_strength_value(self.item, self.definition)
        baseline = self.item.base_attr_value + self.item.strength_value
        for target in range(12, 21):
            with self.subTest(target=target):
                before = self.quantity(16_000_016)
                self.session.random = FixedRoll(29)
                self.act(game.ItemChangeAction.STRENGTH)
                self.assertEqual(self.item.strength_level, target)
                self.assertEqual(before - self.quantity(16_000_016), 180 + (target - 12) * 15)
                self.assertEqual(self.quantity(16_000_019), 100 - 4 * (target - 11))
                self.assertEqual(self.item.base_attr_value + self.item.strength_value, baseline * (target - 10))
                self.assertEqual(self.item.strength_info, [True] * target)
        self.assertEqual(self.quantity(15_028_002), 10)
        self.assertEqual(self.store.state.money, 1_000_000)

    def test_thirty_percent_failure_consumes_materials_without_downgrade_or_lucky_bonus(self):
        self.session.random = FixedRoll(30)
        strength_value = self.item.strength_value
        self.act(game.ItemChangeAction.STRENGTH, help_count=99)
        self.assertEqual((self.item.strength_level, self.item.strength_value), (11, strength_value))
        self.assertEqual((self.quantity(16_000_016), self.quantity(16_000_019)), (4820, 96))
        self.assertEqual(self.item.forge_additive_ratio, 35)

    def test_missing_either_material_does_not_charge_the_other(self):
        for slot, count in ((2, 179), (3, 3)):
            with self.subTest(slot=slot):
                self.store.state.inventory[2].quantity = 5000
                self.store.state.inventory[3].quantity = 100
                self.store.state.inventory[slot].quantity = count
                before = {k: v.quantity for k, v in self.store.state.inventory.items()}
                self.act(game.ItemChangeAction.STRENGTH)
                self.assertEqual({k: v.quantity for k, v in self.store.state.inventory.items()}, before)
                self.assertEqual(self.item.strength_level, 11)

    def test_secondary_materials_can_span_stacks_and_are_removed_at_zero(self):
        self.store.state.inventory[3].quantity = 2
        self.material(5, 16_000_019, 2)
        self.act(game.ItemChangeAction.STRENGTH)
        self.assertEqual(self.item.strength_level, 12)
        self.assertNotIn(3, self.store.state.inventory)
        self.assertNotIn(5, self.store.state.inventory)

    def test_normal_strength_cannot_skip_refinement_or_exceed_twenty(self):
        for level in (10, 20, 21):
            with self.subTest(level=level):
                self.item.strength_level = level
                self.act(game.ItemChangeAction.STRENGTH)
                self.assertEqual(self.item.strength_level, level)
        self.assertEqual(self.quantity(16_000_016), 5000)
        self.assertEqual(self.quantity(16_000_019), 100)

    def test_equipment_below_120_cannot_use_high_star_paths(self):
        lower = next(d for i in game.GAME_DATA_CATALOG.raw_item_sections["ZhuangBei"]
                     if (d := game.GAME_DATA_CATALOG.get_equipment_definition(int(i)))
                     and d.required_level == 100 and self.session._supports_standard_equipment_forge(d))
        self.item.item_id = lower.item_id
        self.act(game.ItemChangeAction.STRENGTH)
        self.assertEqual(self.item.strength_level, 11)
        self.item.strength_level = 20
        self.act(game.ItemChangeAction.FORGE_STRENGTH)
        self.assertEqual(self.item.strength_level, 20)
        self.assertEqual(self.quantity(15_028_002), 10)

    def test_original_ten_to_eleven_refinement_still_works(self):
        self.item.strength_level = 10
        self.session.random = FixedRoll(2)
        self.act(game.ItemChangeAction.FORGE_STRENGTH)
        self.assertEqual(self.item.strength_level, 11)
        self.assertEqual(self.item.strength_value, round(self.item.base_attr_value * 365 / 100))
        self.assertEqual(self.quantity(15_028_002), 9)

    def test_refinement_cannot_skip_intermediate_stars_or_accept_low_quality(self):
        for level in (11, 15, 19, 21):
            self.item.strength_level = level
            self.act(game.ItemChangeAction.FORGE_STRENGTH)
            self.assertEqual(self.item.strength_level, level)
        self.item.strength_level = 20
        self.item.aptitude = 3
        self.act(game.ItemChangeAction.FORGE_STRENGTH)
        self.assertEqual((self.item.strength_level, self.quantity(15_028_002)), (20, 10))

    def test_all_current_high_level_tiers_apply_same_base_multiplier_in_live_stats(self):
        for item_id in (1010071, 1010081, 1010091):
            definition = game.GAME_DATA_CATALOG.get_equipment_definition(item_id)
            self.item.item_id = item_id
            self.item.base_attr_value = definition.base_attr_value
            self.item.strength_level = 11
            self.item.strength_value = self.session._equipment_strength_value(self.item, definition)
            before = self.session._equipment_attribute_total(self.item, self.item.base_attr_type)
            baseline = self.item.base_attr_value + self.item.strength_value
            self.item.strength_level = 20
            self.item.strength_value = self.session._equipment_strength_value(self.item, definition)
            after = self.session._equipment_attribute_total(self.item, self.item.base_attr_type)
            self.assertEqual(after - before, baseline * 9)

    def test_refine_twenty_to_twenty_one_uses_one_hammer_and_retains_other_attributes(self):
        self.item.strength_level = 20
        baseline = self.item.base_attr_value + round(self.item.base_attr_value * 365 / 100)
        self.session.random = FixedRoll(2)
        self.act(game.ItemChangeAction.FORGE_STRENGTH)
        self.assertEqual(self.item.strength_level, 21)
        self.assertEqual(self.item.base_attr_value + self.item.strength_value, baseline * 11)
        self.assertEqual(self.quantity(15_028_002), 9)
        self.assertEqual(self.quantity(16_000_016), 5000)
        self.assertEqual(self.item.forge_additive_ratio, 35)
        self.assertEqual(self.item.plus_attributes[0][1], 13)
        self.assertEqual(self.item.inlays[0][4], 9)
        self.act(game.ItemChangeAction.FORGE_STRENGTH)
        self.assertEqual((self.item.strength_level, self.quantity(15_028_002)), (21, 9))
        self.store.flush_background_writes()
        reloaded = game.SinglePlayerStore(self.path).state.inventory[1]
        self.assertEqual((reloaded.strength_level, reloaded.strength_value), (21, self.item.strength_value))
        self.assertTrue(self.session._original_item_payload(reloaded))

    def test_refinement_failure_and_missing_hammer_preserve_twenty_stars(self):
        self.item.strength_level = 20
        self.session.random = FixedRoll(3)
        self.act(game.ItemChangeAction.FORGE_STRENGTH)
        self.assertEqual((self.item.strength_level, self.quantity(15_028_002)), (20, 9))
        del self.store.state.inventory[4]
        self.act(game.ItemChangeAction.FORGE_STRENGTH)
        self.assertEqual(self.item.strength_level, 20)

    def test_both_stage_up_routes_preserve_stars_refinement_and_gems(self):
        for quick in (False, True):
            for level in (11, 20, 21):
                with self.subTest(quick=quick, level=level):
                    self.item.item_id = self.definition.item_id
                    self.item.strength_level = level
                    self.item.strength_info = [True] * level
                    self.item.stageup120_percent = 0
                    self.item.base_attr_value = self.definition.base_attr_value
                    if quick:
                        self.material(6, 16_000_122, 8)
                        for _ in range(8):
                            self.session._forge_stage_up_120(self.item, self.definition, ["", "", "6"])
                    else:
                        self.session.random = FixedRoll(0)
                        self.act(game.ItemChangeAction.STAGE_UP)
                    upgraded = game.GAME_DATA_CATALOG.get_equipment_definition(self.item.item_id)
                    self.assertEqual(upgraded.required_level, 130)
                    self.assertEqual((self.item.strength_level, self.item.forge_additive_ratio), (level, 35))
                    self.assertEqual(self.item.strength_info, [True] * level)
                    self.assertEqual(self.item.inlays[0][4], 9)
                    baseline = upgraded.base_attr_value + round(upgraded.base_attr_value * 365 / 100)
                    self.assertEqual(self.item.base_attr_value + self.item.strength_value, baseline * (level - 10))


if __name__ == "__main__":
    unittest.main()
