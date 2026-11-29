"""Leaderboards: 八门 counts opened acupoints, and the 木叶精英 arena bots never appear."""
from pathlib import Path
from types import SimpleNamespace
import tempfile
import unittest

import fake_flash_server as game
from multiplayer_backend import AccountService


class RankingBotsAndMaiTests(unittest.TestCase):
    def test_the_mai_ranking_value_is_the_number_of_opened_acupoints(self):
        progression = SimpleNamespace(stage_progress={'八门:1:1': 3, '八门:1:2': 2, '结印': 9, '八门:2:1': 0})
        self.assertEqual(game.opened_mai_count(progression), 5)

    def test_arena_bots_are_left_out_of_the_ranking_characters(self):
        with tempfile.TemporaryDirectory() as root:
            root = Path(root)
            accounts = AccountService(root / 'accounts.json', root / 'characters', root / 'absent.json')
            for username, name in (('arena015725', '木叶精英01'), ('realplayer', '真人')):
                account = accounts.account_by_id(accounts.register(username, 'test-only-password')['id'])
                accounts.create_character(account, name)
            names = {summary['name'] for _, summary in accounts.ranking_characters()}
        self.assertEqual(names, {'真人'})


if __name__ == '__main__':
    unittest.main()
