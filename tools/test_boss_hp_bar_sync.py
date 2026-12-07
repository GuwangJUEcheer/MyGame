"""The Boss's life bar follows the server's life, not the client's own copy of it."""
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

WORLD_BOSS = 2_100_003


def hit_result(session, hp, max_hp, template=WORLD_BOSS):
    monster = game.MonsterState(template_id=template, max_hp=max_hp, hp=hp, object_id=77)
    return game.PlayerHitResult(monster, 1, False)


class BossHpBarTests(unittest.TestCase):
    def percents(self, hp, max_hp, template=WORLD_BOSS):
        session = rewards.session(1)
        session._sync_boss_hp_bars([hit_result(session, hp, max_hp, template)])
        return [m for m in session.messages if str(m).startswith(f"{int(game.ServerOpcode.SHOW_MONSTER_HP)}:")]

    def test_a_hit_boss_reports_the_servers_percentage(self):
        self.assertEqual(self.percents(30_000, 100_000), [f"{int(game.ServerOpcode.SHOW_MONSTER_HP)}:77:30"])

    def test_a_living_boss_never_reads_empty(self):
        self.assertEqual(self.percents(1, 10 ** 12), [f"{int(game.ServerOpcode.SHOW_MONSTER_HP)}:77:1"])

    def test_a_dead_boss_sends_nothing(self):
        self.assertEqual(self.percents(0, 100_000), [])

    def test_an_ordinary_monster_sends_nothing(self):
        self.assertEqual(self.percents(30_000, 100_000, template=1_000_049), [])


if __name__ == "__main__":
    unittest.main()
