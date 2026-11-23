"""尾兽来袭: one of the nine tailed beasts at random each round, gathering a 尾兽玉 that hits the whole map."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch
import random
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
BEASTS = game.TAIL_BEAST_EVENT_TEMPLATES
NINE_TAILS = BEASTS[-1]
ONE_TAIL = BEASTS[0]
SECONDS = game.TAIL_BEAST_BOMB_CHARGE_SECONDS


class TailBeastEventDataTests(unittest.TestCase):
    def event(self):
        return next(e for e in CATALOG.scheduled_monster_events() if e['groupId'] == 7)

    def test_the_event_lists_all_nine_beasts_and_picks_one_not_all(self):
        event = self.event()
        self.assertEqual((event['mobs'], event['spawnAll'], event['spawnCount']), (BEASTS, False, 1))

    def test_the_event_is_still_sunday_afternoon_in_konoha(self):
        event = self.event()
        self.assertEqual((event['maps'], event['day'], event['times']), ((100_000_000,), 1, ((14, 0, 0),)))

    def test_the_nine_are_the_one_to_nine_tails_in_order(self):
        names = [CATALOG.get_monster_definition(template).name for template in BEASTS]
        for number, name in zip('一二三四五六七八九', names):
            self.assertIn(f'{number}尾', name)

    def test_every_beast_has_the_bomb_skill_in_its_attack_list(self):
        for template in BEASTS:
            self.assertIn(game.TAIL_BEAST_BOMB_SKILL, [a.skill_id for a in CATALOG.get_monster_definition(template).attacks], template)

    def test_the_kill_notice_names_the_beast_and_the_text_says_it_is_random(self):
        self.assertIn('#boss#', self.event()['killNotice'])
        description = CATALOG._decode_section(CATALOG.raw_etc['HuoDongAndFuBen'])['19']['desc']
        self.assertIn('随机', description)


def body_height(template):
    """The tallest animation box of the monster, in pixels."""
    raw = CATALOG.raw_mobs[str(template)]
    record = raw if isinstance(raw, dict) else CATALOG._decode_section(raw)
    return max(
        frame['rb']['y'] - frame['lt']['y']
        for animation in ('stand', 'move', 'attack1', 'hit1')
        for frame in (record.get(animation) or {}).values()
        if isinstance(frame, dict) and 'lt' in frame and 'rb' in frame
    )


class TailBeastSizeTests(unittest.TestCase):
    def test_every_beast_stands_as_tall_as_the_one_tail_or_taller(self):
        one_tail = body_height(ONE_TAIL)
        for template in BEASTS:
            self.assertGreaterEqual(body_height(template), one_tail * 0.9, template)

    def test_the_nine_tails_is_the_biggest_of_them(self):
        heights = {template: body_height(template) for template in BEASTS}
        self.assertEqual(max(heights, key=heights.get), NINE_TAILS)
        self.assertGreaterEqual(heights[NINE_TAILS], 450)


class RoundChoiceTests(unittest.TestCase):
    def test_the_same_round_always_brings_the_same_beast(self):
        pick = game.FakeFlashSession._random_boss_of_round
        self.assertEqual({pick(game.TAIL_BEAST_EVENT_KEY, '2026-11-22:14', BEASTS) for _ in range(20)}.__len__(), 1)

    def test_over_many_rounds_every_beast_comes(self):
        pick = game.FakeFlashSession._random_boss_of_round
        self.assertEqual({pick(game.TAIL_BEAST_EVENT_KEY, f'round-{n}', BEASTS) for n in range(300)}, set(BEASTS))


class BombTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.sessions = []
        self.session = self.player(1)
        self.session.world_state = SimpleNamespace(scheduled_object_ids={game.TAIL_BEAST_EVENT_KEY: set()})
        self.session.random = random.Random(4)
        self.session._broadcast_server_monster_action = Mock()
        self.session._broadcast_tail_beast_bomb_cast = Mock()

    def tearDown(self):
        for session in self.sessions:
            session.store.flush_background_writes()
            session._outbound_stop.set()
            session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def player(self, character_id, hp=1_000):
        store = game.SinglePlayerStore(Path(self.temp.name) / f'player{character_id}.json')
        session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=store)
        session.entered_game = True
        session.character.character_id = character_id
        session.character.hp = hp
        session.character.level = 100        # level 70 and up is never spared by a monster
        session.sent = []
        session.send_text = session.sent.append
        for name in ('send_original_packet', '_send_stats', '_send_system_chat', '_schedule_combat_save', '_mark_combat',
                     '_send_player_dead_box', '_send_visible'):
            setattr(session, name, Mock())
        session._current_max_hp = lambda: 1_000
        session._current_damage_reduce = lambda: 0
        session._is_damage_invincible = lambda: False
        session._cap_damage_with_death_protection = lambda damage: damage
        session._try_izanagi_revive = lambda: False
        self.sessions.append(session)
        return session

    def beast(self, template=NINE_TAILS, hp=100, event=True):
        monster = game.MonsterState(object_id=5_700_001, template_id=template, max_hp=100, hp=hp)
        self.session.monsters = {monster.object_id: monster}
        if event:
            self.session.world_state.scheduled_object_ids[game.TAIL_BEAST_EVENT_KEY] = {monster.object_id}
        return monster

    def test_the_first_bomb_is_scheduled_a_few_seconds_after_the_beast_appears(self):
        monster = self.beast()
        self.session._tick_tail_beast_bombs(100.0, [self.session])
        low, high = game.TAIL_BEAST_BOMB_FIRST_DELAY_SECONDS
        self.assertTrue(100 + low <= monster.bomb_next_at <= 100 + high and monster.bomb_detonate_at == 0)

    def test_when_the_time_comes_the_beast_gathers_and_everyone_gets_a_warning_and_a_countdown(self):
        other = self.player(2)
        monster = self.beast()
        monster.bomb_next_at = 100.0
        self.session._broadcast_tail_beast_bomb_cast = game.FakeFlashSession._broadcast_tail_beast_bomb_cast.__get__(self.session)
        with patch.object(self.session, '_broadcast_server_monster_action'):
            self.session._tick_tail_beast_bombs(100.0, [self.session, other])
        countdown = f'{game.op(game.ServerOpcode.MAI)}:1:%d:{SECONDS}:true'
        self.assertEqual((monster.bomb_detonate_at, monster.attack_animation_until), (100.0 + SECONDS, 100.0 + SECONDS))
        for listener in (self.session, other):
            self.assertEqual([p for p in listener.sent if p.startswith(f'{game.op(game.ServerOpcode.MAI)}:1:')],
                             [countdown % 1, countdown % 2])
            self.assertIn('尾兽玉', listener._send_system_chat.call_args.args[0])

    def test_before_the_five_seconds_are_up_nobody_is_hurt(self):
        monster = self.beast()
        monster.bomb_detonate_at = 105.0
        self.session._tick_tail_beast_bombs(104.9, [self.session])
        self.assertEqual(self.session.character.hp, 1_000)

    def test_the_bomb_takes_a_share_of_everyones_life_that_grows_with_the_tail_number(self):
        shares = {}
        for template in BEASTS:
            self.session.character.hp = 1_000
            monster = self.beast(template)
            monster.bomb_detonate_at = 105.0
            self.session._tick_tail_beast_bombs(105.0, [self.session])
            shares[template] = 1_000 - self.session.character.hp
        self.assertEqual(list(shares.values()), [350, 400, 450, 500, 550, 600, 650, 700, 750])

    def test_the_whole_map_is_hit_even_a_player_far_away(self):
        far = self.player(2)
        far.x = 99_999
        monster = self.beast()
        monster.bomb_detonate_at = 105.0
        self.session._tick_tail_beast_bombs(105.0, [self.session, far])
        self.assertEqual((self.session.character.hp, far.character.hp), (250, 250))

    def test_each_player_sees_the_explosion_with_the_bomb_skill_on_them(self):
        monster = self.beast()
        monster.bomb_detonate_at = 105.0
        self.session._tick_tail_beast_bombs(105.0, [self.session])
        packet = self.session._send_visible.call_args.args[0]
        self.assertEqual(packet.split(':')[:5], [str(game.op(game.ServerOpcode.DAMAGE_PLAYER)), '1', str(game.TAIL_BEAST_BOMB_SKILL), 'false', '750'])

    def test_damage_reduction_lowers_it_and_invincibility_removes_it(self):
        reduced, safe = self.player(2), self.player(3)
        reduced._current_damage_reduce = lambda: 40
        safe._is_damage_invincible = lambda: True
        monster = self.beast()
        monster.bomb_detonate_at = 105.0
        self.session._tick_tail_beast_bombs(105.0, [reduced, safe])
        self.assertEqual((reduced.character.hp, safe.character.hp), (1_000 - 450, 1_000))

    def test_a_player_the_bomb_kills_gets_the_death_box_and_a_dead_player_is_left_alone(self):
        weak, dead = self.player(2, hp=300), self.player(3, hp=0)
        monster = self.beast()
        monster.bomb_detonate_at = 105.0
        self.session._tick_tail_beast_bombs(105.0, [weak, dead])
        self.assertEqual((weak.character.hp, weak._send_player_dead_box.called, dead._send_stats.called), (0, True, False))

    def test_after_it_goes_off_the_next_bomb_is_scheduled_sooner_when_the_beast_is_hurt(self):
        healthy, hurt = self.beast(hp=100), None
        healthy.bomb_detonate_at = 105.0
        self.session._tick_tail_beast_bombs(105.0, [self.session])
        normal = healthy.bomb_next_at - 105.0
        hurt = self.beast(hp=40)
        hurt.bomb_detonate_at = 105.0
        self.session._tick_tail_beast_bombs(105.0, [self.session])
        enraged = hurt.bomb_next_at - 105.0
        self.assertTrue(game.TAIL_BEAST_BOMB_INTERVAL_SECONDS[0] <= normal <= game.TAIL_BEAST_BOMB_INTERVAL_SECONDS[1]
                        and game.TAIL_BEAST_BOMB_ENRAGED_INTERVAL_SECONDS[0] <= enraged <= game.TAIL_BEAST_BOMB_ENRAGED_INTERVAL_SECONDS[1])
        self.assertEqual(healthy.bomb_detonate_at + hurt.bomb_detonate_at, 0)

    def test_an_ordinary_boss_of_the_same_kind_in_the_field_never_bombs(self):
        monster = self.beast(event=False)
        monster.bomb_next_at = 100.0
        self.session._tick_tail_beast_bombs(100.0, [self.session])
        self.assertEqual((monster.bomb_detonate_at, self.session.sent), (0, []))

    def test_the_beasts_own_animation_is_played_when_it_gathers(self):
        monster = self.beast()
        monster.bomb_next_at = 100.0
        self.session._tick_tail_beast_bombs(100.0, [self.session])
        self.session._broadcast_tail_beast_bomb_cast.assert_called_once()


if __name__ == '__main__':
    unittest.main()
