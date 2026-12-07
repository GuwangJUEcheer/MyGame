"""【四战】鸣人影分身: his numbers and event, his turn into the 九尾, the crime hunt, and the 意志 一键学习 button for everyone."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
CLONE, NINE_TAILS = game.SAGE_NARUTO_CLONE_ID, game.NARUTO_NINE_TAILS_ID
KURAMA = 2_100_060


def event():
    return next(row for row in CATALOG.scheduled_monster_events() if CLONE in row['mobs'])


class FourWarNarutoCloneTests(unittest.TestCase):
    def test_the_clone_has_fifty_million_life_and_a_million_attack_and_defence(self):
        body = CATALOG.get_monster_definition(CLONE)
        self.assertEqual((body.name, body.max_hp, body.attack, body.defence), ('【四战】鸣人影分身', 50_000_000, 1_000_000, 1_000_000))

    def test_the_nine_tails_form_adds_his_numbers_to_the_九喇嘛_and_five_hundred_thousand_each(self):
        clone, kurama, form = (CATALOG.get_monster_definition(template) for template in (CLONE, KURAMA, NINE_TAILS))
        self.assertEqual((form.max_hp, form.attack, form.defence),
                         tuple(getattr(clone, field) + getattr(kurama, field) + 500_000 for field in ('max_hp', 'attack', 'defence')))

    def test_the_clone_uses_the_rasengans_and_the_big_one(self):
        skills = {attack.skill_id for attack in CATALOG.get_monster_definition(CLONE).attacks}
        self.assertTrue({4_001_001, 9_443, 9_470} <= skills)

    def test_the_event_runs_every_half_hour_on_maps_the_orochimaru_clone_does_not_use(self):
        row, orochimaru = event(), next(row for row in CATALOG.scheduled_monster_events() if 2_200_001 in row['mobs'])
        self.assertEqual((len(row['times']), row['duration'], set(row['maps']) & set(orochimaru['maps'])), (48, 1_800, set()))

    def test_he_turns_into_the_nine_tails_when_he_falls(self):
        row = event()
        self.assertEqual((row['changeInitialTemplateId'], row['changeTemplateId']), (CLONE, NINE_TAILS))

    def test_the_nine_tails_pays_the_listed_rewards(self):
        drops = list(event()['phaseRewards'][str(NINE_TAILS)]['drops'].values())
        items = [row['itemId'] for row in drops]
        self.assertEqual((items.count(15_050_001), len({item for item in items if item in (
            11000527, 11000148, 11000161, 11000149, 11000493, 11000464, 11000162, 11000150, 11000499, 11000163, 11000169, 11000484,
            11000405, 11000156, 11000151, 11000445, 11000319, 11000374, 11000373, 11000353)}), 15_023_001 in items, 16_000_178 in items),
            (10, 20, True, True))

    def test_the_clone_is_a_criminal_hunter_and_calls_two_九尾分身_at_three_life_marks(self):
        rule = game.BOSS_SUMMONS[CLONE]
        self.assertEqual((CLONE in game.CRIMINAL_HUNTER_TEMPLATES, rule.hp_fractions, rule.templates), (True, (0.75, 0.5, 0.25), (2_100_061,) * 2))

    def test_the_big_rasengan_skill_has_its_picture(self):
        root = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/swf/Skill'
        self.assertTrue((root / 'Skill_000_skill_0009470_hit_0.swf').exists())


class SpiritStudyAllTests(unittest.TestCase):
    def test_the_study_all_button_is_shown_even_after_the_special_summons_are_used_up(self):
        temp = tempfile.TemporaryDirectory(prefix='spirit-study-all-')
        connection = socket.socket()
        connection.bind(('127.0.0.1', 0))
        store = game.SinglePlayerStore(Path(temp.name) / 'test.json')
        session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=store)
        session.send_text = Mock()
        store.state.progression.spirit_special_count = game.FakeFlashSession.SPIRIT_SPECIAL_LIMIT
        session._send_spirit_npc_status()
        sent = session.send_text.call_args[0][0]
        store.flush_background_writes()
        connection.close()
        temp.cleanup()
        self.assertEqual(sent.split(':')[4], 'true')


if __name__ == '__main__':
    unittest.main()
