"""Boss death/AI packet ordering and event rewards; never touches player saves."""
import contextlib
import io
import struct
import threading
import time
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game
from test_monster_rewards import session, kill


def combat_session():
    result = session()
    result.entered_game = True
    result.wire_mode = 'original'
    result.monster_motion_signatures = {}
    result.pending_monster_hits = {}
    result.current_map = None
    result._monster_world_sessions = lambda: [result]
    result._is_dead = lambda: False
    result.shadow_clones = {}
    result._reset_boss_teleport_lock()
    result._boss_teleport_lock_exempt = lambda: False
    del result._clear_boss_teleport_locks_after_kill
    result.packets = []
    result.send_original_packet = lambda opcode, body: result.packets.append((opcode, body))
    result._apply_server_monster_damage = Mock()
    result._apply_server_monster_damage_to_clone = Mock()
    result._record_world_boss_damage = Mock()
    result._record_xiulian_damage = Mock()
    return result


def boss(result, mid=2200019, object_id=2001):
    monster = game.MonsterState(object_id=object_id, template_id=mid,
                               max_hp=100, hp=100, base_max_hp=100)
    result.monsters[object_id] = monster
    return monster


class BossLifecycleTests(unittest.TestCase):
    def test_dead_removed_or_replaced_monster_cannot_animate_or_damage(self):
        for state in ('dead', 'respawning', 'removed', 'replaced'):
            result = combat_session()
            monster = boss(result)
            if state == 'dead':
                monster.hp = 0
            elif state == 'respawning':
                monster.respawn_at = time.monotonic() + 30
            elif state == 'removed':
                result.monsters.clear()
            else:
                result.monsters[monster.object_id] = game.MonsterState()
            result._broadcast_server_monster_attack(monster, result)
            result._broadcast_server_monster_move(monster, 500, 441, 100)
            result._broadcast_server_monster_teleport(monster, 500, 441, 1)
            result._broadcast_server_monster_action(monster, 30)
            clone = SimpleNamespace(actor_id=42, hp=10, x=435, y=441)
            result.shadow_clones[42] = clone
            result._broadcast_server_monster_attack_clone(monster, result, clone)
            self.assertEqual(result.packets, [], state)
            result._apply_server_monster_damage.assert_not_called()
            result._apply_server_monster_damage_to_clone.assert_not_called()
            # Call the real damage receivers too; these must reject stale state.
            game.FakeFlashSession._apply_server_monster_damage(
                result, monster, attack_action=30)
            self.assertEqual(game.FakeFlashSession._apply_server_monster_damage_to_clone(
                result, monster, result, clone, attack_action=30, attack_skill_id=0), 0)

    def test_living_boss_still_sends_native_attack_and_settles_damage(self):
        result = combat_session()
        monster = boss(result)
        result._broadcast_server_monster_attack(monster, result)
        self.assertEqual(len(result.packets), 2)
        opcode, body = result.packets[-1]
        self.assertEqual(opcode, game.ServerOpcode.MOVE_MONSTER)
        self.assertEqual(body[0], 1)
        self.assertEqual(struct.unpack_from('<i', body, 1)[0], monster.object_id)
        result._apply_server_monster_damage.assert_called_once()

    def test_concurrent_ai_finishes_before_kill_packet_and_never_after_it(self):
        result = combat_session()
        monster = boss(result)
        entered, release, kill_started = threading.Event(), threading.Event(), threading.Event()
        original_choose = result._choose_monster_attack
        def choose(value, *, skills_only=False):
            entered.set()
            if not release.wait(3):
                raise AssertionError('attack was not released')
            return original_choose(value, skills_only=skills_only)
        result._choose_monster_attack = choose
        events, errors = [], []
        result.send_original_packet = lambda opcode, body: events.append('action')
        original_send = result._send_visible
        def send(message):
            if message.startswith(f'{game.op(game.ServerOpcode.KILL_MONSTER)}:'):
                events.append('kill')
            original_send(message)
        result._send_visible = send
        # Two players share the hub lock, not either socket's combat lock.
        hub = SimpleNamespace(lock=threading.RLock())
        result.hub = hub
        killer = combat_session()
        killer.hub = hub
        killer.monsters = result.monsters
        killer.world_state = result.world_state
        killer._send_visible = send
        hub.sessions_by_character = {1: result, 2: killer}
        hub.persist_boss_respawn = Mock()
        hub.allocate_drop_id = Mock(side_effect=iter(range(1, 20)))
        def attack():
            try:
                result._broadcast_server_monster_attack(monster, result)
            except Exception as error:
                errors.append(error)
        def defeat():
            try:
                kill_started.set()
                with hub.lock:
                    monster.hp = 0
                    killer._handle_monster_killed(monster)
            except Exception as error:
                errors.append(error)
        attacker = threading.Thread(target=attack)
        killer_thread = threading.Thread(target=defeat)
        with contextlib.redirect_stdout(io.StringIO()):
            attacker.start()
            self.assertTrue(entered.wait(3))
            killer_thread.start()
            self.assertTrue(kill_started.wait(3))
            release.set()
            attacker.join(3)
            killer_thread.join(3)
        self.assertFalse(attacker.is_alive() or killer_thread.is_alive())
        self.assertEqual(errors, [])
        self.assertIn('kill', events)
        self.assertNotIn('action', events[events.index('kill') + 1:])
        result._broadcast_server_monster_attack(monster, result)
        self.assertEqual(events[-1], 'kill')

    def test_death_is_paid_once_and_force_removal_is_bounded(self):
        result = combat_session()
        monster = boss(result)
        monster.hp = 0
        with contextlib.redirect_stdout(io.StringIO()):
            result._handle_monster_killed(monster)
            first_rewards = list(result.drops.values())
            result._handle_monster_killed(monster)
        result._grant_experience.assert_called_once()
        self.assertEqual(list(result.drops.values()), first_rewards)
        initial_removals = len(result.messages)
        deadline = monster.remove_at
        with patch.object(game.time, 'monotonic', return_value=deadline + .01):
            result._refresh_monster_if_due()
            result._refresh_monster_if_due()
        self.assertEqual(len(result.messages), initial_removals + 1)
        self.assertEqual(result.messages[-1], f'{game.op(game.ServerOpcode.KILL_MONSTER)}:2001:0')
        self.assertGreater(monster.respawn_at, deadline)

    def test_respawn_clears_pending_removal_and_remains_attackable(self):
        result = combat_session()
        monster = boss(result)
        monster.hp = 0
        monster.respawn_at = time.monotonic() - 1
        monster.remove_at = time.monotonic() + 5
        result._roll_elite_affixes = lambda definition: ()
        result._roll_wild_boss_frenzy = lambda *args: None
        result._refresh_monster_if_due()
        self.assertTrue(result._monster_is_active(monster))
        self.assertEqual(monster.remove_at, 0)
        self.assertTrue(result.messages[-1].startswith(f'{game.op(game.ServerOpcode.SPAWN_MONSTER)}:'))

    def test_simultaneous_player_skill_hits_cannot_leave_negative_hp_or_double_rewards(self):
        result = combat_session()
        monster = boss(result)
        gate, release = threading.Event(), threading.Event()
        calls = []
        def calculate(*args, **kwargs):
            calls.append(1)
            gate.set()
            if not release.wait(3):
                raise AssertionError('damage not released')
            return 100, False
        result._calculate_player_damage = calculate
        skill = SimpleNamespace(damage_percent=lambda level: 100, skill_id=0)
        errors = []
        def hit():
            try:
                result._apply_direct_skill_damage([monster], skill, 1)
            except Exception as error:
                errors.append(error)
        threads = [threading.Thread(target=hit) for _ in range(2)]
        with contextlib.redirect_stdout(io.StringIO()):
            threads[0].start()
            self.assertTrue(gate.wait(3))
            threads[1].start()
            release.set()
            for thread in threads:
                thread.join(3)
        self.assertEqual(errors, [])
        self.assertEqual(monster.hp, 0)
        self.assertEqual(len(calls), 1)
        result._grant_experience.assert_called_once()

    def test_dead_boss_releases_map_lock_and_late_marks_cannot_restart_countdown(self):
        result = combat_session()
        monster = boss(result)
        result._mark_boss_combat(monster)
        self.assertGreater(result._boss_teleport_lock_remaining(), 0)
        monster.hp = 0
        self.assertEqual(result._boss_teleport_lock_remaining(), 0)
        for _ in range(5):
            result._mark_boss_combat(monster)
            result._broadcast_server_monster_attack(monster, result)
            self.assertFalse(result._reject_boss_locked_map_change())
        self.assertEqual(result.last_boss_fight_at, 0)

    def test_dead_boss_unlocks_all_fighters_but_not_a_different_living_boss(self):
        result, other = combat_session(), combat_session()
        monster = boss(result)
        living = boss(result, 2200020, 2002)
        other.monsters = result.monsters
        hub = SimpleNamespace(lock=threading.RLock(), sessions_by_character={1: result, 2: other})
        result.hub = other.hub = hub
        result._mark_boss_combat(monster)
        other._mark_boss_combat(living)
        monster.hp = 0
        result._clear_boss_teleport_locks_after_kill(monster)
        self.assertEqual(result._boss_teleport_lock_remaining(), 0)
        self.assertGreater(other._boss_teleport_lock_remaining(), 0)

    def test_transform_removes_old_body_once_and_only_eight_tails_pays(self):
        result = combat_session()
        event = next(e for e in game.GAME_DATA_CATALOG.scheduled_monster_events()
                     if e.get('changeInitialTemplateId') == 2200049)
        monster = boss(result, 2200049)
        result._scheduled_monster_event_for_instance = lambda value: (event, 'monster-event:9')
        result._configure_monster_variant = Mock()
        result._monster_spawn_payload = lambda value: f'spawn:{value.object_id}:{value.template_id}'
        result._mark_boss_combat(monster)
        monster.hp = 0
        with contextlib.redirect_stdout(io.StringIO()):
            result._handle_monster_killed(monster)
            result._handle_monster_killed(monster)
        self.assertEqual(len(result.monsters), 1)
        transformed = next(iter(result.monsters.values()))
        self.assertEqual(transformed.template_id, 6000001)
        self.assertEqual(result.messages.count(f'{game.op(game.ServerOpcode.KILL_MONSTER)}:2001:0'), 1)
        self.assertEqual(result.drops, {})
        self.assertEqual(result._boss_teleport_lock_remaining(), 0)
        self.assertTrue(result._monster_is_active(transformed))
        transformed.hp = 0
        with contextlib.redirect_stdout(io.StringIO()):
            result._handle_monster_killed(transformed)
        self.assertEqual(len(result.drops), 3)
        self.assertIn(1210210, {d.item_id for d in result.drops.values()})

    def test_eight_tails_pool_always_has_one_day_card_bag_and_level_matched_equipment(self):
        catalog = game.GAME_DATA_CATALOG
        for seed in range(40):
            drops = kill(session(seed), 6000001)
            self.assertEqual(len(drops), 3)
            self.assertTrue(all(not d.is_money for d in drops))
            self.assertEqual(sum(d.item_id == 1210210 for d in drops), 1)
            self.assertEqual(sum(11000277 <= d.item_id <= 11000282 for d in drops), 1)
            equipment = [d for d in drops if d.item_id != 1210210
                         and catalog.is_equipment_item(d.item_id)]
            self.assertEqual(len(equipment), 1)
            self.assertEqual(equipment[0].aptitude, 4)
            self.assertEqual(catalog.get_item_definition(equipment[0].item_id).required_level, 100)
        self.assertEqual(game._transform_card_lifetime_seconds(1210210), 86400)
        self.assertEqual(game._transform_card_lifetime_seconds(1210411), 0)

    def test_every_pain_body_drops_ten_money_bags_and_all_six_reward_categories(self):
        for mid in range(2200019, 2200027):
            drops = kill(session(), mid)
            money = [drop for drop in drops if drop.is_money]
            items = [drop for drop in drops if not drop.is_money]
            self.assertEqual([drop.item_id for drop in money], [10000] * 10, mid)
            self.assertEqual(len(items), 6, mid)
            self.assertTrue(all(drop.quantity == 1 for drop in items), mid)
            for item_id in (16000053, 15009003, 16000016, 16000035):
                self.assertEqual(sum(drop.item_id == item_id for drop in items), 1, mid)
            self.assertEqual(sum(11000277 <= drop.item_id <= 11000282 for drop in items), 1, mid)
            jade = game.GAME_DATA_CATALOG.special_drop_candidates('boss_jade_level1', mid)
            self.assertEqual(sum(drop.item_id in jade for drop in items), 1, mid)

    def test_acquired_killer_bee_card_has_real_one_day_expiry(self):
        result = session()
        result.store.state.bag_capacity = 20
        result.store.state.transform_card_collection = []
        result.pending_equipment_pickups = set()
        with patch.object(game.time, 'time', return_value=1800000000):
            card, created = result._add_inventory_item(1210210, 1)
        self.assertTrue(created)
        self.assertEqual(card.expires_at, 1800086400)
        self.assertIs(result.store.state.inventory[card.slot], card)


if __name__ == '__main__':
    unittest.main(verbosity=2)
