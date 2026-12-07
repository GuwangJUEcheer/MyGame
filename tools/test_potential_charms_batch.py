"""全部使用 通灵潜力符: one step adds every charm that fits under the pet's cap, and the rest stay in the bag."""
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import fake_flash_server as game

BIG_CHARM = 15_023_001
SLOT = 5


class PotentialCharmsBatchTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        for name in ('_send_stats', 'send_text', '_send_system_chat', '_send_character_notice', '_send_all_stats',
                     '_send_inventory_update', '_send_inventory_clear', '_advance_original_quests', '_refresh_all_original_quests'):
            setattr(self.session, name, Mock())
        self.pet = game.PetState(unique_id=1, item_id=308, position=int(game.PetPosition.ATTACHED))   # a stage-8 pet: 1000 big charms
        self.store.state.pets[1] = self.pet
        self.store.state.inventory[SLOT] = game.InventoryItem(item_id=BIG_CHARM, quantity=1_500, slot=SLOT)
        self.definition = game.GAME_DATA_CATALOG.get_item_definition(BIG_CHARM)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def use_all(self):
        self.session._use_potential_charms(SLOT, self.definition, {'potent': 'atk'}, 1_500)

    def test_a_stack_over_the_cap_is_used_up_to_the_cap_in_one_step(self):
        before = self.pet.potential_real_atk
        self.use_all()
        self.assertEqual((self.pet.potential_real_atk - before, self.store.state.inventory[SLOT].quantity), (10_000, 500))

    def test_a_pet_at_its_cap_keeps_the_stack(self):
        self.pet.potential_talisman_points = game.potential_talisman_cap_points(8, 0)
        self.use_all()
        self.assertEqual(self.store.state.inventory[SLOT].quantity, 1_500)

    def test_unlocking_with_yuanbao_costs_ten_thousand_and_raises_the_cap(self):
        self.session.handle_cash_money = Mock()
        self.store.state.cash_money = 12_000
        self.session._buy_potential_expansion()
        self.assertEqual((self.store.state.cash_money, self.pet.potential_expansions), (2_000, 1))

    def test_unlocking_without_enough_yuanbao_changes_nothing(self):
        self.session._send_native_server_message = Mock()
        self.store.state.cash_money = 9_999
        self.session._buy_potential_expansion()
        self.assertEqual((self.store.state.cash_money, self.pet.potential_expansions), (9_999, 0))


if __name__ == '__main__':
    unittest.main()
