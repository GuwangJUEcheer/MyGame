"""通灵潜力符: past the free potential every bonus keeps growing, 暴击 included."""
import unittest

import fake_flash_server as game

Session = game.FakeFlashSession
BONUSES = (Session._pet_attack_bonus, Session._pet_defence_bonus, Session._pet_critical_bonus,
           Session._pet_hp_bonus, Session._pet_mp_bonus)


class PetPotentialTailTests(unittest.TestCase):
    def test_every_bonus_still_grows_past_the_free_potential(self):
        free = Session.PET_FREE_POTENTIAL
        for bonus in BONUSES:
            self.assertGreater(bonus(free + 2_000, 180), bonus(free, 180), bonus.__name__)


if __name__ == "__main__":
    unittest.main()
