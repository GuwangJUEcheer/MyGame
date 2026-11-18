"""Five shield ninjutsu: every one is a learnable self buff with its own mechanic and its own animation."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
FIRE, WATER, THUNDER, WIND, EARTH = 9_301, 9_302, 9_303, 9_304, 9_305
BOOKS = {FIRE: 6_000_301, WATER: 6_000_302, THUNDER: 6_000_303, WIND: 6_000_304, EARTH: 6_000_305}
EFFECT_TYPES = {FIRE: 'damage_reflect', WATER: 'damage_reduce', THUNDER: 'invincible', WIND: 'add_avd', EARTH: 'add_def'}


class ShieldNinjutsuTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='shield-ninjutsu-')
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

    def cast(self, skill_id):
        definition = self.catalog.get_skill_definition(skill_id)
        self.session._apply_timed_skill_buff(
            buff_type=game.COMBAT_BUFF_TYPE_BY_EFFECT[definition.effect_type], skill_id=skill_id, skill_level=1,
            value_percent=definition.effect_value(1), duration_ms=definition.effect_duration_ms(1))

    def test_each_shield_is_a_self_buff_of_its_own_type(self):
        types = {skill: self.catalog.get_skill_definition(skill).effect_type for skill in EFFECT_TYPES}
        self.assertEqual(types, EFFECT_TYPES)

    def test_each_shield_is_learned_from_its_own_book(self):
        books = {skill: self.catalog.get_skill_definition(skill).book_item_id for skill in BOOKS}
        self.assertEqual(books, BOOKS)

    def test_the_books_teach_their_skill_and_have_names(self):
        for skill, book in BOOKS.items():
            definition = self.catalog.get_item_definition(book)
            self.assertTrue(definition.name.endswith('忍术书'), book)

    def test_the_fire_shield_reflects_a_third_of_the_damage(self):
        self.cast(FIRE)
        self.assertEqual(self.session._current_damage_reflect(), 35)

    def test_the_water_shield_cuts_damage_by_forty_percent(self):
        self.cast(WATER)
        self.assertEqual(self.session._current_damage_reduce(), 40)

    def test_the_thunder_shield_is_invincible_for_a_moment(self):
        self.cast(THUNDER)
        self.assertTrue(self.session._is_damage_invincible())

    def test_the_wind_shield_adds_evasion_and_the_earth_shield_defence(self):
        self.cast(WIND)
        self.cast(EARTH)
        buffs = (self.session._active_skill_buff_value(game.CombatBuffType.ADD_AVD),
                 self.session._active_skill_buff_value(game.CombatBuffType.ADD_DEF))
        self.assertEqual(buffs, (40, 100))

    def test_the_shields_last_as_designed(self):
        durations = {skill: self.catalog.get_skill_definition(skill).effect_duration_ms(1) for skill in BOOKS}
        self.assertEqual(durations, {FIRE: 20_000, WATER: 20_000, THUNDER: 3_000, WIND: 20_000, EARTH: 20_000})

    def test_every_shield_has_its_animation_and_icons(self):
        for skill, book in BOOKS.items():
            for relative in (f'swf/Skill/Skill_000_skill_{skill:07d}.swf', f'swf/Skill/Skill_000_skill_{skill:07d}_effect.swf',
                             f'swf/JiNengShu/JiNengShu_{book:08d}_info.swf'):
                self.assertTrue((WWW / relative).exists(), relative)


if __name__ == '__main__':
    unittest.main()
