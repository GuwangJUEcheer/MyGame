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

    def test_first_and_second_stage_show_the_totsuka_effect(self):
        for stage in (6, 7):
            self.assertEqual(game.resolve_ling_face(0, None, None, stage), game.SUSANOO_STAGE_FACE)

    def test_complete_stage_onward_shows_the_complete_body(self):
        for stage in (8, 10, 14):
            self.assertEqual(game.resolve_ling_face(0, None, None, stage), game.SUSANOO_COMPLETE_FACE)

    def test_equipped_totsuka_blade_keeps_its_own_effect(self):
        advance_face = game.GAME_DATA_CATALOG.ling_qi_advance_face(TOTSUKA_BLADE)
        self.assertEqual(game.resolve_ling_face(0, TOTSUKA_BLADE, None, 8), advance_face)

    def test_kusanagi_face_without_the_sword_shows_nothing(self):
        self.assertEqual(game.resolve_ling_face(game.KUSANAGI_SHARINGAN_FACE_ID, None, None, 12), 0)

    def test_complete_face_has_game_data_and_art(self):
        face = game.SUSANOO_COMPLETE_FACE
        self.assertIn(str(face), game.GAME_DATA_CATALOG.raw_characters)
        self.assertTrue((GAME_ROOT / f'swf/Char/Char_{face}.swf').exists())
