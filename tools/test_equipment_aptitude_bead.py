"""重生灵珠 in the 装备打造 window raises an equipment's aptitude one tier (ITEM_CHANGE action 4: slot, lucky-charm count)."""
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


class FixedRoll(random.Random):
    """The forge's percent roll is fixed; every other random draw (the new plus attributes) stays random."""

    def __init__(self, value):
        super().__init__(0)
        self.value = value

    def randrange(self, start, stop=None, step=1):
        return self.value if stop is None else super().randrange(start, stop, step)


class AptitudeBeadTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="aptitude-bead-")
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

    def test_success_raises_one_tier_and_pays_the_tier_cost_once(self):
        self.reborn()
        self.assertEqual((self.item.aptitude, self.beads(), self.store.state.money),
                         (BLUE, 10 - GREEN_COST_BEADS, 100_000 - GREEN_COST_GOLD))

    def test_failure_keeps_the_tier_but_still_costs_the_beads(self):
        self.session.random = FixedRoll(99)
        self.reborn()
        self.assertEqual((self.item.aptitude, self.beads()), (GREEN, 10 - GREEN_COST_BEADS))

    def test_too_few_beads_changes_and_costs_nothing(self):
        self.store.state.inventory[2].quantity = GREEN_COST_BEADS - 1
        self.reborn()
        self.assertEqual((self.item.aptitude, self.beads(), self.store.state.money), (GREEN, GREEN_COST_BEADS - 1, 100_000))

    def test_lucky_charms_are_consumed_with_the_request(self):
        self.reborn(help_count=3)
        self.assertEqual(self.session._inventory_item_quantity(LUCKY_CHARM), 7)

    def test_orange_gear_is_left_alone(self):
        self.item.aptitude = ORANGE
        self.reborn()
        self.assertEqual((self.item.aptitude, self.beads()), (ORANGE, 10))


if __name__ == "__main__":
    unittest.main()
