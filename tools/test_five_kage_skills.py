"""The five Kage's own skills: shields that cut damage, a stun, a poison and 尘遁·原界剥离's instant kill."""
from pathlib import Path
import socket
import tempfile
import time
import unittest
from unittest.mock import patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
WATER, THUNDER, FIRE, WIND, EARTH = 2_100_070, 2_100_071, 2_100_072, 2_100_073, 2_100_075
SHUKAKU = 2_100_074
SAND_BURIAL, SAND_SHIELD, SAND_SHURIKEN, DUST_SHIELD, DUST_CUBE, TITAN_FIST, LIGHTNING_ARMOR, ACID_MIST = range(9_401, 9_409)
KAGE_SKILLS = {
    WATER: {ACID_MIST}, THUNDER: {LIGHTNING_ARMOR}, FIRE: {8_201, TITAN_FIST},
    WIND: {SAND_BURIAL, SAND_SHIELD, SAND_SHURIKEN}, SHUKAKU: {SAND_BURIAL}, EARTH: {DUST_SHIELD, DUST_CUBE, 3_120},
}


class FiveKageSkillTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='kage-skills-')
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

    def monster(self, template_id, **statuses):
        definition = self.catalog.get_monster_definition(template_id)
        monster = game.MonsterState(template_id=template_id, max_hp=definition.max_hp, hp=definition.max_hp)
        monster.skill_statuses.update(statuses)
        return monster

    def test_the_skills_have_their_effect_types(self):
        types = {skill: self.catalog.get_skill_definition(skill).effect_type for skill in range(9_401, 9_409)}
        self.assertEqual(types, {SAND_BURIAL: 'stun', SAND_SHIELD: 'damage_reduce', SAND_SHURIKEN: 'attack', DUST_SHIELD: 'damage_reduce',
                                 DUST_CUBE: 'attack', TITAN_FIST: 'attack', LIGHTNING_ARMOR: 'add_atk', ACID_MIST: 'poison'})

    def test_the_sand_wave_stuns_for_three_seconds(self):
        self.assertEqual(self.catalog.get_skill_definition(SAND_BURIAL).effect_duration_ms(1), 3_000)

    def test_each_kage_casts_his_own_skills(self):
        for template, expected in KAGE_SKILLS.items():
            skills = {attack.skill_id for attack in self.catalog.get_monster_definition(template).attacks}
            self.assertLessEqual(expected, skills, template)

    def test_the_animations_and_icons_exist(self):
        files = [f'swf/Skill/Skill_000_skill_{skill:07d}.swf' for skill in range(9_401, 9_409)]
        files += [f'swf/Skill/Skill_000_skill_{skill:07d}_{"effect" if skill in (9_402, 9_404, 9_407) else "hit_0"}.swf'
                  for skill in range(9_401, 9_409)]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    def test_a_shield_skill_puts_its_status_on_the_kage(self):
        monster = self.monster(EARTH)
        game.FakeFlashSession._activate_copy_monster_buff(monster, DUST_SHIELD, time.monotonic())
        status = monster.skill_statuses['copy_damage_reduce']
        self.assertEqual((status['value'], round(status['expires_at'] - time.monotonic())), (90.0, 8))

    def test_the_lightning_armour_raises_his_attack(self):
        monster = self.monster(THUNDER)
        game.FakeFlashSession._activate_copy_monster_buff(monster, LIGHTNING_ARMOR, time.monotonic())
        self.assertEqual(monster.skill_statuses['copy_add_atk']['value'], 50.0)

    def test_the_dust_shield_lets_a_tenth_of_the_damage_through(self):
        monster = self.monster(EARTH, copy_damage_reduce={'value': 90.0, 'expires_at': time.monotonic() + 5})
        self.assertEqual(game.FakeFlashSession._apply_kage_shield(monster, 1_000), 100)

    def test_an_expired_shield_lets_everything_through(self):
        monster = self.monster(EARTH, copy_damage_reduce={'value': 90.0, 'expires_at': time.monotonic() - 1})
        self.assertEqual(game.FakeFlashSession._apply_kage_shield(monster, 1_000), 1_000)

    def test_other_monsters_do_not_get_the_shield(self):
        monster = self.monster(2_100_023, copy_damage_reduce={'value': 90.0, 'expires_at': time.monotonic() + 5})
        self.assertEqual(game.FakeFlashSession._apply_kage_shield(monster, 1_000), 1_000)

    def weak_player(self, defence, evasion, invincible=False):
        self.session._current_defence = lambda: defence
        self.session._current_evasion = lambda: evasion
        self.session._is_damage_invincible = lambda: invincible

    def test_the_cube_kills_a_player_whose_defence_and_evasion_are_below_his_attack(self):
        self.weak_player(100_000, 50_000)
        self.assertTrue(self.session._dust_release_kills(self.monster(EARTH), DUST_CUBE, 700_000))

    def test_the_cube_does_not_kill_a_player_with_enough_defence_and_evasion(self):
        self.weak_player(600_000, 150_000)
        self.assertFalse(self.session._dust_release_kills(self.monster(EARTH), DUST_CUBE, 700_000))

    def test_the_sum_is_what_counts_not_either_alone(self):
        self.weak_player(400_000, 400_000)
        self.assertTrue(self.session._dust_release_kills(self.monster(EARTH), DUST_CUBE, 900_000))
        self.assertFalse(self.session._dust_release_kills(self.monster(EARTH), DUST_CUBE, 700_000))

    def test_no_other_skill_kills_at_once(self):
        self.weak_player(0, 0)
        self.assertFalse(self.session._dust_release_kills(self.monster(EARTH), 8_000, 700_000))

    def test_only_the_five_kage_have_the_instant_kill(self):
        self.weak_player(0, 0)
        self.assertFalse(self.session._dust_release_kills(self.monster(2_100_024), DUST_CUBE, 700_000))

    def test_an_invincible_player_survives_it(self):
        self.weak_player(0, 0, invincible=True)
        self.assertFalse(self.session._dust_release_kills(self.monster(EARTH), DUST_CUBE, 700_000))

    def test_the_cube_really_takes_all_the_hp_of_a_weak_player(self):
        self.weak_player(0, 0)
        self.session._monster_is_active = lambda monster: True
        self.session._roll_combat_rate = lambda value: False
        self.session.character.hp = 500
        self.session._apply_server_monster_damage(self.monster(EARTH), attack_action=50, attack_skill_id=DUST_CUBE, attack_skill_level=1)
        self.assertLessEqual(self.session.character.hp, 0)


if __name__ == '__main__':
    unittest.main()
