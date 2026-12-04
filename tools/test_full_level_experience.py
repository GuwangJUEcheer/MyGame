"""A full pet or character gathers no more experience and is told nothing (a pet's ran past what the wire holds and broke the login)."""
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import fake_flash_server as game


class PetExperienceCapTests(unittest.TestCase):
    def test_a_full_pet_gathers_nothing_more(self):
        with tempfile.TemporaryDirectory() as folder:
            store = game.SinglePlayerStore(Path(folder) / 'player.json')
            connection, _ = socket.socketpair()
            session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=store)
            session.send_text = Mock()
            pet = game.PetState(unique_id=1, item_id=1, name='宠物')
            pet.level, pet.experience = game.PET_MAX_LEVEL, game.INT32_MAX - 5
            session._grant_pet_experience(pet, 1_000)
            self.assertEqual(pet.experience, game.INT32_MAX - 5)
            store.flush_background_writes()
            session._outbound_stop.set()
            session._outbound_queue.put(None)
            connection.close()


    def test_a_pet_never_outgrows_its_owner(self):
        with tempfile.TemporaryDirectory() as folder:
            store = game.SinglePlayerStore(Path(folder) / 'player.json')
            connection, _ = socket.socketpair()
            session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=store)
            session.send_text = Mock()
            session.character.level = 20
            pet = game.PetState(unique_id=1, item_id=1, name='宠物')
            pet.level, pet.experience = 18, 0
            session._grant_pet_experience(pet, 10_000_000)
            level_after_first_grant = pet.level
            session._grant_pet_experience(pet, 10_000_000)
            self.assertEqual((level_after_first_grant, pet.level), (20, 20))
            store.flush_background_writes()
            session._outbound_stop.set()
            session._outbound_queue.put(None)
            connection.close()


class FullCharacterTests(unittest.TestCase):
    def test_a_character_at_the_top_level_gets_no_experience_and_no_stat_update(self):
        with tempfile.TemporaryDirectory() as folder:
            store = game.SinglePlayerStore(Path(folder) / 'player.json')
            connection, _ = socket.socketpair()
            session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=store)
            session._send_stats = Mock()
            session.character.level, session.character.exp = game.MAX_CHARACTER_LEVEL, 7
            session._grant_experience(5_000)
            self.assertEqual((session.character.exp, session._send_stats.called), (7, False))
            store.flush_background_writes()
            session._outbound_stop.set()
            session._outbound_queue.put(None)
            connection.close()


if __name__ == '__main__':
    unittest.main()
