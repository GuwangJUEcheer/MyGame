"""The 仙人 tab moves to the 人物 page: its two pushes change lists, and createCharPanel gets a `sage` case."""
import unittest

import patch_sage_tab_to_character_client as patch

PUSH = patch.BUILTIN_PUSH
FLAGS = patch.PANEL_FLAGS


def tab(name: str, flag: str) -> list[str]:
    return ['getlocal1', f'pushstring "{name}"', PUSH, 'getlocal0', FLAGS, f'pushstring "{flag}"', PUSH]


BEFORE = ['start', 'case0:', 'getlocal0', FLAGS, 'pushstring "jieYin"', PUSH, 'ofs00fe:', 'case0 end',
          'case2:', *tab('白眼', 'byakugan'), *patch.SAGE_TAB, 'case2 end']


class MoveTabTests(unittest.TestCase):
    def test_the_two_pushes_follow_the_jieyin_tab_and_leave_the_bloodline_list(self):
        moved = patch.move_tab(BEFORE)
        self.assertEqual(moved, ['start', 'case0:', 'getlocal0', FLAGS, 'pushstring "jieYin"', PUSH, 'ofs00fe:', *patch.SAGE_TAB, 'case0 end',
                                 'case2:', *tab('白眼', 'byakugan'), 'case2 end'])

    def test_a_list_without_the_sage_tab_is_refused(self):
        with self.assertRaises(ValueError):
            patch.move_tab([line for line in BEFORE if line != 'pushstring "仙人"'])


class ShowPanelTests(unittest.TestCase):
    def test_a_block_without_the_jieyin_test_is_refused(self):
        with self.assertRaises(ValueError):
            patch.show_panel(['returnvoid'])


if __name__ == '__main__':
    unittest.main()
