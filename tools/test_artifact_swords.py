"""神器战场: the 草薙剑 and the 真•草薙剑 each drop from their own boss, one of each on the server, lost on leaving the map."""
import socket
import tempfile
import unittest
import unittest.mock
from pathlib import Path
from unittest.mock import Mock, patch

import fake_flash_server as game
import gm_state

WAR_MAP = 501_000_000
KONOHA = 100_000_000
KUSANAGI, TRUE_KUSANAGI = game.KUSANAGI_SWORD_ITEM_ID, game.TRUE_KUSANAGI_SWORD_ITEM_ID
SWORD_BOSS_OF = {KUSANAGI: 2_200_006, TRUE_KUSANAGI: 2_200_012}


class SwordWarTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='sword-war-')
        root = Path(self.temp.name)
        self.gm = gm_state.GmStateStore(root / 'gm-state.json')
        self.gm_patch = patch.object(game, 'GM_STATE', self.gm)
        self.gm_patch.start()
        self.gm.start_event(game.ARTIFACT_WAR_EVENT_KEY, 3_600)        # the war is open
        accounts = game.AccountService(root / 'accounts.json', root / 'characters', root / 'absent-legacy.json')
        self.hub = game.MultiplayerHub(accounts)
        self.sessions = [self.player(accounts, root, name) for name in ('持剑人', '路过人')]

    def player(self, accounts, root, name):
        record = accounts.create_character(accounts.account_by_id(accounts.register(f'user_{name}'.encode().hex()[:24], 'test-only-password')['id']), name)
        connection, _ = socket.socketpair()
        store = game.SinglePlayerStore(root / f'{name}.json')
        session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=store, hub=self.hub)
        session._bind_character(record)
        session.character.level = 100
        session._warp_to_map(WAR_MAP, exact_position=(500, 500))
        session.entered_game = True
        for method in ('send_text', 'send_original_packet', '_send_native_server_message', '_broadcast_rare_event', '_send_visible',
                       '_send_inventory_clear', '_send_inventory_update', '_send_inventory_add'):
            setattr(session, method, Mock())
        self.hub.enter_world(session)
        return session

    def tearDown(self):
        for session in self.sessions:
            session._outbound_stop.set()
            session._outbound_queue.put(None)
            session.conn.close()
            session.store.flush_background_writes()
        self.gm_patch.stop()
        self.temp.cleanup()

    def kill(self, session, boss_id):
        definition = game.GAME_DATA_CATALOG.get_monster_definition(boss_id)
        session._handle_battlefield_monster_reward(game.MonsterState(template_id=boss_id, max_hp=1, hp=0), definition)

    def ground(self, item_id):
        return self.hub.artifact_wars[item_id].ground_drop_id

    def holds(self, session, item_id):
        return any(item.item_id == item_id for item in session.store.state.inventory.values())

    def pick_up(self, session, item_id):
        drop = session.drops[self.ground(item_id)]
        session._add_inventory_item(item_id, 1)
        session._claim_global_battle_drop(drop)
        session.drops.pop(drop.object_id, None)

    def test_each_boss_drops_its_own_sword_once(self):
        for item_id, boss_id in SWORD_BOSS_OF.items():
            self.kill(self.sessions[0], boss_id)
            first = self.ground(item_id)
            self.kill(self.sessions[0], boss_id)
            self.assertEqual((bool(first), self.ground(item_id) == first), (True, True), item_id)

    def test_a_boss_that_is_not_a_sword_boss_drops_no_sword(self):
        self.kill(self.sessions[0], 2_200_008)
        self.assertEqual([self.ground(item_id) for item_id in SWORD_BOSS_OF], [0, 0])

    def test_the_holder_loses_the_sword_on_leaving_the_map_and_it_falls_where_he_stood(self):
        holder = self.sessions[0]
        self.kill(holder, SWORD_BOSS_OF[KUSANAGI])
        self.pick_up(holder, KUSANAGI)
        self.assertEqual(self.hub.artifact_wars[KUSANAGI].holder_id, holder.character.character_id)
        holder._warp_to_map(KONOHA)
        state = self.hub.artifact_wars[KUSANAGI]
        self.assertEqual((state.holder_id, bool(state.ground_drop_id), self.holds(holder, KUSANAGI)), (0, True, False))

    def clock_packets_after_tick_with(self, seconds_left, ticks=1):
        holder = self.sessions[0]
        season_key = game.FakeFlashSession._artifact_war_phase()[2]
        holder.artifact_war_last_exp_at = game.time.monotonic()
        holder.send_text.reset_mock()
        with patch.object(game.FakeFlashSession, '_artifact_war_phase', staticmethod(lambda now=None: ('open', seconds_left, season_key))):
            for _ in range(ticks):
                holder._tick_artifact_war()
        clock = f'{game.op(game.ServerOpcode.OPEN_PVP_ACTION)}:8:'
        return [call.args[0] for call in holder.send_text.call_args_list if call.args[0].startswith(clock)]

    def test_the_countdown_over_the_head_waits_until_the_last_thirty_seconds(self):
        self.assertEqual(self.clock_packets_after_tick_with(game.WARFIELD_CLOCK_SECONDS + 1), [])

    def test_the_countdown_starts_once_with_the_seconds_left_when_thirty_remain(self):
        packets = self.clock_packets_after_tick_with(game.WARFIELD_CLOCK_SECONDS, ticks=3)
        self.assertEqual(packets, [f'{game.op(game.ServerOpcode.OPEN_PVP_ACTION)}:8:30'])

    def test_the_countdown_is_started_once_by_whatever_calls_it_in_the_last_thirty_seconds(self):
        holder = self.sessions[0]
        holder.send_text.reset_mock()
        holder._send_system_chat = Mock()
        for seconds_left in (3_000, 31, 30, 29):
            holder._show_warfield_clock_when_due(seconds_left, '神器战场')
        self.assertEqual(([call.args[0] for call in holder.send_text.call_args_list], holder._send_system_chat.call_args_list),
                         ([f'{game.op(game.ServerOpcode.OPEN_PVP_ACTION)}:8:30'], [unittest.mock.call('神器战场即将关闭，30秒后将被传送出去。')]))

    def test_when_the_war_ends_the_holder_keeps_the_sword_for_seven_days(self):
        holder = self.sessions[0]
        self.kill(holder, SWORD_BOSS_OF[KUSANAGI])
        self.pick_up(holder, KUSANAGI)
        self.gm.stop_event(game.ARTIFACT_WAR_EVENT_KEY)
        holder._tick_artifact_war()
        state = self.hub.artifact_wars[KUSANAGI]
        week = game.ARTIFACT_OWNERSHIP_SECONDS
        self.assertEqual((state.winner_id == holder.character.character_id, week - 5 <= state.ownership_expires_at - game.time.time() <= week),
                         (True, True))
        holder._warp_to_map(KONOHA)
        self.assertTrue(self.holds(holder, KUSANAGI))

    def test_a_sword_in_the_bag_of_someone_who_has_no_right_to_it_is_taken_away(self):
        stranger = self.sessions[1]
        stranger._add_inventory_item(TRUE_KUSANAGI, 1)
        stranger._expire_artifact_ownership()
        self.assertFalse(self.holds(stranger, TRUE_KUSANAGI))

    def test_the_holder_and_the_winner_keep_theirs(self):
        holder = self.sessions[0]
        self.kill(holder, SWORD_BOSS_OF[TRUE_KUSANAGI])
        self.pick_up(holder, TRUE_KUSANAGI)
        holder._expire_artifact_ownership()
        self.assertTrue(self.holds(holder, TRUE_KUSANAGI))

    def test_the_bosses_have_no_fixed_damage_and_a_hit_of_theirs_is_no_longer_two_life(self):
        fixed = [game.GAME_DATA_CATALOG.get_monster_definition(boss).fixed_damage for boss in range(2_200_006, 2_200_013)]
        victim = self.sessions[1]
        boss = game.MonsterState(object_id=9_999, template_id=SWORD_BOSS_OF[KUSANAGI], max_hp=1_000, hp=1_000)
        victim.monsters = {boss.object_id: boss}
        victim.character.level = 150
        victim.character.hp = victim.character.max_hp
        before = victim.character.hp
        victim._apply_server_monster_damage(boss, attack_action=30, attack_skill_id=8000)
        self.assertEqual((fixed, before - victim.character.hp > 2), ([0] * 7, True))


class PhaseTests(unittest.TestCase):
    def test_the_war_is_open_for_one_hour_from_eight_in_the_evening(self):
        wednesday = game.datetime(2026, 11, 25)
        phases = [game.FakeFlashSession._artifact_war_phase(wednesday.replace(hour=hour, minute=minute))[0]
                  for hour, minute in ((19, 59), (20, 0), (20, 59), (21, 0))]
        self.assertEqual(phases, ['closed', 'open', 'open', 'closed'])


if __name__ == '__main__':
    unittest.main()
