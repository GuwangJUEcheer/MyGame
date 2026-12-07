"""The client's local monster life is a Number: a boss with more than 2**31 life is not taken for dead."""
import unittest
from pathlib import Path

import patch_client_monster_hp_number as patch

SWF = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"


class MonsterHpNumberPatchTests(unittest.TestCase):
    def test_the_installed_client_declares_both_as_number(self):
        self.assertEqual(patch.verify(SWF.read_bytes()), "Monster.clientCombatHp: Number, Monster.clientCombatMaxHp returns Number, MobInfo.maxHP: Number")

    def test_patching_again_changes_nothing(self):
        data = SWF.read_bytes()
        self.assertEqual(patch.patch_swf(data), data)

    def test_the_backup_of_the_original_still_has_int(self):
        backup = SWF.with_name("MainLib.before-monster-hp-number.swf.bak")
        if backup.exists():
            self.assertEqual(patch.verify(backup.read_bytes()), "Monster.clientCombatHp: int, Monster.clientCombatMaxHp returns int, MobInfo.maxHP: int")
            self.assertNotEqual(patch.patch_swf(backup.read_bytes()), backup.read_bytes())


if __name__ == "__main__":
    unittest.main()
