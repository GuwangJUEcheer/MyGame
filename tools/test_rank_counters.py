"""Counters behind the 宇智波斑 / 千两豪掷 / 青春之忍 / 登峰仙忍 / 黄粱一梦 rankings."""
import sys
import unittest
from pathlib import Path

import fake_flash_server as game


def fresh_store() -> game.SinglePlayerStore:
    return game.SinglePlayerStore.in_memory(game.SinglePlayerState.default())


class YuanbaoSpentTests(unittest.TestCase):
    def test_a_fall_in_balance_is_counted_at_the_next_save(self):
        store = fresh_store()
        store.state.cash_money += 1000
        store.save()
        store.state.cash_money -= 300
        store.save()
        self.assertEqual(store.state.progression.yuanbao_spent_total, 300)

    def test_income_is_never_counted_as_spending(self):
        store = fresh_store()
        store.state.cash_money += 500
        store.save()
        self.assertEqual(store.state.progression.yuanbao_spent_total, 0)

    def test_the_counter_survives_a_save_round_trip(self):
        state = game.SinglePlayerState.default()
        state.progression.yuanbao_spent_total = 42
        state.progression.spirits_eaten_total = 7
        state.progression.hidden_boss_kills = 3
        loaded = game.SinglePlayerState.from_dict(state.to_dict()).progression
        self.assertEqual((loaded.yuanbao_spent_total, loaded.spirits_eaten_total, loaded.hidden_boss_kills), (42, 7, 3))


class YuanbaoCapTests(unittest.TestCase):
    def test_a_balance_above_two_billion_is_cut_back_at_the_next_save(self):
        store = fresh_store()
        store.state.cash_money = 2_500_000_000
        store.save()
        self.assertEqual(store.state.cash_money, 2_000_000_000)


class RankingValueTests(unittest.TestCase):
    def test_each_new_ranking_reads_its_own_counter(self):
        state = game.SinglePlayerState.default()
        progression = state.progression
        progression.spirits_eaten_total, progression.yuanbao_spent_total = 11, 22
        progression.total_monster_kills, progression.tower_max_level, progression.hidden_boss_kills = 33, 44, 55
        session = object.__new__(game.FakeFlashSession)
        values = {kind: session._ranking_value_for_state(state, kind) for kind in ("SPIRIT_EATEN", "YUANBAO_SPENT", "MONSTER_KILLS", "TOWER_TOP", "HIDDEN_BOSS")}
        self.assertEqual(values, {"SPIRIT_EATEN": 11, "YUANBAO_SPENT": 22, "MONSTER_KILLS": 33, "TOWER_TOP": 44, "HIDDEN_BOSS": 55})


class SpecialSkillCountTests(unittest.TestCase):
    def test_only_learned_special_skills_are_counted(self):
        state = game.SinglePlayerState.default()
        state.skills = {skill_id: game.SkillState(skill_id) for skill_id in (9029, 9031, 1001)}
        session = object.__new__(game.FakeFlashSession)
        self.assertEqual(session._ranking_value_for_state(state, "SPECIAL_SKILLS"), 2)


class MilestoneRankingDataTests(unittest.TestCase):
    TITLES = {"SPIRIT_EATEN": "宇智波斑", "YUANBAO_SPENT": "千两豪掷", "MONSTER_KILLS": "青春之忍", "TOWER_TOP": "登峰仙忍", "HIDDEN_BOSS": "黄粱一梦", "SPECIAL_SKILLS": "忍术教授"}
    MINIMUMS = {"SPIRIT_EATEN": 100, "YUANBAO_SPENT": 101, "MONSTER_KILLS": 1, "TOWER_TOP": 10, "HIDDEN_BOSS": 1, "SPECIAL_SKILLS": 1}

    def test_each_ranking_is_defined_with_its_minimum(self):
        definitions = {row["valueType"]: row for row in game.GAME_DATA_CATALOG.paihang_definitions()}
        self.assertEqual({kind: definitions[kind]["requiredValue"] for kind in self.TITLES}, self.MINIMUMS)

    def test_each_badge_symbol_exists_in_the_effect_swf(self):
        sys.path.insert(0, str(Path(__file__).with_name("content_patches")))
        from build_byakugan_rank_title import SWF, read_swf, symbols
        known = symbols(read_swf(SWF.read_bytes())[1])
        icons = {row["iconLink"] for row in game.GAME_DATA_CATALOG.paihang_definitions() if row["valueType"] in self.TITLES}
        self.assertEqual(icons - set(known), set())


if __name__ == "__main__":
    unittest.main()
