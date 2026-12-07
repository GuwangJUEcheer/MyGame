"""精英副本 one-click sweep: every open copy and all remaining entries at once, rewards straight into the bag."""
import contextlib
import io
import unittest
from unittest.mock import Mock

import fake_flash_server as game
import test_monster_rewards as rewards

ALL_COPY_IDS = None


def sweeping_session(bag_capacity=270):
    result = rewards.session()
    result.active_hero_boss_id = 0
    result.store.state.vip_sweep_pending = []
    result.store.state.bag_capacity = bag_capacity
    result.store.state.inventory = {}
    result.pending_equipment_pickups = set()
    result.character.level = 100
    result.store.state.progression.hero_enter_counts = {}
    result._has_active_vip = lambda: True
    result._refresh_hero_day = Mock()
    result._send_vip_action_result = Mock()
    result._send_stats = Mock()
    result._send_inventory_add = Mock()
    result._send_inventory_update = Mock()
    return result


def sweep(result):
    with contextlib.redirect_stdout(io.StringIO()):
        result._handle_vip_elite_sweep(0)
    return result._send_vip_action_result.call_args.args[1]['results']


def open_copies(result):
    return [
        int(copy_id)
        for tab in result._hero_config().values() if isinstance(tab, dict) and tab.get('show')
        and result.character.level >= int(tab.get('reqLevel', 1))
        for copy_id in tab.get('maps', {})
    ]


class EliteSweepTests(unittest.TestCase):
    def test_one_click_sweeps_every_open_copy_of_every_tab(self):
        result = sweeping_session()
        rows = sweep(result)
        self.assertEqual(sorted(row['copyId'] for row in rows), sorted(open_copies(result)))

    def test_it_uses_up_the_remaining_daily_entries(self):
        result = sweeping_session()
        sweep(result)
        counts = result.store.state.progression.hero_enter_counts
        self.assertEqual({counts[copy_id] for copy_id in open_copies(result)}, {game.HERO_COPY_DAILY_ENTRIES})

    def test_a_copy_already_cleared_today_is_skipped_and_a_partly_cleared_one_sweeps_the_rest(self):
        result = sweeping_session()
        first, second = open_copies(result)[:2]
        result.store.state.progression.hero_enter_counts = {first: 3, second: 1}
        rows = {row['copyId'] for row in sweep(result)}
        self.assertTrue(first not in rows and second in rows)
        self.assertEqual(result.store.state.progression.hero_enter_counts[second], 3)

    def test_the_rewards_go_straight_into_the_bag_and_nothing_stays_pending(self):
        result = sweeping_session()
        rows = sweep(result)
        self.assertEqual((result.store.state.vip_sweep_pending, any(row['canClaim'] for row in rows),
                          bool(result.store.state.inventory), result.store.state.money > 0),
                         ([], False, True, True))

    def test_a_reward_without_bag_room_stays_pending_and_claimable(self):
        result = sweeping_session(bag_capacity=0)
        rows = sweep(result)
        self.assertEqual((len(result.store.state.vip_sweep_pending), all(row['canClaim'] for row in rows), result.store.state.money),
                         (len(open_copies(result)), True, 0))

    def test_sweeping_again_with_nothing_left_changes_nothing(self):
        result = sweeping_session()
        sweep(result)
        money, items = result.store.state.money, dict(result.store.state.inventory)
        self.assertEqual(sweep(result), [])
        self.assertEqual((result.store.state.money, result.store.state.inventory), (money, items))

    def test_the_gold_of_a_swept_copy_is_the_boss_gold_times_the_runs_and_the_bonus(self):
        result = sweeping_session()
        rows = {row['copyId']: row for row in sweep(result)}
        for tab in result._hero_config().values():
            for copy_id, copy in tab.get('maps', {}).items() if isinstance(tab, dict) else ():
                boss = game.GAME_DATA_CATALOG.hero_boss_rewards(int(copy['boss']))
                base = int(boss.get('moneyBagCount', 0)) * int(boss.get('moneyPerBag', 0))
                if base and int(copy_id) in rows:
                    self.assertEqual(rows[int(copy_id)]['goldReward'],
                                     round(base * game.HERO_COPY_DAILY_ENTRIES * game.HERO_COPY_GOLD_MULTIPLIER), copy_id)

    def test_a_player_without_vip_can_sweep_too(self):
        result = sweeping_session()
        result._has_active_vip = lambda: False
        self.assertNotEqual(sweep(result), [])

    def test_every_clear_rolls_twice_and_pays_four_times_the_gold(self):
        self.assertEqual((game.HERO_COPY_GOLD_MULTIPLIER, game.HERO_COPY_BONUS_ROLL_CHANCE_PER_10K), (4, 10_000))


class EliteBossPrizeKindsTests(unittest.TestCase):
    def boss_levels(self, result):
        return {
            int(copy['boss']): game.GAME_DATA_CATALOG.get_monster_definition(int(copy['boss'])).level
            for tab in result._hero_config().values() if isinstance(tab, dict)
            for copy in tab.get('maps', {}).values()
        }

    def test_the_weakest_boss_pays_12_kinds_and_the_strongest_20(self):
        kinds = game.FakeFlashSession._hero_copy_prize_kinds
        self.assertEqual((kinds(15), kinds(100), kinds(1), kinds(200)), (12, 20, 12, 20))

    def test_a_stronger_boss_never_pays_fewer_kinds(self):
        kinds = [game.FakeFlashSession._hero_copy_prize_kinds(level) for level in range(15, 101)]
        self.assertEqual(kinds, sorted(kinds))

    def test_every_elite_boss_always_drops_at_least_its_kinds_of_prize(self):
        result = sweeping_session()
        for boss_id, level in self.boss_levels(result).items():
            rows = result._hero_copy_boss_rows(boss_id, game.GAME_DATA_CATALOG.get_monster_definition(boss_id))
            kinds = {row['itemId'] for row in rows}
            self.assertGreaterEqual(len({r["itemId"] for r in rows if r["prob10000"] >= 10_000}), result._hero_copy_prize_kinds(level), boss_id)
            self.assertLessEqual(len(kinds), 20 + len(game.HERO_COPY_BOSS_EXTRA_DROPS.get(boss_id, ())) + 3, boss_id)

    def test_a_sweep_of_each_copy_brings_at_least_that_many_kinds(self):
        result = sweeping_session()
        levels = self.boss_levels(result)
        for tab in result._hero_config().values():
            for copy_id, copy in tab.get('maps', {}).items() if isinstance(tab, dict) else ():
                boss_id = int(copy['boss'])
                items = result._sweep_rewards_for_copy(int(copy_id), boss_id, 1)['items']
                wanted = result._hero_copy_prize_kinds(levels[boss_id])
                self.assertGreaterEqual(len({item['itemId'] for item in items}), wanted, boss_id)


if __name__ == '__main__':
    unittest.main()
