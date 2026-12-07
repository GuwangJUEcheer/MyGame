"""重生灵珠 in the 装备打造 window resets the extra attributes of an equipment, its quality stays (ITEM_CHANGE action 4: slot, lucky-charm count)."""
from pathlib import Path
import os
import random
import socket
import tempfile
import unittest

_environment = tempfile.TemporaryDirectory(prefix="aptitude-bead-import-")
os.environ["NARUTO_MULTIPLAYER_ROOT"] = str(Path(_environment.name) / "accounts")
os.environ["NARUTO_SAVE_PATH"] = str(Path(_environment.name) / "default.json")

import fake_flash_server as game

REBIRTH_BEAD, LUCKY_CHARM = 16_000_018, 16_000_015
GREEN, BLUE, ORANGE = 2, 3, 5
GREEN_COST_BEADS, GREEN_COST_GOLD = 2, 5_000        # EquipSystem.changeAptitude.apt2
PURPLE_COST_BEADS, PURPLE_COST_GOLD = 4, 10_000     # apt4, which orange also pays


class FixedRoll(random.Random):
    """The forge's percent roll is fixed; every other random draw (the new plus attributes) is seeded."""

    def __init__(self, value, seed=0):
        super().__init__(seed)
        self.value = value

    def randrange(self, start, stop=None, step=1):
        return self.value if stop is None else super().randrange(start, stop, step)


class ResetBeadTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="reset-bead-")
        self.conn = socket.socket()
        self.conn.bind(("127.0.0.1", 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / "player.json")
        self.session = game.FakeFlashSession(self.conn, ("127.0.0.1", 0), "127.0.0.1", store=self.store)
        self.session.wire_mode = "original"
        self.session.send_text = lambda text: None
        self.session.send_original_packet = lambda opcode, body: None
        self.session.random = FixedRoll(0)
        self.store.state.inventory.clear()
        self.store.state.money = 100_000
        definition = game.GAME_DATA_CATALOG.get_equipment_definition(1010071)
        self.item = game.InventoryItem(slot=1, item_id=definition.item_id, aptitude=GREEN,
                                       base_attr_type=definition.base_attr_type, base_attr_value=definition.base_attr_value)
        self.item.plus_attributes = [[4, 1], [6, 1]]
        self.store.state.inventory[1] = self.item
        self.store.state.inventory[2] = game.InventoryItem(slot=2, item_id=REBIRTH_BEAD, quantity=10)
        self.store.state.inventory[3] = game.InventoryItem(slot=3, item_id=LUCKY_CHARM, quantity=10)

    def tearDown(self):
        self.store.flush_background_writes()
        self.conn.close()
        self.temp.cleanup()

    def reborn(self, help_count=0):
        self.session.handle_item_change(f"{int(game.ClientOpcode.ITEM_CHANGE)}:{int(game.ItemChangeAction.CHANGE_APTITUDE)}:1:{help_count}")

    def beads(self):
        return self.session._inventory_item_quantity(REBIRTH_BEAD)

    def test_success_rerolls_the_extra_attributes_keeps_the_quality_and_pays_the_cost_once(self):
        before = [list(line) for line in self.item.plus_attributes]
        self.session.random = FixedRoll(0, 7)
        self.reborn()
        self.assertEqual((self.item.aptitude, self.item.plus_attributes != before, self.beads(), self.store.state.money),
                         (GREEN, True, 10 - GREEN_COST_BEADS, 100_000 - GREEN_COST_GOLD))

    def test_the_new_lines_have_the_count_of_the_quality_and_unique_kinds(self):
        self.reborn()
        kinds = [kind for kind, _ in self.item.plus_attributes]
        self.assertEqual((1 <= len(kinds) <= 6, len(set(kinds)) == len(kinds)), (True, True))

    def test_failure_keeps_every_line_but_still_costs_the_beads(self):
        before = [list(line) for line in self.item.plus_attributes]
        self.session.random = FixedRoll(99)
        self.reborn()
        self.assertEqual((self.item.plus_attributes, self.beads()), (before, 10 - GREEN_COST_BEADS))

    def test_too_few_beads_changes_and_costs_nothing(self):
        before = [list(line) for line in self.item.plus_attributes]
        self.store.state.inventory[2].quantity = GREEN_COST_BEADS - 1
        self.reborn()
        self.assertEqual((self.item.plus_attributes, self.beads(), self.store.state.money), (before, GREEN_COST_BEADS - 1, 100_000))

    def test_lucky_charms_are_consumed_with_the_request(self):
        self.reborn(help_count=3)
        self.assertEqual(self.session._inventory_item_quantity(LUCKY_CHARM), 7)

    def test_orange_gear_is_reset_at_the_purple_price_and_stays_orange(self):
        self.item.aptitude = ORANGE
        self.reborn()
        self.assertEqual((self.item.aptitude, self.beads(), self.store.state.money), (ORANGE, 10 - PURPLE_COST_BEADS, 100_000 - PURPLE_COST_GOLD))

    def test_more_lucky_charms_give_better_sizes_on_average(self):
        def average(help_count):
            total = 0
            for seed in range(200):
                self.session.random = FixedRoll(0, seed)
                self.item.plus_attributes = self.session._reroll_plus_attributes(self.item, game.GAME_DATA_CATALOG.get_equipment_definition(1010071), help_count)
                total += sum(value for _, value in self.item.plus_attributes)
            return total
        self.assertGreater(average(9), average(0))


if __name__ == "__main__":
    unittest.main()
