"""The 大蛇丸分身 is a Boss row that runs from players: it must face the way it runs, not turn to the player."""
import unittest

import fake_flash_server as game


class OrochimaruCloneFacingTests(unittest.TestCase):
    def test_clone_keeps_the_facing_of_its_run(self):
        clone = game.MonsterState(template_id=game.OROCHIMARU_CLONE_TEMPLATE_ID, x=500)
        self.assertFalse(game.FakeFlashSession._faces_its_target(clone))

    def test_other_bosses_still_face_their_target(self):
        boss = game.MonsterState(template_id=5200017, x=500)
        self.assertTrue(game.FakeFlashSession._faces_its_target(boss))


if __name__ == "__main__":
    unittest.main()
