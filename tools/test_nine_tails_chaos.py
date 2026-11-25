"""九尾之乱: Friday 20:00 in 木叶, the masked man comes alone (and calls a 大佛); he pays a pool of 30+ prizes."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
SWF_DIR = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/swf/Mob'
KONOHA = 100_000_000


class NineTailsChaosTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()
        cls.event = next(e for e in cls.catalog.scheduled_monster_events()
                         if game.MASKED_MAN_ID in e['mobs'])

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='nine-tails-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def test_the_event_brings_the_masked_man_alone_to_konoha(self):
        self.assertEqual((self.event['mobs'], self.event['maps']), ((game.MASKED_MAN_ID,), (KONOHA,)))

    def test_the_event_runs_on_fridays_at_eight_in_the_evening(self):
        self.assertEqual((self.event['day'], self.event['times']), (6, ((20, 0, 0),)))

    def test_the_masked_man_and_the_buddha_have_their_names_and_the_buddha_its_art(self):
        names = [self.catalog.get_monster_definition(t).name for t in (game.MASKED_MAN_ID, game.GREAT_BUDDHA_ID)]
        buddha_art = (SWF_DIR / f'Mob_{game.GREAT_BUDDHA_ID}.swf').exists() and (SWF_DIR / f'Mob_{game.GREAT_BUDDHA_ID}_info_portrait.swf').exists()
        self.assertEqual((names, buddha_art), (['【九尾之乱】面具男', '【九尾之乱】大佛'], True))

    def test_the_masked_man_casts_five_shields_and_the_buddha_is_no_boss(self):
        cast = {a.skill_id for a in self.catalog.get_monster_definition(game.MASKED_MAN_ID).attacks}
        buddha = self.catalog.get_monster_definition(game.GREAT_BUDDHA_ID)
        self.assertEqual(({9402, 9404, 9407, 9411, game.WATER_WALL_SKILL_ID} <= cast, buddha.boss), (True, False))
        self.assertIn(game.WATER_WALL_SKILL_ID, game.KAGE_SHIELD_SKILLS)

    def test_the_masked_man_calls_a_buddha_at_seventy_and_thirty_five_percent(self):
        rule = game.BOSS_SUMMONS[game.MASKED_MAN_ID]
        self.assertEqual((rule.hp_fractions, rule.templates), ((0.7, 0.35), (game.GREAT_BUDDHA_ID,)))

    def nine_tails_rows(self):
        definition = self.catalog.get_monster_definition(game.MASKED_MAN_ID)
        monster = game.MonsterState(template_id=game.MASKED_MAN_ID, max_hp=definition.max_hp, hp=0)
        return self.session._named_boss_extra_rows(monster, definition)

    def test_the_nine_tails_drops_fifty_money_bags_of_one_hundred_thousand(self):
        bags = [row['count'] for row in self.nine_tails_rows() if row.get('kind') == 'money']
        self.assertEqual(bags, [100_000] * 50)

    def test_the_pool_has_more_than_thirty_different_prizes(self):
        prizes = {row['itemId'] for row in self.nine_tails_rows() if 'itemId' in row}
        self.assertGreaterEqual(len(prizes), 30)

    def test_the_pool_has_soul_fusion_chests_and_potential_talismans(self):
        prizes = {row['itemId'] for row in self.nine_tails_rows() if 'itemId' in row}
        self.assertLessEqual({15_005_311, 11_010_100, 11_010_091, 16_000_178, 15_023_001}, prizes)

    def test_every_prize_is_a_real_item(self):
        ids = [i for i, *_ in game.NINE_TAILS_EXTRA_DROPS if i != game.MONEY_BAG]
        self.assertEqual([i for i in ids if self.catalog.get_item_definition(i) is None], [])


if __name__ == '__main__':
    unittest.main()
