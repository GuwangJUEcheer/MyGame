"""【四战】鸣人影分身 swings faster and casts 影分身之术, which raises four copies of himself that cannot cast it themselves."""
from types import SimpleNamespace
from unittest.mock import Mock
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
NARUTO, COPY = game.SAGE_NARUTO_CLONE_ID, game.SHADOW_CLONE_BODY_ID


def skills_of(template_id):
    return {attack.skill_id for attack in CATALOG.get_monster_definition(template_id).attacks}


def interval_of(template_id):
    session = SimpleNamespace(BOSS_ATTACK_INTERVAL_SECONDS=1.25, MONSTER_ATTACK_INTERVAL_SECONDS=2.5,
                              _copy1_extra_attacks=lambda monster, definition: False)
    return game.FakeFlashSession._monster_attack_interval(session, SimpleNamespace(template_id=template_id, frenzy_speed_multiplier=1.0))


class NarutoShadowCloneTests(unittest.TestCase):
    def test_he_and_his_copies_swing_every_0_7_seconds(self):
        self.assertEqual((interval_of(NARUTO), interval_of(COPY)), (0.7, 0.7))

    def test_he_knows_the_skill_and_a_copy_does_not(self):
        self.assertEqual((game.SHADOW_CLONE_SKILL_ID in skills_of(NARUTO), game.SHADOW_CLONE_SKILL_ID in skills_of(COPY),
                          CATALOG.skill_names.get(game.SHADOW_CLONE_SKILL_ID)), (True, False, '影分身之术'))

    def test_a_copy_has_his_name_and_numbers_but_is_not_a_boss(self):
        he, copy = CATALOG.get_monster_definition(NARUTO), CATALOG.get_monster_definition(COPY)
        self.assertEqual(((copy.name, copy.max_hp, copy.attack, copy.defence, copy.boss)),
                         (he.name, he.max_hp, he.attack, he.defence, False))

    def test_four_copies_stand_beside_him_and_no_more_while_they_live(self):
        session = SimpleNamespace(monsters={}, _spawn_second_phase_body=Mock(), _broadcast_scrolling_announcement=Mock())
        session._spawn_second_phase_body.side_effect = lambda template, caster, offset: session.monsters.update(
            {len(session.monsters): SimpleNamespace(template_id=template, hp=1)})
        for _ in range(2):
            game.FakeFlashSession._raise_shadow_clones(session, SimpleNamespace(object_id=1))
        self.assertEqual([call.args[2] for call in session._spawn_second_phase_body.call_args_list], list(game.SHADOW_CLONE_OFFSETS))


if __name__ == '__main__':
    unittest.main()
