"""The 忍术 window's 一键升级: a skill id with the flag added is raised as far as the character's level, coins and essence allow."""
from pathlib import Path
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

SKILL = 3_001_001                       # 雷遁·雷切, a job-300 skill
UPGRADE = int(game.SkillChangeAction.UPGRADE)


class UpgradeToLimitTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        for name in ('send_text', '_send_stats', '_send_all_stats', '_send_system_chat', '_send_skill_update'):
            setattr(session, name, Mock())
        session.character.job = 300
        session.character.level = 40
        session.character.zq = 10 ** 9
        self.store.state.money = 10 ** 12
        self.store.state.skills[SKILL] = game.SkillState(skill_id=SKILL, level=10, master_level=0)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def request(self, skill_id):
        self.session.handle_skill_change(f'{int(game.ClientOpcode.SKILL_CHANGE)}:{UPGRADE}:{skill_id}')

    def level(self):
        return self.store.state.skills[SKILL].level

    def test_a_plain_request_raises_one_level(self):
        self.request(SKILL)
        self.assertEqual(self.level(), 11)

    def test_the_flagged_request_raises_up_to_the_characters_level(self):
        self.request(SKILL + game.UPGRADE_TO_LIMIT_FLAG)
        self.assertEqual(self.level(), 40)

    def test_it_stops_when_the_coins_run_out_and_takes_only_what_the_levels_cost(self):
        coins = game.GAME_DATA_CATALOG.get_skill_definition(SKILL).upgrade_requirements(11)[0]
        self.store.state.money = coins
        self.request(SKILL + game.UPGRADE_TO_LIMIT_FLAG)
        self.assertEqual((self.level(), self.store.state.money), (11, 0))

    def test_a_refusal_is_shown_once_for_a_burst_of_skills(self):
        self.session.character.zq = 0
        for _ in range(3):
            self.request(SKILL + game.UPGRADE_TO_LIMIT_FLAG)
        self.assertEqual(self.session._send_system_chat.call_count, 1)


if __name__ == '__main__':
    unittest.main()
