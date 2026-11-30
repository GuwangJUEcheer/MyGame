"""连斩: a player of level 100 or lower counts monsters of his level minus 15 or more; a higher player counts monsters of level 100 or more."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock
import sys
import time
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GAME_DATA_CATALOG

EDO_TENSEI_COPY_ID = 4
EDO_BOSS = 5_600_262
CARD_POOL = set(game.GAME_DATA_CATALOG.collection_card_candidates())


def counts(player_level, monster_level):
    session = game.FakeFlashSession
    player = SimpleNamespace(character=SimpleNamespace(level=player_level),
                             LIANZHAN_LOW_LEVEL_PLAYER_UP_TO=session.LIANZHAN_LOW_LEVEL_PLAYER_UP_TO,
                             LIANZHAN_LEVEL_MARGIN=session.LIANZHAN_LEVEL_MARGIN,
                             LIANZHAN_HIGH_LEVEL_MONSTER_FROM=session.LIANZHAN_HIGH_LEVEL_MONSTER_FROM)
    return game.FakeFlashSession._counts_for_lianzhan(player, monster_level)


class LianzhanTests(unittest.TestCase):
    def test_a_player_of_level_100_or_lower_counts_monsters_of_his_level_minus_15_or_more(self):
        self.assertEqual([counts(player, monster) for player, monster in ((45, 30), (45, 45), (45, 90), (100, 85), (100, 99), (10, 1))], [True] * 6)

    def test_a_player_of_level_100_or_lower_does_not_count_monsters_more_than_15_below(self):
        self.assertEqual([counts(player, monster) for player, monster in ((45, 29), (45, 1), (100, 84), (60, 20))], [False] * 4)

    def test_a_player_above_level_100_counts_monsters_of_level_100_or_more(self):
        self.assertEqual([counts(150, level) for level in (100, 101, 149, 170, 300)], [True] * 5)

    def test_a_player_above_level_100_does_not_count_weaker_monsters(self):
        self.assertEqual([counts(150, level) for level in (99, 80, 50, 1)] + [counts(101, 99)], [False] * 5)


class NinthTierTests(unittest.TestCase):
    def combo_session(self, count):
        result = rewards.session(1)
        for name in ('_advance_lianzhan_kill', '_refresh_lianzhan', '_lianzhan_config'):
            result.__dict__.pop(name, None)        # the shared session stubs the combo; these tests need the real one
        progression = result.store.state.progression
        progression.lianzhan_count = progression.lianzhan_best = progression.lianzhan_stage = progression.lianzhan_buff_expires_at = 0
        result.lianzhan_count, result.lianzhan_stage, result.lianzhan_last_kill_at = count, 0, 0.0
        result.lianzhan_buff_expires_at = 0.0
        for name in ('_send_lianzhan_stage', '_send_lianzhan_count', '_send_character_notice', '_schedule_combat_save'):
            setattr(result, name, Mock())
        return result

    def test_the_stage_is_one_per_hundred_kills_up_to_nine_at_900_and_stays_nine_at_1000(self):
        stages = {}
        for count in (99, 100, 899, 900, 999, 1_000):
            result = self.combo_session(count - 1)
            result._advance_lianzhan_kill()
            stages[count] = (result.lianzhan_count, result.lianzhan_stage)
        self.assertEqual(stages, {99: (99, 0), 100: (100, 1), 899: (899, 8), 900: (900, 9), 999: (999, 9), 1_000: (1_000, 9)})

    def test_the_count_stops_at_1000(self):
        result = self.combo_session(1_000)
        result._advance_lianzhan_kill()
        self.assertEqual(result.lianzhan_count, 1_000)

    def test_reaching_the_ninth_stage_announces_it_and_starts_the_buff(self):
        result = self.combo_session(899)
        result._advance_lianzhan_kill()
        self.assertEqual((result._send_lianzhan_stage.call_count, result.lianzhan_buff_expires_at > time.monotonic()), (1, True))

    def test_the_ninth_tier_has_its_interval_experience_and_text_like_the_others(self):
        config = CATALOG._decode_section(CATALOG.raw_etc['Lianzhan'])
        buff = CATALOG._decode_section(CATALOG._decode_section(CATALOG.raw_buff)['Lianzhan'])['900']
        self.assertEqual((config['interval']['9'], config['interval']['10'], config['exp']['9'], buff['buffName']),
                         (1_000, 1_000, 100, '九百连'))
        self.assertIn('550%', buff['buffDesc'])

    def test_the_ninth_tier_never_expires_faster_than_the_eighth(self):
        self.assertGreaterEqual(game.LIANZHAN_MIN_INTERVAL_MS[9], game.LIANZHAN_MIN_INTERVAL_MS[8])

    def test_its_icon_buff_picture_and_ring_exist(self):
        files = ['Skill/Skill_900_skill_9000009', 'Buff/Buff_Lianzhan_900', 'Effect/Effect_LianZhanGuanHuan_9']
        self.assertEqual([f for f in files if not (WWW / f'swf/{f}.swf').exists()], [])
        skills = CATALOG._decode_section(CATALOG.raw_skill_sections['900'])['skill']
        self.assertEqual(skills['9000009']['icon']['value']['swfName'], 'Skill_900_skill_9000009')

    def test_the_client_computes_the_buff_id_instead_of_looking_up_eight_constants(self):
        abc = next(blob for blob in abc_blobs((WWW / 'asset/MainLib.swf').read_bytes()) if class_method_bodies(blob, 'LianzhanHandler'))
        pool_integer = bytes([0xC0, 0xA8, 0xA5, 0x04])      # 9000000 as the constant pool stores it
        self.assertIn(pool_integer, abc)


class EdoTenseiBossCardTests(unittest.TestCase):
    def cards_dropped(self, copy_id):
        result = rewards.session(3)
        result.active_copy_id = copy_id
        drops = rewards.kill(result, EDO_BOSS, extras=True)
        return [drop for drop in drops if drop.item_id in CARD_POOL]

    def test_each_boss_of_the_edo_tensei_copy_drops_30_different_album_cards(self):
        cards = self.cards_dropped(EDO_TENSEI_COPY_ID)
        self.assertEqual((len(cards), len({card.item_id for card in cards})), (30, 30))

    def test_the_other_copies_do_not_drop_them(self):
        self.assertEqual(len(self.cards_dropped(3)), 0)


if __name__ == '__main__':
    unittest.main()
