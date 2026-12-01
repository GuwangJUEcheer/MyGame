"""仙法螺旋手里剑: the eighth 手里剑 stage; it needs 仙人模式 active and 9,999 手里剑木桩, and its mastery fills at 100,000."""
from pathlib import Path
from unittest.mock import Mock, patch
import random
import socket
import tempfile
import unittest

import fake_flash_server as game
import sage_mode

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
STAKE = 16_000_032


class StageDataTests(unittest.TestCase):
    def test_there_are_eight_stages_and_the_last_is_the_sage_rasen_shuriken(self):
        self.assertEqual(CATALOG.cultivation_max_stage('AnQi'), game.AN_QI_MAX_STAGE)
        self.assertEqual(CATALOG.get_cultivation_stage('AnQi', 8)['name'], '仙法螺旋手里剑')

    def test_the_breakthrough_costs_9999_stakes_and_always_succeeds_once_paid(self):
        stage_up = CATALOG.get_cultivation_stage('AnQi', 8)['stageUp']
        self.assertEqual((stage_up['needItemId'], stage_up['needItemCnt'], stage_up['prob'], stage_up.get('fakeItemId')),
                         (STAKE, 9_999, 100, None))

    def test_every_level_fills_at_100000_and_hits_harder_than_the_rasen_shuriken(self):
        levels = CATALOG.get_cultivation_stage('AnQi', 8)['levels']
        old = CATALOG.get_cultivation_stage('AnQi', 7)['levels']
        for level in '1234':
            self.assertEqual(levels[level]['master_max'], 100_000)
            self.assertGreater(levels[level]['atk_rate'], old[level]['atk_rate'])

    def test_the_stage_8_skin_names_exist_for_the_client(self):
        import sys
        sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
        from patch_tsuchikage_model import read_swf
        import zlib
        swf = (WWW / 'swf/UIBmp/UIBmp_ShouLiJian_stage8.swf').read_bytes()
        body = zlib.decompress(swf[8:])
        for key in ('29', '30', '31', '32'):
            self.assertIn(f'UIBmp_ShouLiJian_stage8_{key}'.encode(), body)
        self.assertNotIn(b'stage7', body)


class SessionCase(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.random = random.Random(1)
        s.sent, s.chat = [], []
        s.send_text = s.sent.append
        s._send_system_chat = s.chat.append
        for name in ('_send_stats', '_send_all_stats', '_broadcast_rare_event', '_send_inventory_clear', '_send_inventory_update'):
            setattr(s, name, Mock())
        progression = self.store.state.progression
        progression.stages['手里剑'] = 7
        progression.stages['手里剑:等级'] = 4
        progression.stage_progress['手里剑'] = 5_000
        progression.stage_progress['手里剑:祝福'] = 0
        self.store.state.inventory.clear()
        s._add_inventory_item_in_stacks(STAKE, 9_999)
        self.store.state.money = 10 ** 9
        s.character.zq = 10 ** 9

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def break_through(self):
        self.session.handle_an_qi(f'{game.op(game.ClientOpcode.AN_QI)}:{game.op(game.CultivationRequestAction.STAGE_UP_OR_AUTO)}')

    def stage(self):
        return self.store.state.progression.stages['手里剑']

    def activate_sage_mode(self):
        progression = self.store.state.progression
        progression.stages[sage_mode.LEVEL_KEY] = 1
        progression.stage_progress[sage_mode.ACTIVE_KEY] = 1


class BreakthroughTests(SessionCase):
    def test_without_the_sage_mode_active_there_is_no_breakthrough(self):
        self.break_through()
        self.assertEqual((self.stage(), self.session._inventory_item_quantity(STAKE)), (7, 9_999))
        self.assertTrue(any('仙人模式' in line for line in self.session.chat))

    def test_having_learned_the_mode_is_not_enough_it_must_be_on(self):
        self.activate_sage_mode()
        self.store.state.progression.stage_progress[sage_mode.ACTIVE_KEY] = 0
        self.break_through()
        self.assertEqual(self.stage(), 7)

    def test_with_the_mode_on_and_9999_stakes_the_stage_is_reached_and_the_stakes_are_spent(self):
        self.activate_sage_mode()
        self.break_through()
        self.assertEqual((self.stage(), self.session._inventory_item_quantity(STAKE)), (8, 0))

    def test_short_of_stakes_nothing_happens_even_with_the_mode_on(self):
        self.activate_sage_mode()
        self.session._consume_inventory_quantity(STAKE, 1)
        self.break_through()
        self.assertEqual((self.stage(), self.session._inventory_item_quantity(STAKE)), (7, 9_998))

    def test_the_last_stage_trains_with_a_mastery_that_fills_at_100000(self):
        self.store.state.progression.stages['手里剑'] = 8
        self.assertEqual(self.session._an_qi_mastery(8, 4)[1], 100_000)

    def test_there_is_no_stage_after_the_ninth(self):
        self.activate_sage_mode()
        self.store.state.progression.stages['手里剑'] = 8
        self.store.state.progression.stage_progress['手里剑'] = 100_000
        self.break_through()
        self.assertEqual(self.stage(), 8)


class ThrowTests(SessionCase):
    """What a thrown 仙法螺旋手里剑 does: 5x attack on the hit, then 5x attack every second for 6 seconds, only with 仙人模式 on."""
    ATTACK = 1_000

    def setUp(self):
        super().setUp()
        s = self.session
        self.store.state.progression.stages['手里剑'] = 8
        self.store.state.progression.stage_progress['手里剑:开启'] = 1
        self.monster = game.MonsterState(object_id=2001, max_hp=10 ** 9, hp=10 ** 9)
        s.monsters = {2001: self.monster}
        s._current_attack = lambda: self.ATTACK
        s._player_hit_chance = lambda *args: 100
        s._apply_copy_damage_rules = lambda monster, damage: damage
        s._send_visible = self.sent_visible = Mock()
        for name in ('_record_world_boss_damage', '_record_xiulian_damage', '_send_an_qi_state', '_handle_monster_killed'):
            setattr(s, name, Mock())
        s.hub = None

    def throw(self):
        targets = ['0'] * 15 + ['2001']
        self.session._apply_an_qi_damage(':'.join([str(game.op(game.ClientOpcode.PLAYER_ATTACK)), *targets]))

    def lost(self):
        return 10 ** 9 - self.monster.hp

    def test_the_hit_does_five_times_the_attack(self):
        self.activate_sage_mode()
        self.throw()
        self.assertEqual(self.lost(), 5 * self.ATTACK)

    def test_each_second_after_the_hit_takes_five_times_the_attack_again(self):
        self.activate_sage_mode()
        self.throw()
        start = self.monster.skill_statuses['poison']['next_tick_at'] - 1.0
        for second in range(1, 7):
            self.session._tick_monster_skill_statuses(start + second)
        self.assertEqual(self.lost(), 30 * self.ATTACK)

    def test_without_the_sage_mode_it_throws_as_the_rasen_shuriken(self):
        self.throw()
        stage_seven = CATALOG.get_cultivation_stage('AnQi', 7)['levels']['4']['atk_rate']
        self.assertEqual((self.lost(), self.monster.skill_statuses), (self.ATTACK * stage_seven // 100, {}))


if __name__ == '__main__':
    unittest.main()
