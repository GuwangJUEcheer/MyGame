"""晓组织出没: a random 晓 member in a random map several times a day, announced to everyone."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch
import socket
import tempfile
import time
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
KEY = game.AKATSUKI_EVENT_KEY
NEW_IDS = tuple(range(2_100_148, 2_100_153))
NEW_NAMES = ('角都', '飞段', '大蛇丸', '小南·式纸', '宇智波鼬·晓')
FACE_BOSSES = (2_100_150, 2_100_151, 2_100_152)


def event(group=13):
    return next(e for e in CATALOG.scheduled_monster_events() if e['groupId'] == group)


class AkatsukiDataTests(unittest.TestCase):
    def test_the_five_new_members_are_bosses_with_their_names_levels_and_skills(self):
        for template, name in zip(NEW_IDS, NEW_NAMES):
            definition = CATALOG.get_monster_definition(template)
            self.assertEqual((definition.name, definition.boss, 186 <= definition.level <= 192), (f'【BOSS】{name}', True, True), template)
            casts = any(game.FakeFlashSession._attack_element(a.skill_id) for a in definition.attacks)
            self.assertTrue(casts, template)

    def test_the_three_model_bosses_have_their_art_and_the_two_painted_ones_use_the_fire_temples(self):
        missing = [f for t in FACE_BOSSES for f in (f'swf/Mob/Mob_{t}.swf', f'swf/Mob/Mob_{t}_info_portrait.swf') if not (WWW / f).exists()]
        self.assertEqual(missing, [])
        for template, source in ((2_100_148, 2_100_025), (2_100_149, 2_100_026)):
            record = CATALOG._decode_section(CATALOG.raw_mobs[str(template)])
            self.assertIn(f'Mob_{source}', str(record['stand']))

    def test_they_pay_like_the_story_bosses_of_their_level(self):
        for template, level in game.AKATSUKI_BOSS_LEVELS.items():
            self.assertEqual(game.FIELD_BOSS_REWARDS[template], next(r for floor, r in game.STORY_BOSS_REWARD_BY_TIER if level >= floor))

    def test_the_event_runs_seven_times_a_day_for_half_an_hour_in_eleven_maps(self):
        row = event()
        self.assertEqual((len(row['times']), row['duration'], len(row['maps']), row['day'], row['spawnAll']),
                         (7, 1_800, 11, 0, False))

    def test_the_candidates_are_the_five_new_and_eleven_earlier_members(self):
        mobs = event()['mobs']
        self.assertEqual((len(mobs), set(NEW_IDS) <= set(mobs), len(set(mobs))), (16, True, 16))
        for template in mobs:
            self.assertTrue(CATALOG.get_monster_definition(template).boss, template)

    def test_the_event_key_is_the_one_the_server_uses_for_group_13(self):
        self.assertEqual(KEY, 'monster-event:13')
        self.assertIn(KEY, game.RANDOM_BOSS_EVENTS)


class RandomRoundTests(unittest.TestCase):
    def test_every_member_and_every_map_comes_over_many_rounds(self):
        row = event()
        pick = game.FakeFlashSession._random_boss_of_round
        self.assertEqual({pick(KEY, f'round-{n}', row['mobs']) for n in range(600)}, set(row['mobs']))
        maps = set()
        for n in range(300):
            session = game.FakeFlashSession.__new__(game.FakeFlashSession)
            maps |= set(session._event_round_maps(KEY, row['maps'], f'round-{n}', row['id']))
        self.assertEqual(maps, set(row['maps']))


class AnnouncementTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        session.world_state = SimpleNamespace(scheduled_rounds={}, scheduled_object_ids={})
        session._broadcast_scrolling_announcement = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def announce(self, round_key, key=KEY):
        row = event(13 if key == KEY else 7)
        self.session._announce_random_boss_round(key, round_key, tuple(row['mobs']), (row['maps'][0],))

    def test_a_round_is_announced_once_with_the_boss_and_the_map(self):
        self.announce('r1')
        self.announce('r1')
        self.session._broadcast_scrolling_announcement.assert_called_once()
        text = self.session._broadcast_scrolling_announcement.call_args.args[0]
        boss = CATALOG.get_monster_definition(game.FakeFlashSession._random_boss_of_round(KEY, 'r1', tuple(event()['mobs'])))
        self.assertTrue(text.startswith('【晓组织出没】') and boss.name in text and CATALOG.map_names[event()['maps'][0]] in text, text)

    def test_the_next_round_is_announced_again(self):
        self.announce('r1')
        self.announce('r2')
        self.assertEqual(self.session._broadcast_scrolling_announcement.call_count, 2)

    def test_the_tail_beast_event_is_announced_the_same_way(self):
        self.announce('r1', game.TAIL_BEAST_EVENT_KEY)
        self.assertIn('【尾兽来袭】', self.session._broadcast_scrolling_announcement.call_args.args[0])

    def test_the_boss_of_either_event_counts_as_a_random_event_boss(self):
        monster = game.MonsterState(object_id=5_700_010, template_id=2_100_148)
        self.assertFalse(self.session._is_random_event_boss(monster))
        for key in game.RANDOM_BOSS_EVENTS:
            self.session.world_state.scheduled_object_ids = {key: {5_700_010}}
            self.assertTrue(self.session._is_random_event_boss(monster), key)

    def test_a_player_on_another_map_still_hears_the_announcement_when_a_round_starts(self):
        self.session.character.map_id = 999
        self.session.line_id = 1
        with patch.object(game.FakeFlashSession, '_scheduled_occurrence',
                          return_value=(True, 100, 'round-x', time.time() - 5, time.time() + 1_000)):
            with patch.object(game.GM_STATE, 'active_event', return_value=None):
                self.session._sync_monster_activity_events(time.time(), publish=False)
        texts = [call.args[0] for call in self.session._broadcast_scrolling_announcement.call_args_list]
        self.assertEqual(sorted(text.split('】')[0] + '】' for text in texts), ['【尾兽来袭】', '【晓组织出没】'])


class BonusDropTests(unittest.TestCase):
    BOSS = 2_100_113

    def kill(self, during_event):
        result = rewards.session(1)
        result.world_state = SimpleNamespace(scheduled_object_ids={KEY: {2001}} if during_event else {}, scheduled_rounds={})
        return rewards.kill(result, self.BOSS, extras=True)

    def test_the_boss_of_a_round_drops_twenty_more_money_bags_ten_more_bags_and_thirty_more_cards(self):
        normal, event = self.kill(False), self.kill(True)
        bags = lambda drops: sum(1 for d in drops if d.is_money and d.item_id == game.FIVE_KAGE_MONEY_BAG_GOLD)
        yuanbao = lambda drops: sum(1 for d in drops if d.item_id == game.YUANBAO_BAG_ID)
        cards = set(CATALOG.collection_card_candidates())
        album = lambda drops: sum(1 for d in drops if d.item_id in cards)
        self.assertEqual((bags(event) - bags(normal), yuanbao(event) - yuanbao(normal), album(event) - album(normal)),
                         (game.RANDOM_EVENT_BONUS_MONEY_BAGS, game.RANDOM_EVENT_BONUS_YUANBAO_BAGS, game.RANDOM_EVENT_BONUS_CARDS))

    def test_it_also_drops_forty_more_kinds_of_prize(self):
        normal, event = self.kill(False), self.kill(True)
        self.assertGreaterEqual(len({d.item_id for d in event if not d.is_money}) - len({d.item_id for d in normal if not d.is_money}),
                                game.RANDOM_EVENT_BONUS_PRIZE_KINDS // 2)

    def test_the_same_boss_met_outside_a_round_drops_no_bonus(self):
        self.assertLess(len(self.kill(False)), len(self.kill(True)))

    def test_the_copy_completion_prizes_are_forty_times(self):
        self.assertEqual(game.COPY_REWARD_MULTIPLIER, 40)


if __name__ == '__main__':
    unittest.main()
