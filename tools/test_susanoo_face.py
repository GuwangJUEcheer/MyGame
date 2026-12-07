"""须佐能乎 shows from the 写轮眼 stage; an equipped 十拳剑 keeps its own effect."""
import json
from pathlib import Path
import unittest

import fake_flash_server as game

GAME_ROOT = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
TOTSUKA_BLADE = 20_100_001


class SusanooFaceTests(unittest.TestCase):
    def test_nothing_shows_before_susanoo_stage(self):
        self.assertEqual(game.resolve_ling_face(0, None, None, 5), 0)

    def test_each_stage_from_six_shows_the_next_form(self):
        bones, body, complete = game.SUSANOO_FACES
        shown = [game.resolve_ling_face(0, None, None, stage) for stage in (6, 7, 8, 10, 14)]
        self.assertEqual(shown, [bones, body, complete, complete, complete])

    def test_equipped_totsuka_blade_does_not_cover_the_susanoo(self):
        self.assertEqual(game.resolve_ling_face(0, TOTSUKA_BLADE, None, 8), game.SUSANOO_FACES[-1])

    def test_totsuka_blade_effect_shows_when_picked_in_the_settings(self):
        advance_face = game.GAME_DATA_CATALOG.ling_qi_advance_face(TOTSUKA_BLADE)
        self.assertEqual(game.resolve_ling_face(0, TOTSUKA_BLADE, None, 8, variant=game.SWORD_OPTION), advance_face)

    def test_picked_totsuka_effect_is_ignored_once_the_sword_is_off(self):
        self.assertEqual(game.resolve_ling_face(0, None, None, 8, variant=game.SWORD_OPTION), game.SUSANOO_FACES[-1])

    def test_kusanagi_face_without_the_sword_shows_nothing(self):
        self.assertEqual(game.resolve_ling_face(game.KUSANAGI_SHARINGAN_FACE_ID, None, None, 12), 0)

    def test_every_form_has_game_data_and_art(self):
        for face in game.SUSANOO_FACES:
            self.assertIn(str(face), game.GAME_DATA_CATALOG.raw_characters)
            self.assertTrue((GAME_ROOT / f'swf/Char/Char_{face}.swf').exists(), face)
