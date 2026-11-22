"""Five shield ninjutsu: self buffs with their own mechanic and animation, five-element counters, and the level 25 / 50 rules."""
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


class ShieldTestCase(unittest.TestCase):
    """The live data and a bare session."""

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
        self.session.character.level = 100       # level 70 and up is never spared by a monster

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



class ShieldNinjutsuTests(ShieldTestCase):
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


# Attacks of every element: the first skill of each class (and 黄泉沼 for earth); 8000 is the plain hit.
FIRE_ATTACK, WATER_ATTACK, THUNDER_ATTACK, WIND_ATTACK, EARTH_ATTACK, PLAIN_HIT = 1_001_001, 2_001_001, 3_001_001, 4_001_001, 3_120, 8_000
BROKEN_BY = {FIRE: WATER_ATTACK, WATER: EARTH_ATTACK, THUNDER: WIND_ATTACK, WIND: FIRE_ATTACK, EARTH: THUNDER_ATTACK}
BEATS = {FIRE: WIND_ATTACK, WATER: FIRE_ATTACK, THUNDER: EARTH_ATTACK, WIND: THUNDER_ATTACK, EARTH: WATER_ATTACK}


class ShieldCounterTests(ShieldTestCase):
    """The five-element counters and the level 25 / 50 rules."""

    def shield(self, skill_id, level=1):
        definition = self.catalog.get_skill_definition(skill_id)
        self.session._apply_timed_skill_buff(
            buff_type=game.COMBAT_BUFF_TYPE_BY_EFFECT[definition.effect_type], skill_id=skill_id, skill_level=level,
            value_percent=definition.effect_value(1), duration_ms=definition.effect_duration_ms(1))

    def live(self):
        return [payload['skill_id'] for _, payload in self.session._live_shields()]

    def test_each_shield_is_broken_by_its_own_counter_element(self):
        for skill_id, attack in BROKEN_BY.items():
            self.store.state.active_skill_buffs.clear()
            self.shield(skill_id)
            self.session._resolve_shield_counters(attack)
            self.assertEqual(self.live(), [], skill_id)

    def test_the_other_elements_and_the_plain_hit_do_not_break_it(self):
        for skill_id in BROKEN_BY:
            for attack in {FIRE_ATTACK, WATER_ATTACK, THUNDER_ATTACK, WIND_ATTACK, EARTH_ATTACK, PLAIN_HIT} - {BROKEN_BY[skill_id]}:
                self.store.state.active_skill_buffs.clear()
                self.shield(skill_id)
                self.session._resolve_shield_counters(attack)
                self.assertEqual(self.live(), [skill_id], (skill_id, attack))

    def test_a_shield_resists_the_element_it_beats(self):
        for skill_id, attack in BEATS.items():
            self.store.state.active_skill_buffs.clear()
            self.shield(skill_id)
            self.assertEqual(self.session._resolve_shield_counters(attack), 30, skill_id)

    def test_a_shield_above_level_fifty_holds_against_its_counter_and_cuts_the_hit(self):
        self.shield(FIRE, level=51)
        reduction = self.session._resolve_shield_counters(WATER_ATTACK)
        self.assertEqual((self.live(), reduction), ([FIRE], 50))

    def test_level_fifty_exactly_is_still_broken(self):
        self.shield(FIRE, level=50)
        self.session._resolve_shield_counters(WATER_ATTACK)
        self.assertEqual(self.live(), [])

    def test_above_level_twenty_five_a_live_shield_blocks_control(self):
        self.shield(EARTH, level=26)
        self.session._apply_timed_skill_buff(buff_type=game.CombatBuffType.STUN, skill_id=1, skill_level=1, value_percent=0, duration_ms=5_000)
        self.assertFalse(self.session._has_active_skill_buff(game.CombatBuffType.STUN))

    def test_at_level_twenty_five_control_still_lands(self):
        self.shield(EARTH, level=25)
        self.session._apply_timed_skill_buff(buff_type=game.CombatBuffType.STUN, skill_id=1, skill_level=1, value_percent=0, duration_ms=5_000)
        self.assertTrue(self.session._has_active_skill_buff(game.CombatBuffType.STUN))

    def test_a_broken_shield_no_longer_blocks_control(self):
        self.shield(FIRE, level=26)
        self.session._resolve_shield_counters(WATER_ATTACK)
        self.session._apply_timed_skill_buff(buff_type=game.CombatBuffType.SLOW, skill_id=1, skill_level=1, value_percent=50, duration_ms=5_000)
        self.assertTrue(self.session._has_active_skill_buff(game.CombatBuffType.SLOW))

    def test_a_monster_hit_with_the_counter_element_breaks_the_shield(self):
        self.shield(FIRE)
        definition = self.catalog.get_monster_definition(1_000_059)
        monster = game.MonsterState(template_id=1_000_059, max_hp=definition.max_hp, hp=definition.max_hp)
        self.session._monster_is_active = lambda monster: True
        self.session._apply_server_monster_damage(monster, attack_action=50, attack_skill_id=2_001_001, attack_skill_level=1)
        self.assertEqual(self.live(), [])


