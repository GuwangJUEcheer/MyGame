"""A pet's potential turns into character stats in a straight line, 暴击 included."""
import unittest

import fake_flash_server as game

Session = game.FakeFlashSession
BONUSES = (Session._pet_attack_bonus, Session._pet_defence_bonus, Session._pet_critical_bonus,
           Session._pet_hp_bonus, Session._pet_mp_bonus)
FREE = Session.PET_FREE_POTENTIAL


class PetPotentialLinearTests(unittest.TestCase):
    def test_twice_the_potential_gives_twice_the_bonus(self):
        for bonus in BONUSES:
            self.assertAlmostEqual(bonus(FREE, 180), 2 * bonus(FREE // 2, 180), delta=1, msg=bonus.__name__)

    def test_every_bonus_keeps_growing_past_the_free_potential(self):
        for bonus in BONUSES:
            self.assertGreater(bonus(FREE * 2, 180), bonus(FREE, 180), bonus.__name__)


if __name__ == "__main__":
    unittest.main()
