"""The five Kage together in one arena, and each as a world boss ([四战] 火影 ...) in his home map."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game
import test_monster_rewards as rewards

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
CAMP, JOINT = 115_010_000, 115_070_000
JOINT_BOSSES = [2_100_070, 2_100_071, 2_100_072, 2_100_073, 2_100_075]
# world template -> (name, home map, arena version it copies, element)
WORLD = {
    2_100_080: ('【四战】火影·纲手', 100_000_000, 2_100_072),
    2_100_081: ('【四战】风影·我爱罗', 106_010_000, 2_100_073),
    2_100_083: ('【四战】雷影·艾', 111_010_000, 2_100_071),
    2_100_085: ('【四战】土影·大野木', 113_010_000, 2_100_075),
    2_100_084: ('【四战】水影·照美冥', 112_010_000, 2_100_070),
}
WORLD_SHUKAKU = 2_100_082
BAG = game.YUANBAO_BAG_ID


class WorldFiveKageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='world-kage-')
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

    def listing(self, template_id):
        return next(entry for entry in self.catalog.wang_boss_entries() if int(entry['mobId']) == template_id)

    # the joint arena

    def test_the_joint_arena_holds_all_five_kage_at_once(self):
        arena = self.catalog.get_map(JOINT)
        self.assertEqual((arena.name, sorted(m.template_id for m in arena.monsters)), ('五影战场', sorted(JOINT_BOSSES)))

    def test_the_five_stand_apart_on_the_same_floor(self):
        monsters = self.catalog.get_map(JOINT).monsters
        self.assertEqual((len({m.x for m in monsters}), len({m.y for m in monsters})), (5, 1))

    def test_the_camp_has_a_portal_to_the_joint_arena_and_the_joint_arena_leads_back(self):
        camp = self.catalog.get_map(CAMP)
        entrance = next(p for p in camp.portals.values() if p.target_map_id == JOINT)
        (back,) = self.catalog.get_map(JOINT).portals.values()
        self.assertEqual((back.target_map_id, back.target_portal_name), (CAMP, entrance.name))

    def test_the_camp_portal_stands_on_a_platform_and_the_single_arenas_are_still_there(self):
        camp = self.catalog.get_map(CAMP)
        entrance = next(p for p in camp.portals.values() if p.target_map_id == JOINT)
        self.assertIsNotNone(camp.foothold_below(entrance.x, entrance.y))
        self.assertEqual(len([p for p in camp.portals.values() if 115_020_000 <= p.target_map_id <= 115_060_000]), 5)

    # the world bosses

    def test_the_world_kage_have_their_four_war_names(self):
        names = {t: self.definition(t).name for t in WORLD}
        self.assertEqual(names, {t: info[0] for t, info in WORLD.items()})
        self.assertEqual(self.definition(WORLD_SHUKAKU).name, '【四战】一尾·守鹤')

    def test_each_world_kage_is_listed_in_his_home_map(self):
        found = {t: int(self.listing(t)['mapId']) for t in WORLD}
        self.assertEqual(found, {t: info[1] for t, info in WORLD.items()})

    def test_each_stands_on_a_platform_of_his_home_map(self):
        for template, (_, map_id, _) in WORLD.items():
            entry = self.listing(template)
            self.assertIsNotNone(self.catalog.get_map(map_id).foothold_below(int(entry['x']), int(entry['y'])), template)

    def test_each_stands_in_his_home_map_at_his_listed_place(self):
        for template, (_, map_id, _) in WORLD.items():
            entry = self.listing(template)
            standing = [m for m in self.catalog.get_map(map_id).monsters if m.template_id == template]
            self.assertEqual([(m.x, m.y) for m in standing], [(int(entry['x']), int(entry['y']))], template)

    def test_a_world_kage_has_no_first_attack_flag_like_the_other_world_bosses(self):
        for template, (_, map_id, _) in WORLD.items():
            standing = [m for m in self.catalog.get_map(map_id).monsters if m.template_id == template]
            self.assertFalse(any(m.first_attack for m in standing), template)

    def test_the_world_boss_system_knows_them(self):
        self.assertLessEqual(set(WORLD), self.session._world_boss_template_ids())

    def test_each_has_the_numbers_and_skills_of_his_arena_version_at_level_180(self):
        for template, (_, _, arena) in WORLD.items():
            world, arena_definition = self.definition(template), self.definition(arena)
            self.assertEqual((world.max_hp, world.attack, world.defence),
                             (arena_definition.max_hp, arena_definition.attack, arena_definition.defence), template)
            self.assertTrue({a.skill_id for a in arena_definition.attacks} <= {a.skill_id for a in world.attacks}, template)    # 纲手 has two heals more

    def test_world_gaara_becomes_the_world_one_tail(self):
        definition = self.definition(2_100_081)
        monster = game.MonsterState(template_id=2_100_081, max_hp=definition.max_hp, hp=0)
        self.assertEqual((game.ALL_SECOND_PHASES[2_100_081].bodies, self.session._starts_second_phase(monster, definition)),
                         ((WORLD_SHUKAKU,), True))

    def test_the_world_kage_have_the_five_element_rules_and_the_shield_mechanics(self):
        elements = {t: game.FakeFlashSession._monster_element(t) for t in WORLD}
        self.assertEqual(elements, {2_100_080: None, 2_100_081: 'earth', 2_100_083: 'thunder', 2_100_085: 'earth', 2_100_084: 'water'})
        self.assertTrue(set(WORLD) <= set(game.FIVE_KAGE_BOSS_IDS))

    # the pictures

    def test_the_listing_pictures_and_models_exist_and_are_new(self):
        old = {index: (WWW / f'swf/Effect/Effect_Wang_{index}.swf').read_bytes() for index in (11, 12, 13)}
        for index in range(15, 20):
            picture = (WWW / f'swf/Effect/Effect_Wang_{index}.swf').read_bytes()
            self.assertNotIn(picture, old.values(), index)
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in (2_100_083, 2_100_084, 2_100_085) for s in ('', '_info_portrait')]
        files.append('swf/Back/Back_battlefield_115070000.swf')
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    # the rewards

    def drops(self, template):
        return rewards.kill(rewards.session(1), template, extras=True)

    def test_killing_a_world_kage_drops_ten_bags_of_yuanbao(self):
        for template in (2_100_080, 2_100_083, 2_100_084, 2_100_085, WORLD_SHUKAKU):
            drops = self.drops(template)
            self.assertEqual(sum(1 for d in drops if not d.is_money and d.item_id == BAG and not d.yuanbao_amount), 10, template)

    def test_world_gaara_pays_nothing_before_the_one_tail(self):
        self.assertEqual(sum(1 for d in self.drops(2_100_081) if not d.is_money and d.item_id == BAG and not d.yuanbao_amount), 0)

    def test_the_world_kage_pay_the_prizes_of_their_arena_version(self):
        rows = self.session._five_kage_reward_rows(2_100_085)
        self.assertLessEqual({11_000_292, 1_210_517, 1_210_516}, {row['itemId'] for row in rows if 'itemId' in row})


if __name__ == '__main__':
    unittest.main()
