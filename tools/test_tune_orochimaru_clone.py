"""The 大蛇丸分身: 100 life after the boss cut, and five of each card."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import tune_orochimaru_clone as tune  # noqa: E402

import fake_flash_server as game  # noqa: E402

CLONES = (2_200_001, 2_200_055)


def project(count: int = 1) -> dict:
    row = {'itemId': 12_100_000, 'count': count, 'prob10000': 960, 'source': tune.SOURCE_BEFORE}
    return {'overrides': {'balance_rules': {'monster_drops': {'dropOverrides': {clone: [dict(row)] for clone in tune.CLONES}}},
                          'monster_templates': {clone: {'info': {'maxHP': 80}} for clone in tune.CLONES}}}


class ScriptTests(unittest.TestCase):
    def test_the_authored_life_is_cut_by_the_boss_rule_to_one_hundred(self):
        self.assertEqual(tune.authored_life() * game.BOSS_STAT_PERCENT // 100, 100)

    def test_a_second_run_does_not_multiply_the_cards_again(self):
        data = project()
        tune.multiply_cards(data)
        self.assertEqual((tune.multiply_cards(data), data['overrides']['balance_rules']['monster_drops']['dropOverrides']['2200001'][0]['count']), (0, 5))


class LiveDataTests(unittest.TestCase):
    def test_the_clones_stand_at_one_hundred_life(self):
        self.assertEqual([game.GAME_DATA_CATALOG.get_monster_definition(clone).max_hp for clone in CLONES], [100, 100])

    def test_every_card_row_of_the_clones_gives_five(self):
        for clone in CLONES:
            rows = game.GAME_DATA_CATALOG._balance_monster_drops()['dropOverrides'][str(clone)]
            self.assertEqual({row['count'] for row in rows if tune.FIRST_CARD <= row['itemId'] <= tune.LAST_CARD}, {5})


if __name__ == '__main__':
    unittest.main()
