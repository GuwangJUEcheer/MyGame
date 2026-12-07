import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import fake_flash_server as server
from set_new_jutsu_cooldown import COOLDOWN_SECONDS, NEW_JUTSU_IDS


class NewJutsuCooldownTests(unittest.TestCase):
    def test_every_added_jutsu_cools_down_in_half_a_second(self):
        cooldowns = {server.GAME_DATA_CATALOG.get_skill_definition(i).cooldown_base for i in NEW_JUTSU_IDS}
        self.assertEqual(cooldowns, {COOLDOWN_SECONDS})
