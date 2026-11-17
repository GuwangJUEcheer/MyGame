"""雾隐村: the new map, its portal, three water-jutsu monsters and the boss 干柿鬼鲛 with his sharks."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
HUB, MIST_VILLAGE = 112_010_000, 112_050_000
BLADE, ILLUSIONIST, SHARK, KISAME = 1_000_059, 1_000_060, 1_000_061, game.KISAME_BOSS_ID
WATER_JUTSU = {2_001_001, 2_001_002, 2_001_003}


class HiddenMistVillageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='mist-village-')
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

    def kisame(self, hp_fraction=1.0):
        definition = self.definition(KISAME)
        return game.MonsterState(template_id=KISAME, max_hp=definition.max_hp, hp=round(definition.max_hp * hp_fraction))

    def hit(self, monster, damage_fraction):
        self.session._maybe_summon_bullet_sharks(monster, round(monster.max_hp * damage_fraction))
        monster.hp -= round(monster.max_hp * damage_fraction)

    def test_the_village_is_a_named_map_that_leads_back_to_the_hub(self):
        village = self.catalog.get_map(MIST_VILLAGE)
        self.assertEqual((village.name, village.required_level, [p.target_map_id for p in village.portals.values()]),
                         ('雾隐村', 100, [HUB]))

    def test_the_hub_has_a_portal_into_the_village(self):
        hub = self.catalog.get_map(HUB)
        self.assertIn(MIST_VILLAGE, [portal.target_map_id for portal in hub.portals.values()])

    def test_the_village_is_populated_by_the_new_monsters_and_the_boss(self):
        village = self.catalog.get_map(MIST_VILLAGE)
        templates = {monster.template_id for monster in village.monsters}
        self.assertEqual(templates, {BLADE, ILLUSIONIST, SHARK, KISAME})

    def test_the_new_monsters_are_late_game_and_use_water_jutsu(self):
        for template_id in (BLADE, ILLUSIONIST, SHARK, KISAME):
            definition = self.definition(template_id)
            skills = {attack.skill_id for attack in definition.attacks}
            self.assertGreaterEqual(definition.level, 120, template_id)
            self.assertTrue(skills & WATER_JUTSU, template_id)

    def test_kisame_is_a_level_120_boss_with_his_name(self):
        definition = self.definition(KISAME)
        self.assertEqual((definition.name, definition.level, definition.boss), ('【BOSS】干柿鬼鲛', 120, True))

    def test_kisame_is_listed_as_a_world_boss_in_the_village(self):
        entry = next(entry for entry in self.catalog.wang_boss_entries() if int(entry['mobId']) == KISAME)
        self.assertEqual(int(entry['mapId']), MIST_VILLAGE)

    def test_the_art_files_exist(self):
        names = [f'Mob_{t}{s}' for t in (BLADE, ILLUSIONIST, SHARK, KISAME) for s in ('', '_info_portrait')]
        files = [f'swf/Mob/{name}.swf' for name in names] + [f'swf/Back/Back_mist_{MIST_VILLAGE}.swf', 'swf/Effect/Effect_Wang_14.swf']
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    def test_two_sharks_come_when_hp_falls_through_seventy_percent(self):
        monster = self.kisame()
        self.hit(monster, 0.35)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 2)

    def test_two_more_come_at_forty_percent_and_not_again(self):
        monster = self.kisame()
        for _ in range(4):
            self.hit(monster, 0.2)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 4)

    def test_a_single_big_hit_calls_both_waves(self):
        monster = self.kisame()
        self.hit(monster, 0.7)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 4)

    def test_the_sharks_come_again_after_he_is_back_to_full_hp(self):
        monster = self.kisame()
        self.hit(monster, 0.35)
        monster.hp = monster.max_hp
        self.hit(monster, 0.01)
        self.hit(monster, 0.35)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 4)

    def test_other_monsters_call_no_sharks(self):
        definition = self.definition(BLADE)
        monster = game.MonsterState(template_id=BLADE, max_hp=definition.max_hp, hp=definition.max_hp // 2)
        self.session._maybe_summon_bullet_sharks(monster, 1)
        self.session._spawn_second_phase_body.assert_not_called()

    def test_kisame_always_drops_his_two_cards(self):
        definition = self.definition(KISAME)
        rows = self.session._named_boss_extra_rows(self.kisame(0.0), definition, as_world_boss=True)
        dropped = {row.get('itemId') for row in rows}
        self.assertLessEqual({12_100_047, 12_100_135}, dropped)


if __name__ == '__main__':
    unittest.main()
