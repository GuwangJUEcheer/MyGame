"""雷影·艾 is a Boss in his own model that sometimes stands in 大蛇丸秘密基地 and drops one of three transform cards."""
from pathlib import Path
from unittest.mock import Mock, patch
import unittest

import fake_flash_server as game
from test_monster_rewards import kill, session

CATALOG = game.GAME_DATA_CATALOG
SWF_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/swf"
CARD_MODELS = {1_210_700: 10_000_119, 1_210_701: 10_000_120, 1_210_702: 10_000_121}


def secret_base_session():
    result = session()
    config = CATALOG.hidden_copy_config(game.MICE_BOSS_COPY_ID)
    result.current_map = CATALOG.get_map(config["mapId"])
    result.character.foothold = 1
    result._clear_copy_monsters = Mock()
    result._spawn_copy_monster = Mock()
    return result, config


def spawned_templates(result):
    return [call.args[1] for call in result._spawn_copy_monster.call_args_list]


class RaikageAyTests(unittest.TestCase):
    def test_he_is_a_boss_named_after_the_raikage(self):
        definition = CATALOG.get_monster_definition(game.RAIKAGE_AY_ID)
        self.assertEqual((definition.name, definition.boss), ("雷影·艾", True))

    def test_every_stance_of_his_skills_has_frames_in_his_own_model(self):
        record = CATALOG._decode_section(CATALOG.raw_mobs[str(game.RAIKAGE_AY_ID)])
        stances = {row["stance"] for row in record["info"]["skill"].values() if "stance" in row}
        swfs = {frame["value"]["swfName"] for stance in stances for frame in record[stance].values()}
        self.assertEqual((stances <= set(record), swfs), (True, {"Mob_2000024"}))

    def test_the_model_file_exists(self):
        self.assertTrue((SWF_DIR / "Mob/Mob_2000024.swf").exists())

    def test_each_card_is_a_permanent_transform_card_wearing_its_model(self):
        faces = {card: CATALOG.get_equipment_definition(card).face for card in game.RAIKAGE_AY_CARD_IDS}
        self.assertEqual(faces, CARD_MODELS)
        self.assertLessEqual(set(CARD_MODELS), set(CATALOG.permanent_transform_card_ids))

    def test_each_card_has_its_icon_and_model_files(self):
        missing = [name for card, model in CARD_MODELS.items()
                   for name in (f"ZhuangBei/ZhuangBei_0{card}_info.swf", f"Char/Char_{model}.swf")
                   if not (SWF_DIR / name).exists()]
        self.assertEqual(missing, [])


class SecretBaseTests(unittest.TestCase):
    def test_with_the_roll_won_he_joins_the_three_usual_bosses(self):
        result, config = secret_base_session()
        with patch.object(game, "RAIKAGE_AY_CHANCE_PER_10K", 10_000):
            result._configure_hidden_copy_map(config)
        templates = spawned_templates(result)
        self.assertEqual((len(templates), templates[-1]), (4, game.RAIKAGE_AY_ID))

    def test_with_the_roll_lost_only_the_usual_bosses_appear(self):
        result, config = secret_base_session()
        with patch.object(game, "RAIKAGE_AY_CHANCE_PER_10K", 0):
            result._configure_hidden_copy_map(config)
        self.assertNotIn(game.RAIKAGE_AY_ID, spawned_templates(result))

    def test_the_chance_is_half(self):
        self.assertEqual(game.RAIKAGE_AY_CHANCE_PER_10K, 5_000)


class RaikageAyDropTests(unittest.TestCase):
    def test_killing_him_always_drops_exactly_one_of_the_three_cards(self):
        for seed in range(20):
            drops = kill(session(seed), game.RAIKAGE_AY_ID)
            cards = [drop.item_id for drop in drops if drop.item_id in game.RAIKAGE_AY_CARD_IDS]
            self.assertEqual(len(cards), 1, seed)

    def test_all_three_cards_can_drop(self):
        seen = {drop.item_id for seed in range(60) for drop in kill(session(seed), game.RAIKAGE_AY_ID)
                if drop.item_id in game.RAIKAGE_AY_CARD_IDS}
        self.assertEqual(seen, set(game.RAIKAGE_AY_CARD_IDS))

    def test_other_bosses_do_not_drop_these_cards(self):
        drops = kill(session(1), 2_100_001)
        self.assertEqual([d.item_id for d in drops if d.item_id in game.RAIKAGE_AY_CARD_IDS], [])


if __name__ == "__main__":
    unittest.main()
