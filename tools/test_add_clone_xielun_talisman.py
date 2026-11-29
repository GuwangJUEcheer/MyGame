"""The 大蛇丸分身 drop 99 写轮眼灵符, every time and not bound."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_clone_xielun_talisman as patch  # noqa: E402

import fake_flash_server as game  # noqa: E402

TALISMAN_ID = 16_000_037


def project() -> dict:
    return {'overrides': {'balance_rules': {'monster_drops': {'dropOverrides': {clone: [] for clone in patch.CLONES}}}}}


class ScriptTests(unittest.TestCase):
    def test_a_second_run_does_not_add_the_row_again(self):
        data = project()
        patch.add_talisman(data)
        self.assertEqual((patch.add_talisman(data), len(data['overrides']['balance_rules']['monster_drops']['dropOverrides']['2200001'])), (0, 1))


class LiveDataTests(unittest.TestCase):
    def test_both_clones_drop_ninety_nine_unbound_talismans_every_time(self):
        for clone in patch.CLONES:
            rows = game.GAME_DATA_CATALOG._balance_monster_drops()['dropOverrides'][clone]
            talismans = [row for row in rows if row['itemId'] == TALISMAN_ID]
            self.assertEqual([(row['count'], row['prob10000'], row['bind']) for row in talismans], [(99, 10_000, False)], clone)

    def test_the_item_is_the_xielun_talisman(self):
        self.assertEqual(game.GAME_DATA_CATALOG.get_item_definition(TALISMAN_ID).name, '写轮眼灵符')


if __name__ == '__main__':
    unittest.main()
