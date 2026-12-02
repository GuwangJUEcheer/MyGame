"""Exercise trial facing packets and bundled native bitmap animations."""
import json
from pathlib import Path
import sys
import tempfile
import time
import unittest
from unittest.mock import patch as mock_patch

import fake_flash_server as game
from gm_state import GmStateStore
import test_sasuke_trial as original

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import fix_sasuke_trial_models as models
from PIL import Image


class SasukeFacingTests(unittest.TestCase):
    setUp = original.SasukeTrialTests.setUp
    tearDown = original.SasukeTrialTests.tearDown
    spawn = original.SasukeTrialTests.spawn
    kill = original.SasukeTrialTests.kill

    @classmethod
    def setUpClass(cls):
        cls.temp_gm = tempfile.TemporaryDirectory(prefix='sasuke-facing-gm-')
        cls.gm_patch = mock_patch.object(game, 'GM_STATE', GmStateStore(Path(cls.temp_gm.name)/'gm.json'))
        cls.gm_patch.start()
        cls.old_catalog = game.GAME_DATA_CATALOG
        cls.catalog = game.GameDataCatalog(models.CANDIDATE / 'dat/GameData.dat')
        game.GAME_DATA_CATALOG = cls.catalog
        cls.round_time = time.mktime((2026,11,15,18,35,0,0,0,-1))

    @classmethod
    def tearDownClass(cls):
        game.GAME_DATA_CATALOG = cls.old_catalog
        cls.gm_patch.stop()
        cls.temp_gm.cleanup()

    def test_stationary_and_attacking_forms_turn_when_player_crosses(self):
        self.session._apply_server_monster_damage = lambda *args, **kwargs: None
        for mob_id, *_ in models.trial.PHASES:
            unit = game.MonsterState(template_id=mob_id, x=500, y=400)
            self.session.monsters[unit.object_id] = unit
            self.session.x = 400
            self.session._face_boss_toward_player(unit, 100)
            self.assertFalse(unit.facing_right)
            self.assertEqual(int(self.messages[-1].split(':')[10]), 3)
            self.session._broadcast_server_monster_attack(unit, self.session, 100)
            attack_action = unit.client_movement_action
            self.session.x = 600
            self.session._face_boss_toward_player(unit, 100.1)
            self.assertTrue(unit.facing_right)
            self.assertEqual(unit.client_movement_action, attack_action)
            self.assertEqual(int(self.messages[-1].split(':')[10]), attack_action << 1)
            self.assertGreater(unit.attack_animation_until, 100.1)
            count = len(self.messages)
            self.session._face_boss_toward_player(unit, 100.2)
            self.assertEqual(len(self.messages), count)

    def test_tick_turns_during_attack_cooldown_without_an_extra_hit(self):
        unit = self.spawn()
        self.session.x, self.session.y = unit.x-30, unit.y
        unit.target_character_id = self.session.character.character_id
        self.session._apply_server_monster_damage = lambda *args, **kwargs: self.fail('turning dealt damage')
        for right in (False, True, False):
            self.session.x = unit.x + (30 if right else -30)
            unit.attack_animation_until = 200
            unit.client_movement_action = 30
            self.session._tick_server_monsters(100)
            self.assertEqual(unit.facing_right, right)
            self.assertEqual(unit.client_movement_action, 30)

    def test_movement_faces_player_even_when_path_goes_away(self):
        unit = game.MonsterState(template_id=5200200, x=500, y=400)
        self.session.monsters[unit.object_id] = unit
        self.session.x = 700
        self.session._broadcast_server_monster_move(unit, 450, 400, 200, 100)
        self.assertTrue(unit.facing_right)
        self.assertEqual(int(self.messages[-1].split(':')[10]), 6)
        self.assertLess(unit.client_velocity_x, 0)

    def test_each_new_phase_inherits_target_and_publishes_correct_facing(self):
        unit = self.spawn()
        self.session.x = unit.x-100
        unit.target_character_id = self.session.character.character_id
        for index in (1,2):
            self.kill(unit)
            unit = next(actor for actor in self.session.monsters.values() if actor.hp>0)
            self.assertEqual(unit.template_id, models.trial.PHASES[index][0])
            self.assertEqual(unit.target_character_id, self.session.character.character_id)
            self.assertFalse(unit.facing_right)
            self.assertEqual(unit.client_movement_action, 1)

    def test_every_boss_turns_to_the_player_but_an_ordinary_monster_keeps_its_facing(self):
        boss = game.MonsterState(template_id=5200017, x=500, facing_right=True)
        plain = game.MonsterState(template_id=1000003, x=500, facing_right=True)
        self.session.x = 100
        self.session._face_boss_toward_player(boss, publish=False)
        self.session._face_boss_toward_player(plain)
        self.assertEqual((boss.facing_right, plain.facing_right), (False, True))
        self.assertFalse(self.messages)


class SasukeBundleTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.after = models.trial.fields(models.trial.amf.Parser((models.CANDIDATE/'dat/GameData.dat').read_bytes()).value())
        baseline = Path((models.AUDIT/'backup-path.txt').read_text(encoding='utf-8'))
        cls.before = models.trial.fields(models.trial.amf.Parser((baseline/'www/act_web_nya_208_isolated/dat/GameData.dat').read_bytes()).value())
        cls.art = models.trial.art_from_swf((models.CANDIDATE/f'swf/Mob/{models.BUNDLE}.swf').read_bytes())

    def test_all_actions_share_one_bundle_and_mirror_pixels_origins_and_bounds(self):
        for mob_id, face, *_ in models.trial.PHASES:
            monster = models.trial.fields(models.trial.unpack(models.trial.fields(self.after['Mob'])[str(mob_id)]))
            character = models.trial.fields(models.trial.unpack(models.trial.fields(self.after['M_Char'])[str(face)]))
            original_art = models.trial.art_from_swf((models.LIVE/f'swf/Char/Char_{face}.swf').read_bytes())
            for action, source in models.trial.ACTIONS.items():
                frames = models.trial.fields(monster[action])
                self.assertEqual(set(frames), {str(i) for i in range(len(frames))})
                for index, frame in frames.items():
                    frame = models.trial.fields(frame)
                    body = models.trial.fields(models.trial.fields(models.trial.fields(character[source])[index])['body'])
                    value = models.trial.fields(frame['value'])
                    self.assertEqual(value['swfName'], models.BUNDLE)
                    actual = self.art[value['className']]
                    expected = original_art[models.trial.fields(body['value'])['className']].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                    self.assertEqual(actual.size, expected.size)
                    # Flex premultiplies alpha; visible pixels must still match.
                    self.assertEqual(actual.getchannel('A').tobytes(), expected.getchannel('A').tobytes())
                    self.assertEqual(models.trial.fields(frame['origin'])['x'], expected.width-models.trial.fields(body['origin'])['x'])
                    left, top, right, bottom = expected.getchannel('A').getbbox()
                    self.assertEqual(models.trial.fields(frame['rb'])['x']-models.trial.fields(frame['lt'])['x'], right-left)

    def test_current_rewards_naruto_retention_and_unrelated_data_are_preserved(self):
        for section in self.before:
            if section != 'Mob':
                self.assertEqual(models.trial.amf.write(self.before[section]),models.trial.amf.write(self.after[section]),section)
        before, after = map(models.trial.fields,(self.before['Mob'],self.after['Mob']))
        for key in before:
            if int(key) not in game.SASUKE_TRIAL_TEMPLATE_IDS:
                self.assertEqual(before[key], after[key], key)
            else:
                old = models.trial.fields(models.trial.unpack(before[key]))
                new = models.trial.fields(models.trial.unpack(after[key]))
                self.assertEqual(models.trial.amf.write(old['info']),models.trial.amf.write(new['info']))
        manifest = json.loads((models.CANDIDATE/'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        self.assertEqual(manifest['runtimeGameDataSha256'], models.trial.digest((models.CANDIDATE/'dat/GameData.dat').read_bytes()))


if __name__ == '__main__':
    unittest.main()
