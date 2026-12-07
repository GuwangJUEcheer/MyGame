"""A player picks which 须佐 form the avatar shows with the 写轮眼 panel's effect switch: stage 6/7/8 shows the form, a lower stage shows none."""
from unittest.mock import Mock
import unittest

import fake_flash_server as game
from test_monster_rewards import session

BONES, BODY, COMPLETE = game.SUSANOO_FACES
FOLLOW_ACTUAL = 0


def session_at(stage):
    result = session()
    result.store.state.progression.stages["写轮眼"] = stage
    result.character.ling_face = 0
    result.store.state.progression.effect_xielunyan_stage = FOLLOW_ACTUAL
    result.store.state.progression.susanoo_slanted = False
    result.store.state.progression.susanoo_variant = 0
    result._send_effect_switch_state = Mock()
    result._broadcast_xielunyan_status = Mock()
    result._send_character_look = Mock()
    return result


def pick_effect_stage(result, stage):
    result.handle_effect_switch(f"{game.op(game.ClientOpcode.EFFECT_SWITCH)}:1:{stage}")


def shown_face(result):
    return result._current_ling_face()


class FaceForStageTests(unittest.TestCase):
    def test_no_form_before_the_first_stage(self):
        self.assertEqual(game.susanoo_face_for_stage(5), 0)

    def test_each_stage_shows_its_form_and_later_stages_keep_the_newest(self):
        self.assertEqual([game.susanoo_face_for_stage(stage) for stage in (6, 7, 8, 11)], [BONES, BODY, COMPLETE, COMPLETE])


class SlantedCompleteTests(unittest.TestCase):
    def test_picking_the_slanted_option_shows_the_slanting_complete_form(self):
        result = session_at(8)
        pick_effect_stage(result, game.SLANT_OPTION)
        self.assertEqual(shown_face(result), game.SUSANOO_SLANT_FACE)

    def test_picking_the_level_stage_afterwards_brings_the_level_form_back(self):
        result = session_at(8)
        pick_effect_stage(result, game.SLANT_OPTION)
        pick_effect_stage(result, 8)
        self.assertEqual(shown_face(result), COMPLETE)

    def test_the_slanted_option_is_refused_before_the_complete_stage(self):
        result = session_at(7)
        pick_effect_stage(result, game.SLANT_OPTION)
        self.assertEqual(shown_face(result), BODY)


class OptionLabelTests(unittest.TestCase):
    def test_a_stage_that_shows_a_form_names_it_and_a_lower_stage_does_not(self):
        self.assertEqual([game.susanoo_option_label("写轮眼", stage) for stage in (5, 6, 7, 8, 11)],
                         ["写轮眼", "须佐·骷髅", "须佐·二阶", "须佐·完全体", "须佐·完全体"])


class EffectSwitchTests(unittest.TestCase):
    def test_following_the_actual_stage_shows_the_newest_form(self):
        self.assertEqual(shown_face(session_at(8)), COMPLETE)

    def test_picking_an_earlier_susanoo_stage_shows_that_form_and_refreshes_the_look(self):
        result = session_at(8)
        pick_effect_stage(result, 6)
        self.assertEqual((shown_face(result), result._send_character_look.called), (BONES, True))

    def test_picking_a_stage_below_the_susanoo_stages_shows_none(self):
        result = session_at(8)
        pick_effect_stage(result, 5)
        self.assertEqual(shown_face(result), 0)

    def test_following_the_actual_stage_again_brings_the_newest_form_back(self):
        result = session_at(8)
        pick_effect_stage(result, 5)
        pick_effect_stage(result, FOLLOW_ACTUAL)
        self.assertEqual(shown_face(result), COMPLETE)


if __name__ == "__main__":
    unittest.main()


class MenuTests(unittest.TestCase):
    def test_the_menu_lists_each_form_once_with_the_complete_one_level_and_slanting(self):
        result = session_at(15)
        result._send_effect_switch_state = game.FakeFlashSession._send_effect_switch_state.__get__(result)
        result.wire_mode = "text"
        result.send_text = Mock()
        result._send_effect_switch_state(1)
        menu = result.send_text.call_args.args[0].split(":")[-1]
        labels = [entry.split("|")[1] for entry in menu.split("@")]
        self.assertEqual(labels[-7:-3], ["须佐·骷髅", "须佐·二阶", "完全体·平视", "完全体·斜视"])
        self.assertEqual(sum("完全体" in label for label in labels), 2)


SPECIAL_1, SPECIAL_2, RED_BONES = (game.SUSANOO_VARIANTS[option][0] for option in (2_001, 2_002, 2_003))


class SpecialVariantTests(unittest.TestCase):
    def test_picking_a_second_stage_special_shows_its_own_face(self):
        result = session_at(8)
        pick_effect_stage(result, 2_002)
        self.assertEqual(shown_face(result), SPECIAL_2)

    def test_picking_a_stage_afterwards_drops_the_special(self):
        result = session_at(8)
        pick_effect_stage(result, 2_001)
        pick_effect_stage(result, 8)
        self.assertEqual(shown_face(result), COMPLETE)

    def test_a_second_stage_special_is_refused_before_the_second_stage(self):
        result = session_at(6)
        pick_effect_stage(result, 2_001)
        self.assertEqual(shown_face(result), BONES)

    def test_the_red_skeleton_unlocks_with_the_first_susanoo_stage(self):
        result = session_at(6)
        pick_effect_stage(result, 2_003)
        self.assertEqual(shown_face(result), RED_BONES)

    def test_the_menu_offers_the_specials_the_stage_has_unlocked(self):
        result = session_at(8)
        result._send_effect_switch_state = game.FakeFlashSession._send_effect_switch_state.__get__(result)
        result.wire_mode = "text"
        result.send_text = Mock()
        result._send_effect_switch_state(1)
        menu = result.send_text.call_args.args[0].split(":")[-1]
        labels = [entry.split("|")[1] for entry in menu.split("@")]
        self.assertEqual(labels[-3:], ["须佐二阶段特殊1", "须佐二阶段特殊2", "须佐一阶段赤红"])


class TotsukaBladeChoiceTests(unittest.TestCase):
    BLADE = 20_100_001

    def wearing_blade(self):
        result = session_at(8)
        result.store.state.inventory[game.op(game.EquipmentPosition.LING_QI)] = game.InventoryItem(slot=game.op(game.EquipmentPosition.LING_QI), item_id=self.BLADE)
        return result

    def test_wearing_the_blade_keeps_the_susanoo_until_the_effect_is_picked(self):
        result = self.wearing_blade()
        self.assertEqual(shown_face(result), COMPLETE)
        pick_effect_stage(result, game.SWORD_OPTION)
        self.assertEqual(shown_face(result), game.GAME_DATA_CATALOG.ling_qi_advance_face(self.BLADE))

    def test_the_blade_effect_cannot_be_picked_without_the_blade(self):
        result = session_at(8)
        pick_effect_stage(result, game.SWORD_OPTION)
        self.assertEqual(shown_face(result), COMPLETE)
