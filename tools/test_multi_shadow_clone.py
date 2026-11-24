"""多重影分身之术: four clones of a quarter of the caster's attributes each, farming the four map corners, sharing the bag."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch
import json
import random
import socket
import tempfile
import time
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
SKILL = game.MULTI_SHADOW_CLONE_SKILL_ID
FLOORS = {                      # a map of four platforms, one in each quarter (the middle is x=700, y=300)
    1: game.FootholdState(1, 0, 100, 400, 100),
    2: game.FootholdState(2, 0, 500, 400, 500),
    3: game.FootholdState(3, 1000, 100, 1400, 100),
    4: game.FootholdState(4, 1000, 500, 1400, 500),
}
UPPER_LEFT, LOWER_LEFT, UPPER_RIGHT, LOWER_RIGHT = 0, 1, 2, 3
FLOOR_OF_ZONE = {UPPER_LEFT: 1, LOWER_LEFT: 2, UPPER_RIGHT: 3, LOWER_RIGHT: 4}


def synthetic_map():
    def below(x, y):
        candidates = [f for f in FLOORS.values() if f.left <= x <= f.right and f.y_at(x) >= y - 5]
        return min(candidates, key=lambda f: f.y_at(x), default=None)
    return SimpleNamespace(footholds=FLOORS, foothold_below=below, monster_path_next_edge=lambda a, b: None,
                           ground_position=lambda x, y, fh: (x, y, fh))


class SkillRecordTests(unittest.TestCase):
    def record(self):
        return CATALOG._decode_section(CATALOG.raw_skill_sections['000'])['skill']['0009031']['info']

    def test_it_cools_down_for_ten_seconds_costs_no_essence_and_needs_no_other_skill(self):
        record = self.record()
        self.assertEqual((record['cool_down']['cdBase'], record['consumeZqLevel'], record['open']['reqSkill']), (10, 0, 0))

    def test_it_is_still_learned_from_its_own_book(self):
        self.assertEqual(self.record()['open']['reqBook'], '6000131')

    def test_the_balance_table_says_four_clones_for_five_minutes_with_a_ten_second_cooldown_at_a_third_of_the_chakra(self):
        balance = game.PROJECT_SPECIAL_SKILL_BALANCE[SKILL]
        self.assertEqual((balance['clone_count'], balance['duration_ms'], balance['cooldown_ms'], balance['zq_cost']),
                         (4, 300_000, 10_000, 0))
        self.assertEqual(game.project_special_skill_mp_cost(SKILL, 1, 3_000), 1_000)
        self.assertEqual(game.project_special_skill_zq_cost(SKILL, 1), 0)

    def test_the_dismiss_skill_is_its_own_book_and_nearly_free_with_a_one_second_cooldown(self):
        record = CATALOG._decode_section(CATALOG.raw_skill_sections['000'])['skill']['0009034']['info']
        self.assertEqual((record['cool_down']['cdBase'], record['consumeZqLevel'], record['open']['reqBook']), (1, 0, '6000134'))
        self.assertEqual(game.PROJECT_SPECIAL_SKILL_BALANCE[game.DISMISS_SHADOW_CLONE_SKILL_ID]['cooldown_ms'], 1_000)

    def test_the_single_clone_skill_is_untouched(self):
        balance = game.PROJECT_SPECIAL_SKILL_BALANCE[game.SHADOW_CLONE_SKILL_ID]
        self.assertEqual((balance['clone_count'], balance['duration_ms'], balance['max_mp_percent'], balance['cooldown_ms']), (1, 300_000, 20, 10_000))

    def test_it_has_no_prerequisite_skill(self):
        self.assertEqual(game.FakeFlashSession._project_skill_prerequisite(SKILL), 0)

    def test_the_book_is_a_claimable_gift(self):
        gift_file = Path(__file__).resolve().parents[1] / 'save/activity_gifts.json'
        if not gift_file.exists():
            self.skipTest('no local save folder')
        gifts = {g['id']: g for g in json.loads(gift_file.read_text(encoding='utf-8'))['gifts']}
        self.assertEqual(gifts[6_100_040]['items'], [[6_000_131, 1]])


class CloneBehaviourTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        session.random = random.Random(2)
        session.current_map = synthetic_map()
        session.x, session.y = 700, 300
        session.character.foothold = 1
        session.monsters = {}
        session.drops = {}
        session.send_text = Mock()
        for name in ('send_original_packet', '_send_visible', '_send_stats', '_send_player_attack_info', '_broadcast_player_attack_info',
                     '_send_shadow_clone_buff_state', '_shenqi_status_payload', '_pvp_mode_payload', '_family_flag_identity_payload',
                     '_shadow_clone_spawn_payload', '_send_system_chat', '_send_inventory_add', '_send_inventory_update',
                     '_send_drop', '_mark_combat', '_record_world_boss_damage', '_record_xiulian_damage'):
            setattr(session, name, Mock(return_value=None))
        session._family_flag_identity_payload = Mock(return_value=None)
        session._current_max_hp = lambda: 4_000
        session._current_attack = lambda: 4_000
        session._current_defence = lambda: 2_000
        session._current_critical = lambda: 400
        session._current_evasion = lambda: 800
        session._current_attack_speed = lambda: 100
        session._current_walk_speed = lambda: 200
        session.character.ap_dex = 40
        self.store.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def monster(self, zone, object_id=None, hp=1_000_000):
        floor = FLOORS[FLOOR_OF_ZONE[zone]]
        x = (floor.left + floor.right) // 2
        monster = game.MonsterState(object_id=object_id or 9_000 + zone, template_id=5_300_146, x=x, y=floor.y_at(x),
                                    foothold=floor.foothold_id, max_hp=hp, hp=hp)
        self.session.monsters[monster.object_id] = monster
        return monster

    def spawn(self):
        self.assertTrue(self.session._spawn_shadow_clones(SKILL))
        return sorted(self.session.shadow_clones.values(), key=lambda clone: clone.actor_id)

    def test_four_clones_each_with_a_quarter_of_every_attribute_of_the_caster(self):
        clones = self.spawn()
        self.assertEqual((len(clones), all(c.guards_post for c in clones)), (4, True))
        for clone in clones:
            self.assertEqual((clone.max_hp, clone.hp, clone.attack, clone.defence, clone.critical, clone.evasion),
                             (1_000, 1_000, 1_000, 500, 100, 200))

    def test_the_clones_last_five_minutes(self):
        before = time.monotonic()
        for clone in self.spawn():
            self.assertAlmostEqual(clone.expires_at - before, 300, delta=5)

    def test_the_clones_hold_the_spot_where_the_skill_was_used(self):
        for clone in self.spawn():
            self.assertEqual((clone.anchor_x, clone.anchor_y), (700, 300))

    def test_the_four_clones_hold_the_four_directions_left_above_left_below_right_above_right_below(self):
        monsters = {zone: self.monster(zone) for zone in range(4)}       # upper left, lower left, upper right, lower right
        self.session.last_combat_target_monster_id = monsters[LOWER_RIGHT].object_id
        clones = self.spawn()
        self.assertEqual([(c.post_side, c.post_upper) for c in clones], [(-1, True), (-1, False), (1, True), (1, False)])
        for zone, clone in enumerate(clones):
            self.assertIs(self.session._shadow_clone_target(clone)[0], monsters[zone])

    def test_a_clone_whose_lane_is_empty_helps_on_its_own_side_and_never_crosses_over(self):
        lower_left = self.monster(LOWER_LEFT)
        upper_left_clone, lower_left_clone, upper_right_clone, lower_right_clone = self.spawn()
        self.assertIs(self.session._shadow_clone_target(upper_left_clone)[0], lower_left)
        self.assertIs(self.session._shadow_clone_target(lower_left_clone)[0], lower_left)
        self.assertIsNone(self.session._shadow_clone_target(upper_right_clone)[0])
        self.assertIsNone(self.session._shadow_clone_target(lower_right_clone)[0])

    def test_a_clone_ignores_monsters_beyond_its_roaming_radius_and_stays_put_when_there_are_none(self):
        clone = self.spawn()[0]
        near = self.monster(UPPER_LEFT, object_id=1)
        far = self.monster(UPPER_LEFT, object_id=2)
        far.x = clone.anchor_x + game.CLONE_ROAM_RADIUS + 50
        self.assertIs(self.session._shadow_clone_target(clone)[0], near)
        near.hp = 0
        self.assertIsNone(self.session._shadow_clone_target(clone)[0])

    def test_a_clone_ignores_monsters_too_far_above_or_below_its_post(self):
        clone = self.spawn()[0]
        monster = self.monster(UPPER_LEFT)
        monster.y = clone.anchor_y + game.CLONE_ROAM_HEIGHT + 50
        self.assertIsNone(self.session._shadow_clone_target(clone)[0])

    def test_the_single_clone_skill_still_follows_the_casters_target(self):
        target = self.monster(LOWER_RIGHT)
        self.monster(UPPER_LEFT)
        self.session.last_combat_target_monster_id = target.object_id
        self.assertTrue(self.session._spawn_shadow_clones(game.SHADOW_CLONE_SKILL_ID))
        (clone,) = self.session.shadow_clones.values()
        self.assertFalse(clone.guards_post)
        self.assertIs(self.session._shadow_clone_target(clone)[0], target)

    def test_what_a_clone_kills_goes_straight_into_the_casters_bag(self):
        monster = self.monster(UPPER_LEFT, hp=1)
        clone = self.spawn()[0]
        clone.x, clone.y, clone.foothold = monster.x - 100, monster.y, monster.foothold
        clone.next_action_at = clone.next_move_at = 0.0

        def die(killed, critical=False):
            killed.hp = 0
            self.session.drops[777] = game.DropState(object_id=777, item_id=16_000_016, x=killed.x, y=killed.y, quantity=3,
                                                     foothold=killed.foothold, owner_character_id=self.session.character.character_id)
            self.session.drops[778] = game.DropState(object_id=778, item_id=5_000, x=killed.x, y=killed.y, is_money=True,
                                                     foothold=killed.foothold, owner_character_id=self.session.character.character_id)
        self.session._handle_monster_killed = die
        money = self.store.state.money
        self.session._tick_shadow_clones(time.monotonic() + 5)
        held = {item.item_id: item.quantity for item in self.store.state.inventory.values()}
        self.assertEqual((held, self.store.state.money - money, self.session.drops), ({16_000_016: 3}, 5_000, {}))

    def test_with_a_full_bag_the_drop_stays_on_the_ground(self):
        self.store.state.bag_capacity = 0
        self.session.drops[1] = game.DropState(object_id=1, item_id=16_000_016, x=10, y=10, quantity=2, foothold=1,
                                               owner_character_id=self.session.character.character_id)
        self.session._collect_clone_loot(set())
        self.assertEqual((len(self.session.drops), len(self.store.state.inventory)), (1, 0))

    def test_drops_that_were_already_there_are_left_alone(self):
        self.session.drops[1] = game.DropState(object_id=1, item_id=16_000_016, x=10, y=10, quantity=2, foothold=1,
                                               owner_character_id=self.session.character.character_id)
        self.session._collect_clone_loot({1})
        self.assertEqual((len(self.session.drops), len(self.store.state.inventory)), (1, 0))

    def test_a_clone_hits_for_its_share_of_what_the_owner_would_deal_not_for_nothing_against_high_defence(self):
        monster = self.monster(UPPER_LEFT)
        clone = self.spawn()[0]
        clone.critical = 0
        self.session._player_hit_chance = lambda *args, **kwargs: 100
        self.session.random = random.Random(1)
        self.session._monster_stat = lambda monster, value, attribute: 3_000
        damage, critical = self.session._shadow_clone_monster_damage(clone, monster)
        owner_dexterity = clone.dexterity * 4
        self.assertEqual((damage, critical), ((4_000 - (3_000 - owner_dexterity // 2)) // 4, False))
        self.assertGreater(damage, 1)

    def test_knowing_a_clone_skill_brings_the_dismiss_skill_with_it_and_not_otherwise(self):
        self.session._grant_dismiss_clone_skill(send=False)
        self.assertNotIn(game.DISMISS_SHADOW_CLONE_SKILL_ID, self.store.state.skills)
        self.store.state.skills[SKILL] = game.SkillState(skill_id=SKILL)
        self.session._grant_dismiss_clone_skill(send=False)
        self.assertIn(game.DISMISS_SHADOW_CLONE_SKILL_ID, self.store.state.skills)

    def test_with_no_monster_to_fight_the_clones_do_not_move_at_all(self):
        clones = self.spawn()
        before = [(c.x, c.y, c.foothold) for c in clones]
        self.session._send_visible.reset_mock()
        now = time.monotonic()
        for step in range(50):
            self.session._tick_shadow_clones(now + step * 0.2)
        self.assertEqual([(c.x, c.y, c.foothold) for c in clones], before)
        self.session._send_visible.assert_not_called()

    def test_the_single_clone_with_no_chosen_target_ignores_monsters_far_from_its_owner(self):
        self.monster(UPPER_LEFT)
        far = self.monster(LOWER_RIGHT)
        far.x = self.session.x + game.CLONE_ROAM_RADIUS + 300
        self.session.monsters.pop(9_000 + UPPER_LEFT)
        self.assertTrue(self.session._spawn_shadow_clones(game.SHADOW_CLONE_SKILL_ID))
        (clone,) = self.session.shadow_clones.values()
        self.assertEqual(self.session._shadow_clone_target(clone), (None, None))

    def test_the_dismiss_skill_removes_every_clone(self):
        self.spawn()
        definition = CATALOG.get_skill_definition(game.DISMISS_SHADOW_CLONE_SKILL_ID)
        state = game.SkillState(skill_id=definition.skill_id)
        self.assertTrue(self.session._dismiss_shadow_clones(state, definition))
        self.assertEqual(self.session.shadow_clones, {})

    def test_the_dismiss_skill_with_no_clones_does_nothing_and_costs_nothing(self):
        definition = CATALOG.get_skill_definition(game.DISMISS_SHADOW_CLONE_SKILL_ID)
        state = game.SkillState(skill_id=definition.skill_id)
        self.session._send_character_notice = Mock()
        self.assertFalse(self.session._dismiss_shadow_clones(state, definition))
        self.session._send_character_notice.assert_called_once_with('当前没有分身。')

    def test_a_clone_that_takes_a_lethal_hit_is_gone(self):
        clones = self.spawn()
        clones[0].hp = 0
        self.session._tick_shadow_clones(time.monotonic())
        self.assertEqual(len(self.session.shadow_clones), 3)

    def test_all_clones_are_gone_after_five_minutes(self):
        self.spawn()
        self.session._tick_shadow_clones(time.monotonic() + 301)
        self.assertEqual(self.session.shadow_clones, {})


if __name__ == '__main__':
    unittest.main()
