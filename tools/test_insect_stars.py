"""昆虫 go up to 25 stars; stars 20-25 add 0.4 ... 0.9 of what star 19 added, and everything below is as before."""
import socket
import tempfile
import unittest
from pathlib import Path

import fake_flash_server as game

WORM, CICADA = 1_310_006, 1_310_001            # 寄坏虫 (attack 32), 蝉 (生命 137)


class InsectStarsTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def strength_value(self, item_id, star):
        item = game.InventoryItem(item_id=item_id, quantity=1, slot=5)
        self.session._apply_kun_chong_profile(item, 4, star)
        return item.strength_level, item.strength_value

    def test_star_19_is_as_before(self):
        self.assertEqual(self.strength_value(WORM, 19), (19, 2880))

    def test_star_25_is_reachable_and_adds_168_times_the_base(self):
        self.assertEqual(self.strength_value(WORM, 25), (25, 5376))

    def test_each_star_after_19_adds_a_growing_share_of_star_19s_gain(self):
        gains = [self.strength_value(CICADA, star)[1] - self.strength_value(CICADA, star - 1)[1] for star in range(20, 26)]
        star_19_gain = self.strength_value(CICADA, 19)[1] - self.strength_value(CICADA, 18)[1]
        self.assertEqual(gains, [round(star_19_gain * share) for share in (0.4, 0.5, 0.6, 0.7, 0.8, 0.9)])

    def test_wear_button_puts_the_insect_into_the_first_free_insect_slot(self):
        self.session.send_text = lambda text: None
        self.session.character.level = 180
        self.store.state.inventory[5] = game.InventoryItem(item_id=WORM, quantity=1, slot=5)
        self.store.state.inventory[6] = game.InventoryItem(item_id=CICADA, quantity=1, slot=6)
        self.session.handle_item_move(f"{game.op(game.ClientOpcode.ITEM_MOVE)}:0:5:-205")
        self.session.handle_item_move(f"{game.op(game.ClientOpcode.ITEM_MOVE)}:0:6:-205")
        self.assertEqual({slot: item.item_id for slot, item in self.store.state.inventory.items()}, {-200: WORM, -201: CICADA})

    def test_renewing_strength_values_leaves_an_insects_own_star_bonus_alone(self):
        item = game.InventoryItem(item_id=WORM, quantity=1, slot=5)
        self.session._apply_kun_chong_profile(item, 4, 19)
        self.assertFalse(self.session._renew_strength_value(item))
        self.assertEqual(item.strength_value, 2880)

    def test_renewing_repairs_an_insect_that_carries_the_gear_tables_bonus(self):
        item = game.InventoryItem(item_id=WORM, quantity=1, slot=5)
        self.session._apply_kun_chong_profile(item, 4, 19)
        item.strength_value = 20
        self.assertTrue(self.session._renew_strength_value(item))
        self.assertEqual(item.strength_value, 2880)


if __name__ == "__main__":
    unittest.main()
