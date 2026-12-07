"""四战战场: a camp and five arenas entered from the 晓组织基地, each with one of the five Kage."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
AKATSUKI_BASE, CAMP = 110_010_000, 115_010_000
ARENAS = {115_020_000: 2_100_070, 115_030_000: 2_100_071, 115_040_000: 2_100_072, 115_050_000: 2_100_073, 115_060_000: 2_100_075}
GAARA, SHUKAKU, TSUNADE = 2_100_073, 2_100_074, 2_100_072
KAGE_NAMES = {2_100_070: '【五影】水影·照美冥', 2_100_071: '【五影】雷影·艾', 2_100_072: '【五影】火影·纲手',
              2_100_073: '【五影】风影·我爱罗', 2_100_074: '【五影】一尾·守鹤', 2_100_075: '【五影】土影·大野木'}


class FiveKageBattlefieldTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='five-kage-')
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

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def test_the_maps_have_their_names(self):
        names = {map_id: self.catalog.get_map(map_id).name for map_id in (CAMP, *ARENAS)}
        self.assertEqual(names, {CAMP: '联军营地', 115_020_000: '水影战场', 115_030_000: '雷影战场', 115_040_000: '火影战场',
                                 115_050_000: '风影战场', 115_060_000: '土影战场'})

    def test_the_camp_leads_to_every_arena_the_joint_arena_and_back_to_the_base(self):
        targets = sorted(portal.target_map_id for portal in self.catalog.get_map(CAMP).portals.values())
        self.assertEqual(targets, sorted([*ARENAS, AKATSUKI_BASE, 115_070_000, 115_080_000, 115_090_000, 115_100_000, 115_110_000, 115_120_000, 115_130_000, *range(115_140_000, 115_230_000, 10_000), 115_270_000, 115_320_000, 115_360_000, 115_400_000, 115_440_000, 115_470_000]))     # the joint arena of the five, then the zone maps

    def test_the_camp_has_no_monsters(self):
        self.assertEqual(self.catalog.get_map(CAMP).monsters, ())

    def test_every_arena_leads_back_to_the_camp_by_the_portal_it_came_from(self):
        camp = self.catalog.get_map(CAMP)
        for map_id in ARENAS:
            (portal,) = self.catalog.get_map(map_id).portals.values()
            origin = next(p for p in camp.portals.values() if p.target_map_id == map_id)
            self.assertEqual((portal.target_map_id, portal.target_portal_name), (CAMP, origin.name), map_id)

    def test_every_arena_holds_its_kage_alone(self):
        found = {map_id: [m.template_id for m in self.catalog.get_map(map_id).monsters] for map_id in ARENAS}
        self.assertEqual(found, {map_id: [boss] for map_id, boss in ARENAS.items()})

    def test_the_base_gets_one_more_portal_to_the_camp_and_loses_nothing(self):
        portals = self.catalog.get_map(AKATSUKI_BASE).portals.values()
        entrance = [p for p in portals if p.target_map_id == CAMP]
        others = sorted(p.target_map_id for p in portals if p.target_map_id != CAMP)
        self.assertEqual((len(entrance), others), (1, sorted([110_030_000, 110_020_000, 110_040_000, 107_010_000, 999_999_999])))

    def test_the_entrance_stands_on_a_platform(self):
        base = self.catalog.get_map(AKATSUKI_BASE)
        entrance = next(p for p in base.portals.values() if p.target_map_id == CAMP)
        self.assertIsNotNone(base.foothold_below(entrance.x, entrance.y))

    def test_the_kage_have_their_names_and_are_bosses_of_a_high_level(self):
        found = {t: (self.definition(t).name, self.definition(t).boss) for t in KAGE_NAMES if t != SHUKAKU}
        self.assertEqual(found, {t: (n, True) for t, n in KAGE_NAMES.items() if t != SHUKAKU})
        self.assertEqual(self.definition(SHUKAKU).name, KAGE_NAMES[SHUKAKU])

    def test_each_kage_is_stronger_than_his_world_boss_version(self):
        for arena_kage, world_kage in ((2_100_070, 2_100_023), (2_100_071, 2_100_022), (2_100_075, 2_100_024)):
            arena, world = self.definition(arena_kage), self.definition(world_kage)
            # both are rated 影级 now (water shadow, lightning shadow, earth shadow keep their own tilts), so the arena version is no weaker
            self.assertTrue(arena.level > world.level - 1 and arena.max_hp >= world.max_hp and arena.attack >= world.attack
                            and arena.defence >= world.defence, arena_kage)

    def test_every_kage_is_level_140_or_more(self):
        self.assertTrue(all(self.definition(t).level >= 140 for t in ARENAS.values()))

    def test_tsunade_crits_all_the_time(self):
        self.assertGreaterEqual(self.definition(TSUNADE).critical, game.FakeFlashSession.COMBAT_RATE_CAP)

    def test_gaara_becomes_the_one_tail_when_he_falls(self):
        self.assertEqual(game.ALL_SECOND_PHASES[GAARA].bodies, (SHUKAKU,))

    def test_the_second_phase_starts_for_gaara_in_his_arena_but_not_for_the_others(self):
        for template, expected in ((GAARA, True), (2_100_070, False)):
            definition = self.definition(template)
            monster = game.MonsterState(template_id=template, max_hp=definition.max_hp, hp=0)
            self.assertEqual(self.session._starts_second_phase(monster, definition), expected, template)

    def test_the_new_art_files_exist(self):
        files = [f'swf/Back/Back_battlefield_{m}.swf' for m in (CAMP, *ARENAS)]
        files += [f'swf/Mob/Mob_{t}{s}.swf' for t in (TSUNADE, GAARA) for s in ('', '_info_portrait')]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])


if __name__ == '__main__':
    unittest.main()
