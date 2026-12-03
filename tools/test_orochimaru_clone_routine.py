"""The 大蛇丸分身 walks 10 seconds, stands 3 seconds, ignores players, and only teleports straight up or down."""
import unittest

import fake_flash_server as game


def platform(foothold_id, left, right, y):
    return type("Floor", (), {"foothold_id": foothold_id, "left": left, "right": right, "y_at": lambda self, x: y})()


class Recorder:
    """A session stand-in that records what the clone is told to do."""

    def __init__(self):
        self.events = []
        self.random = game.random.Random(1)
        self.current_map = type("Map", (), {"footholds": {}})()
        self.MONSTER_MOVE_INTERVAL_SECONDS = 0.5

    OROCHIMARU_WALK_SECONDS = game.FakeFlashSession.OROCHIMARU_WALK_SECONDS
    OROCHIMARU_PAUSE_SECONDS = game.FakeFlashSession.OROCHIMARU_PAUSE_SECONDS
    OROCHIMARU_HOP_CHANCE = 0.0
    OROCHIMARU_HOP_MIN_HEIGHT = game.FakeFlashSession.OROCHIMARU_HOP_MIN_HEIGHT
    OROCHIMARU_HOP_MAX_HEIGHT = game.FakeFlashSession.OROCHIMARU_HOP_MAX_HEIGHT
    _monster_safe_walk_bounds = lambda self, floor: (floor.left, floor.right)  # noqa: E731
    _consume_monster_move_step = lambda self, monster: 40  # noqa: E731
    _broadcast_server_monster_stop = lambda self, monster, now: self.events.append(("stop", None))  # noqa: E731
    _broadcast_server_monster_move = lambda self, monster, x, y, ms, now: self.events.append(("move", x))  # noqa: E731
    _broadcast_server_monster_teleport = lambda self, monster, x, y, foothold, now: self.events.append(("teleport", (x, y, foothold)))  # noqa: E731
    _tick = game.FakeFlashSession._tick_orochimaru_clone_routine
    _hop = game.FakeFlashSession._hop_orochimaru_clone


class OrochimaruCloneRoutineTests(unittest.TestCase):
    def setUp(self):
        self.session = Recorder()
        self.floor = platform(1, 0, 2000, 100)
        self.clone = game.MonsterState(object_id=1, template_id=game.OROCHIMARU_CLONE_TEMPLATE_ID, x=1000, y=100, foothold=1)

    def tick(self, now, x=1000):
        self.session.events.clear()
        self.session._tick(self.clone, self.floor, x, 100, now)
        return self.session.events

    def test_walks_for_ten_seconds_then_stands_for_three(self):
        self.assertEqual(self.tick(0.0)[0][0], "move")
        self.assertEqual(self.tick(9.9, x=1200)[0][0], "move")
        self.assertEqual(self.tick(10.0), [("stop", None)])
        self.assertEqual(self.tick(12.9), [("stop", None)])
        self.assertEqual(self.tick(13.0)[0][0], "move")

    def test_turns_round_at_the_edge_instead_of_teleporting_sideways(self):
        self.clone.facing_right = True
        events = self.tick(0.0, x=1990)
        self.assertEqual(events, [("move", 2000)])
        self.assertFalse(self.clone.facing_right)

    def test_hop_keeps_x_and_lands_on_a_platform_above_or_below(self):
        self.session.current_map.footholds = {1: self.floor, 2: platform(2, 500, 1500, -200), 3: platform(3, 1800, 1900, -200), 4: platform(4, 0, 2000, 130)}
        self.assertTrue(self.session._hop(self.clone, 1000, 100, 0.0))
        self.assertEqual(self.session.events, [("teleport", (1000, -200, 2))])

    def test_hop_is_refused_when_no_platform_is_above_or_below(self):
        self.session.current_map.footholds = {1: self.floor, 3: platform(3, 1800, 1900, -200)}
        self.assertFalse(self.session._hop(self.clone, 1000, 100, 0.0))


if __name__ == "__main__":
    unittest.main()
