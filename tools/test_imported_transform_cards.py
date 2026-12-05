"""The 变身卡 imported from the 嗯哼 package are real cards with models, and public world Bosses above level 100 drop them, more often the higher they are."""
from pathlib import Path
import random
import unittest
from unittest.mock import Mock

import fake_flash_server as game
import imported_transform_cards as imported
from test_boss_lifecycle import combat_session

CATALOG = game.GAME_DATA_CATALOG
CHAR_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/swf/Char"
LEVEL_110_BOSS, LEVEL_100_BOSS = 2_100_022, 2_100_009        # 雷影, 佩恩六道


def cards_dropped_by_one_kill(template_id, seed, chance):
    result = combat_session()
    result.random = random.Random(seed)
    result._send_drop = Mock()
    monster = game.MonsterState(object_id=2001, template_id=template_id, max_hp=100, hp=0, base_max_hp=100)
    result._roll_imported_transform_card(monster, chance, [])
    return [drop.item_id for drop in result.drops.values()]


class ImportedCardsTests(unittest.TestCase):
    def test_every_imported_card_is_a_listed_transform_card_with_its_model_file(self):
        missing = [card for card in imported.ENHENG_TRANSFORM_CARD_IDS
                   if card not in CATALOG.transform_card_ids
                   or not (CHAR_DIR / f"Char_{CATALOG.get_equipment_definition(card).face}.swf").exists()]
        self.assertEqual(missing, [])

    def test_the_chance_rises_from_ten_to_fifty_percent_between_level_100_and_180(self):
        levels = (100, 110, 140, 180, 200)
        self.assertEqual([imported.drop_per_10k(level) for level in levels], [0, 1_500, 3_000, 5_000, 5_000])

    def test_a_level_110_world_boss_drops_a_card_about_fifteen_percent_of_the_time(self):
        dropped = sum(bool(cards_dropped_by_one_kill(LEVEL_110_BOSS, seed, imported.drop_per_10k(110))) for seed in range(600))
        self.assertTrue(60 <= dropped <= 125, dropped)

    def test_a_level_100_world_boss_drops_none(self):
        self.assertEqual(sum(len(cards_dropped_by_one_kill(LEVEL_100_BOSS, seed, imported.drop_per_10k(100))) for seed in range(200)), 0)

    def test_the_hidden_map_chance_rises_from_five_to_eighty_percent_between_level_40_and_170(self):
        levels = (30, 40, 105, 170, 200)
        self.assertEqual([imported.hidden_map_drop_per_10k(level) for level in levels], [500, 500, 4_250, 8_000, 8_000])

    def test_the_final_and_hidden_bosses_of_every_movie_dungeon_are_listed_as_hidden_map_final_bosses(self):
        wanted = {boss for row in game.MOVIE_DUNGEONS.values() for boss in (row["finalBossId"], row["hiddenBossId"])}
        self.assertEqual(wanted | {game.SNOW_MOVIE_FINAL_BOSS_ID}, set(game.HIDDEN_MAP_FINAL_BOSS_IDS))


if __name__ == "__main__":
    unittest.main()
