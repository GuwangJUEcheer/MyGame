"""真八门 (list 5): same layout as 仙八门 (list 4), 20x the attack/defence/life/chakra, 100,000 真气 a point, 100 八门神符 to break through."""
import os
import socket
import tempfile
import unittest
from pathlib import Path

_environment = tempfile.TemporaryDirectory(prefix="true-gates-import-")
os.environ["NARUTO_MULTIPLAYER_ROOT"] = str(Path(_environment.name) / "accounts")
os.environ["NARUTO_SAVE_PATH"] = str(Path(_environment.name) / "default.json")

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
TALISMAN = game.EIGHT_GATES_TALISMAN_ID


def points(list_id):
    return [(gate_id, point_id, point) for gate_id, gate in CATALOG.get_mai_list(list_id)["mai"].items() for point_id, point in gate["pts"].items()]


class TrueEightGatesTests(unittest.TestCase):
    def session_with_every_point_of_list_four_open(self, talismans):
        temp = tempfile.TemporaryDirectory(prefix="true-gates-")
        self.addCleanup(temp.cleanup)
        conn = socket.socket()
        conn.bind(("127.0.0.1", 0))
        self.addCleanup(conn.close)
        store = game.SinglePlayerStore(Path(temp.name) / "player.json")
        self.addCleanup(store.flush_background_writes)
        session = game.FakeFlashSession(conn, ("127.0.0.1", 0), "127.0.0.1", store=store)
        session.wire_mode = "original"
        session.send_text = lambda text: None
        session.send_original_packet = lambda opcode, body: None
        store.state.inventory.clear()
        store.state.inventory[1] = game.InventoryItem(slot=1, item_id=TALISMAN, quantity=talismans)
        session.character.zq = 1_000_000
        store.state.progression.stages["八门"] = 4
        for gate_id, gate in CATALOG.get_mai_list(4)["mai"].items():
            store.state.progression.stage_progress[f"八门:4:{gate_id}"] = len(gate["pts"])
        return session, store

    def test_breaking_through_from_the_immortal_gates_takes_a_hundred_talismans(self):
        session, store = self.session_with_every_point_of_list_four_open(talismans=100)
        session._level_up_mai()
        self.assertEqual((store.state.progression.stages["八门"], session._inventory_item_quantity(TALISMAN)), (5, 0))

    def test_ninety_nine_talismans_are_not_enough(self):
        session, store = self.session_with_every_point_of_list_four_open(talismans=99)
        session._level_up_mai()
        self.assertEqual((store.state.progression.stages["八门"], session._inventory_item_quantity(TALISMAN)), (4, 99))

    def test_the_list_follows_the_immortal_gates_with_the_same_layout(self):
        before, after = points(4), points(5)
        self.assertEqual((CATALOG.mai_max_list_id(), CATALOG.get_mai_list(5)["name"]), (5, "真八门"))
        self.assertEqual([(g, p, v["name"], v["attr"], v["prob"]) for g, p, v in before], [(g, p, v["name"], v["attr"], v["prob"]) for g, p, v in after])

    def test_attack_defence_life_and_chakra_are_twenty_times_and_critical_evasion_are_kept(self):
        for (_, _, old), (_, _, new) in zip(points(4), points(5)):
            expected = old["value"] * 20 if old["attr"] in ("atk", "def", "maxhp", "maxmp") else old["value"]
            self.assertEqual(new["value"], expected)

    def test_every_point_costs_a_hundred_thousand_and_the_breakthrough_a_hundred_talismans(self):
        self.assertEqual({v["zq"] for _, _, v in points(5)}, {100_000})
        self.assertEqual(CATALOG.get_mai_levelup(5)["item"], {"id": TALISMAN, "count": 100})


if __name__ == "__main__":
    unittest.main()
