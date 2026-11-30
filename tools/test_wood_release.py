"""木遁 of the 宇智波斑 bosses: 木龙 drains 10% of the chakra and holds, 木人之术 raises one 木人 at a time."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
MADARA_BOSSES = (2_100_135, 2_100_122, 5_400_099, 5_400_098)


class WoodReleaseTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='wood-release-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.send_text = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def test_the_two_skills_and_the_golem_are_in_the_game(self):
        golem = CATALOG.get_monster_definition(game.WOOD_GOLEM_ID)
        self.assertEqual((CATALOG.skill_names.get(9476), CATALOG.skill_names.get(9477), golem.name, golem.boss, golem.max_hp),
                         ('木遁·木龙', '木遁·木人之术', '【木遁】木人', False, 30_000_000))

    def test_every_madara_boss_has_both_skills(self):
        self.assertEqual([{9476, 9477} <= {attack.skill_id for attack in CATALOG.get_monster_definition(boss).attacks}
                          for boss in MADARA_BOSSES], [True] * 4)

    def test_the_golem_drains_twenty_percent_of_attack_defence_and_chakra(self):
        golem_skills = {attack.skill_id for attack in CATALOG.get_monster_definition(game.WOOD_GOLEM_ID).attacks}
        drains = [(CATALOG.get_skill_definition(skill).effect_type, CATALOG.get_skill_definition(skill).effect_value(1))
                  for skill in (9479, 9480, 9481)]
        self.assertEqual(({9479, 9480, 9481} <= golem_skills, drains),
                         (True, [('lose_eq_atk', 20.0), ('lose_eq_def', 20.0), ('suck_mp', 20.0)]))

    def test_the_dragon_is_a_drain_of_ten_percent_held_for_three_seconds(self):
        dragon = CATALOG.get_skill_definition(9476)
        self.assertEqual((dragon.effect_type, dragon.effect_value(1), dragon.effect_duration_ms(1)), ('suck_mp', 10.0, 3_000))

    def test_the_dragon_takes_ten_percent_of_the_chakra_and_stuns(self):
        self.session._apply_timed_skill_buff = Mock()
        maximum = self.session._current_max_mp()
        self.session.character.mp = maximum
        self.session._drain_chakra_and_hold(CATALOG.get_skill_definition(9476), 1, SimpleNamespace(object_id=7))
        call = self.session._apply_timed_skill_buff.call_args.kwargs
        self.assertEqual((self.session.character.mp, call['effect_type'], call['duration_ms']), (maximum - round(maximum * 0.10), 'stun', 3_000))

    def test_no_more_than_one_golem_stands_at_once(self):
        self.session._spawn_second_phase_body = Mock()
        self.session._broadcast_scrolling_announcement = Mock()
        self.session.monsters = {}
        caster = SimpleNamespace(object_id=1)
        for _ in range(3):
            self.session._raise_wood_golem(caster)
            if self.session._spawn_second_phase_body.call_count > len(self.session.monsters):
                self.session.monsters[len(self.session.monsters) + 10] = SimpleNamespace(template_id=game.WOOD_GOLEM_ID, hp=1)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 1)


if __name__ == '__main__':
    unittest.main()
