"""The 仙法 rasengan effects have their own painted pictures: the shuriken's flight and hit (skill 9202) and the big rasengan's hit (skill 9470)."""
from pathlib import Path
import unittest
import zlib

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
SWF_SIZE_LIMIT = 8_000_000


def swf_text(bundle: str) -> bytes:
    raw = (WWW / f'swf/Skill/{bundle}.swf').read_bytes()
    return zlib.decompress(raw[8:]) if raw[:3] == b'CWS' else raw


class SagePicturesTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')
        cls.skills = catalog._decode_section(catalog.raw_skill_sections['000'])['skill']

    def frames(self, skill: str, kind: str) -> list[dict]:
        animation = self.skills[skill][kind]
        animation = animation['0'] if kind == 'hit' else animation
        return [animation[key] for key in sorted(animation, key=int)]

    def test_the_shuriken_flies_as_a_turning_pinwheel(self):
        self.assertEqual(len(self.frames('0009202', 'ball')), 6)

    def test_the_shuriken_hit_grows_a_dome_and_bursts(self):
        self.assertEqual(len(self.frames('0009202', 'hit')), 14)

    def test_the_big_rasengan_forms_spins_and_bursts(self):
        self.assertEqual(len(self.frames('0009470', 'hit')), 11)

    def test_every_picture_of_every_animation_is_in_its_swf(self):
        for skill, kind in (('0009202', 'ball'), ('0009202', 'hit'), ('0009470', 'hit')):
            frames = self.frames(skill, kind)
            bundle = frames[0]['value']['swfName']
            text = swf_text(bundle)
            missing = [frame['value']['className'] for frame in frames if frame['value']['className'].encode() not in text]
            self.assertEqual((bundle, missing), (bundle, []))

    def test_the_swfs_stay_a_reasonable_size(self):
        sizes = [(WWW / f'swf/Skill/{name}.swf').stat().st_size for name in
                 ('Skill_000_skill_0009202_ball', 'Skill_000_skill_0009202_hit_0', 'Skill_000_skill_0009470_hit_0')]
        self.assertLess(max(sizes), SWF_SIZE_LIMIT)


if __name__ == '__main__':
    unittest.main()