class JutsuElementTests(ShieldTestCase):
    """Every class jutsu has an element: 火克风, 风克雷, 雷克土, 土克水, 水克火; levels 25 and 50 change the rules."""

    def factor(self, attack, level, target):
        return game.FakeFlashSession._element_damage_factor(attack, level, target)

    def test_a_jutsu_deals_more_to_the_element_it_beats(self):
        pairs = (('wind', 'thunder'), ('water', 'fire'), ('fire', 'wind'), ('thunder', 'earth'), ('earth', 'water'))
        self.assertEqual([self.factor(attack, 1, target) for attack, target in pairs], [1.3] * 5)

    def test_a_jutsu_deals_less_to_the_element_that_beats_it(self):
        pairs = (('thunder', 'wind'), ('fire', 'water'), ('wind', 'fire'), ('earth', 'thunder'), ('water', 'earth'))
        self.assertEqual([self.factor(attack, 1, target) for attack, target in pairs], [0.7] * 5)

    def test_other_pairs_and_unelemental_hits_are_neutral(self):
        self.assertEqual([self.factor('fire', 1, 'thunder'), self.factor('fire', 1, 'fire'), self.factor(None, 1, 'fire'),
                          self.factor('fire', 1, None)], [1.0] * 4)

    def test_above_level_fifty_a_countered_jutsu_counters_instead(self):
        self.assertEqual((self.factor('thunder', 50, 'wind'), self.factor('thunder', 51, 'wind')), (0.7, 1.3))

    def test_a_jutsu_of_any_level_keeps_its_advantage(self):
        self.assertEqual((self.factor('wind', 1, 'thunder'), self.factor('wind', 99, 'thunder')), (1.3, 1.3))

    def test_the_four_jobs_have_their_own_elements(self):
        elements = {}
        for job in (100, 200, 300, 400):
            self.session.character.job = job
            elements[job] = self.session._own_element()
        self.assertEqual(elements, {100: 'fire', 200: 'water', 300: 'thunder', 400: 'wind'})

    def test_a_live_shield_gives_its_element_over_the_job(self):
        self.session.character.job = 400
        definition = self.catalog.get_skill_definition(FIRE)
        self.session._apply_timed_skill_buff(buff_type=game.COMBAT_BUFF_TYPE_BY_EFFECT[definition.effect_type], skill_id=FIRE,
                                             skill_level=1, value_percent=35, duration_ms=20_000)
        self.assertEqual(self.session._own_element(), 'fire')

    def test_monsters_take_the_element_of_their_jutsu(self):
        elements = {template: game.FakeFlashSession._monster_element(template)
                    for template in (game.KISAME_BOSS_ID, 1_000_059, 1_000_061, 2_100_022, 2_100_023, 2_100_024, 1_000_045)}
        self.assertEqual(elements, {game.KISAME_BOSS_ID: 'water', 1_000_059: 'water', 1_000_061: 'water', 2_100_022: 'thunder',
                                    2_100_023: 'water', 2_100_024: 'earth', 1_000_045: None})

    def learn(self, skill_id, level):
        self.store.state.skills[skill_id] = game.SkillState(skill_id=skill_id, level=level)

    def test_above_level_twenty_five_a_jutsu_ignores_control(self):
        self.learn(4_001_001, 26)
        self.assertTrue(self.session._jutsu_ignores_control(4_001_001))

    def test_at_level_twenty_five_a_jutsu_is_still_stopped_by_control(self):
        self.learn(4_001_001, 25)
        self.assertFalse(self.session._jutsu_ignores_control(4_001_001))

    def test_a_plain_hit_never_ignores_control(self):
        self.learn(8_000, 99)
        self.assertFalse(self.session._jutsu_ignores_control(8_000))


    def damage_taken(self, job, attack_skill_id):
        """The HP a hit of a weak monster takes from a player of this job (no evasion, no critical)."""
        self.session.character.job = job
        self.session.character.hp = self.session._current_max_hp()
        self.session._roll_combat_rate = lambda value: False
        self.session._monster_is_active = lambda monster: True
        definition = self.catalog.get_monster_definition(1_000_012)
        monster = game.MonsterState(template_id=1_000_012, max_hp=definition.max_hp, hp=definition.max_hp)
        before = self.session.character.hp
        self.session._apply_server_monster_damage(monster, attack_action=50, attack_skill_id=attack_skill_id, attack_skill_level=1)
        return before - self.session.character.hp

    def test_a_water_jutsu_hurts_a_fire_player_more_than_a_wind_player(self):
        fire, wind = self.damage_taken(100, 2_001_001), self.damage_taken(400, 2_001_001)
        self.assertGreater(fire, wind)

    def test_a_water_jutsu_hits_a_wind_player_and_a_jobless_one_alike(self):
        self.assertEqual(self.damage_taken(0, 2_001_001), self.damage_taken(400, 2_001_001))

    def test_a_plain_hit_ignores_the_element_of_the_player(self):
        self.assertEqual(self.damage_taken(0, 8_000), self.damage_taken(100, 8_000))


if __name__ == '__main__':
    unittest.main()
