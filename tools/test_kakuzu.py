"""角都 at Kage strength: four hearts as strong as he is, each with its own element's jutsu."""
from pathlib import Path
import socket
import tempfile
import sys
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
KAKUZU, KAGE = game.KAKUZU_BOSS_ID, 2_100_023
HEARTS = game.KAKUZU_HEART_IDS
FIRE_HEART, WATER_HEART, WIND_HEART, THUNDER_HEART = HEARTS
JUTSU = {
    FIRE_HEART: {1_001_001, 1_001_002, 1_001_003}, WATER_HEART: {2_001_001, 2_001_002, 2_001_003},
    WIND_HEART: {4_001_001, 4_001_002, 4_001_003}, THUNDER_HEART: {3_001_001, 3_001_002, 3_001_003},
}
ELEMENTS = {FIRE_HEART: 'fire', WATER_HEART: 'water', WIND_HEART: 'wind', THUNDER_HEART: 'thunder'}


class KakuzuTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()
        stage = cls.catalog.get_cultivation_stage('JieYin', 12)['attrs']
        cls.jieyin = {attribute['type']: attribute['value'] for attribute in stage.values()}

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='kakuzu-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session._is_wild_boss = lambda monster, definition: True
        self.session._spawn_second_phase_body = Mock()
        self.session._broadcast_scrolling_announcement = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def kakuzu(self, hp_fraction=1.0):
        definition = self.definition(KAKUZU)
        return game.MonsterState(template_id=KAKUZU, max_hp=definition.max_hp, hp=round(definition.max_hp * hp_fraction))

    def hit(self, monster, fraction):
        self.session._maybe_summon_for_boss(monster, round(monster.max_hp * fraction))
        monster.hp -= round(monster.max_hp * fraction)

    def test_he_has_the_strength_of_the_water_shadow(self):
        body, kage = self.definition(KAKUZU), self.definition(KAGE)
        self.assertEqual((body.level, body.max_hp, body.attack, body.defence), (85, kage.max_hp, kage.attack, kage.defence))

    def test_each_heart_is_exactly_as_strong_as_he_is(self):
        body = self.definition(KAKUZU)
        for heart in HEARTS:
            definition = self.definition(heart)
            self.assertEqual((definition.level, definition.max_hp, definition.attack, definition.defence, definition.evasion),
                             (body.level, body.max_hp, body.attack, body.defence, body.evasion), heart)

    def test_the_body_casts_the_jutsu_of_all_four_elements(self):
        skills = {attack.skill_id for attack in self.definition(KAKUZU).attacks}
        self.assertLessEqual(set().union(*JUTSU.values()), skills)

    def test_each_heart_casts_only_its_own_element(self):
        for heart, expected in JUTSU.items():
            skills = {attack.skill_id for attack in self.definition(heart).attacks}
            self.assertEqual(skills, expected | {8_000}, heart)

    def test_the_hearts_have_names_and_art(self):
        names = [self.definition(heart).name for heart in HEARTS]
        files = [(WWW / f'swf/Mob/Mob_{heart}{suffix}.swf').exists() for heart in HEARTS for suffix in ('', '_info_portrait')]
        self.assertEqual((names, all(files)), (['【角都分身】火之心', '【角都分身】水之心', '【角都分身】风之心', '【角都分身】雷之心'], True))

    def test_the_body_has_no_element_and_each_heart_has_its_own(self):
        elements = {heart: game.FakeFlashSession._monster_element(heart) for heart in HEARTS}
        self.assertEqual((game.FakeFlashSession._monster_element(KAKUZU), elements), (None, ELEMENTS))

    def notice(self, monster, noticed=True):
        self.session.monsters = getattr(self.session, 'monsters', {})
        self.session._update_notice_summon(monster, noticed)

    def test_he_calls_the_four_hearts_when_he_notices_a_player(self):
        self.notice(self.kakuzu())
        called = [call.args[0] for call in self.session._spawn_second_phase_body.call_args_list]
        self.assertEqual(called, list(HEARTS))

    def test_being_hit_alone_does_not_bring_them_out(self):
        monster = self.kakuzu()
        self.session._maybe_summon_for_boss(monster, round(monster.max_hp * 0.3))
        self.session._spawn_second_phase_body.assert_not_called()

    def test_nobody_in_sight_means_no_hearts(self):
        self.notice(self.kakuzu(), noticed=False)
        self.session._spawn_second_phase_body.assert_not_called()

    def test_they_come_only_once_while_he_keeps_a_target(self):
        monster = self.kakuzu()
        for _ in range(5):
            self.notice(monster)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 4)

    def test_they_come_again_after_he_lost_every_target_and_the_hearts_are_gone(self):
        monster = self.kakuzu()
        self.notice(monster)
        self.notice(monster, noticed=False)
        self.notice(monster)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 8)

    def test_they_do_not_come_again_while_a_heart_still_stands(self):
        monster = self.kakuzu()
        heart = game.MonsterState(template_id=FIRE_HEART, max_hp=100, hp=100)
        self.session.monsters = {1: heart}
        self.session._update_notice_summon(monster, True)
        self.session._spawn_second_phase_body.assert_not_called()

    def test_the_kage_level_ninjas_are_the_three_kages_and_the_akatsuki_pair(self):
        self.assertEqual(game.KAGE_LEVEL_BOSS_IDS, (2_100_022, 2_100_023, 2_100_024, KAKUZU, 2_100_026))

    def test_each_of_them_drops_twenty_more_cards(self):
        rows = self.session._kage_bonus_rows()
        self.assertEqual(len(rows), 20)
        self.assertEqual({row['count'] for row in rows}, {1})

    def test_hidan_is_at_kage_strength_like_kakuzu(self):
        hidan, body = self.definition(2_100_026), self.definition(KAKUZU)
        self.assertEqual((hidan.level, hidan.max_hp, hidan.attack, hidan.defence), (body.level, body.max_hp, body.attack, body.defence))

    def test_the_three_kages_have_the_values_of_their_rating(self):
        """The strength of 雷影, 水影 and 土影 is what their rating gives (docs/数值方案2, 附录 A); the 结印 values that used to be added on top are part of it."""
        sys.path.insert(0, str(Path(__file__).resolve().parent / 'balance_design'))
        import round2_model
        wanted = {row['id']: row for row in round2_model.all_bosses()}
        for template in (2_100_022, 2_100_023, 2_100_024):
            definition, row = self.definition(template), wanted[template]
            for got, expected in zip((definition.max_hp, definition.attack, definition.defence), (row['hp'], row['attack'], row['defence'])):
                self.assertLessEqual(abs(got - expected), max(2, expected * 1e-6), (template, got, expected))


if __name__ == '__main__':
    unittest.main()
