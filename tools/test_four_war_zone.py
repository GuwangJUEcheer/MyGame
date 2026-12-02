"""More of the 四战: three maps of level-170 monsters and the world boss 宇智波带土 in three versions."""
from pathlib import Path
import socket
import tempfile
import time
import unittest
from unittest.mock import patch

import fake_flash_server as game
import test_monster_rewards as rewards

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
CAMP = 115_010_000
ZONES = {115_080_000: '联军前线', 115_090_000: '神树之根', 115_100_000: '神威空间'}
ZONE_MONSTERS = {1_000_062: '白绝', 1_000_063: '神树根兽', 1_000_064: '秽土转生忍者', 1_000_065: '漩涡面具兵', 1_000_066: '求道玉'}
OBITOS = game.OBITO_IDS
HOMES = dict(zip(OBITOS, (115_080_000, 115_090_000, 115_100_000)))
BAG = game.YUANBAO_BAG_ID


class FourWarZoneTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='four-war-zone-')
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

    # the maps

    def test_the_zone_maps_have_their_names(self):
        self.assertEqual({m: self.catalog.get_map(m).name for m in ZONES}, ZONES)

    def test_the_camp_leads_to_each_zone_map_and_each_leads_back(self):
        camp = self.catalog.get_map(CAMP)
        for map_id in ZONES:
            entrance = next(p for p in camp.portals.values() if p.target_map_id == map_id)
            (back,) = self.catalog.get_map(map_id).portals.values()
            self.assertEqual((back.target_map_id, back.target_portal_name), (CAMP, entrance.name), map_id)
            self.assertIsNotNone(camp.foothold_below(entrance.x, entrance.y), map_id)

    def test_the_zone_maps_hold_only_zone_monsters_and_the_boss_in_his_map(self):
        for map_id in ZONES:
            templates = {m.template_id for m in self.catalog.get_map(map_id).monsters if not 1_000_070 <= m.template_id <= 1_000_077}
            allowed = set(ZONE_MONSTERS) | {t for t, m in HOMES.items() if m == map_id} | set(range(2_100_095, 2_100_103)) | {2_100_160}   # 仙人兜 stands in 神树之根
            self.assertTrue(templates <= allowed and templates, (map_id, templates))

    def test_every_zone_map_has_plenty_of_monsters(self):
        for map_id in ZONES:
            self.assertGreaterEqual(len(self.catalog.get_map(map_id).monsters), 25, map_id)

    # the monsters

    def test_the_monsters_are_level_170_and_named(self):
        found = {t: (self.definition(t).name, self.definition(t).level) for t in ZONE_MONSTERS}
        self.assertEqual(found, {t: (n, 170) for t, n in ZONE_MONSTERS.items()})

    def test_every_monster_casts_class_jutsu(self):
        for template in ZONE_MONSTERS:
            skills = {a.skill_id for a in self.definition(template).attacks}
            self.assertTrue(any(game.FakeFlashSession._attack_element(s) for s in skills), template)

    def test_the_monster_art_and_backgrounds_exist(self):
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in ZONE_MONSTERS for s in ('', '_info_portrait')]
        files += [f'swf/Back/Back_battlefield_{m}.swf' for m in ZONES]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    # 宇智波带土: three world bosses

    def test_each_obito_has_his_name_level_and_home_map(self):
        found = [(self.definition(t).name, self.definition(t).level, self.catalog.get_map(m).name) for t, m in HOMES.items()]
        self.assertEqual(found, [('【四战】橙面具带土', 180, '联军前线'), ('【四战】白面具带土', 180, '神树之根'), ('【四战】六道带土', 180, '神威空间')])

    def test_each_later_obito_is_stronger(self):
        stats = [(self.definition(t).max_hp, self.definition(t).attack, self.definition(t).defence) for t in HOMES]
        self.assertEqual(stats, sorted(stats))

    def test_they_cast_kamui_and_the_truth_seeking_orbs(self):
        for template in OBITOS[1:]:
            self.assertLessEqual({9_411, 9_412}, {a.skill_id for a in self.definition(template).attacks}, template)

    def test_the_six_paths_one_casts_the_rinnegan_skills(self):
        self.assertLessEqual({8_014, 8_015, 4_010}, {a.skill_id for a in self.definition(OBITOS[2]).attacks})

    def test_kamui_makes_him_untouchable_for_three_seconds(self):
        monster = game.MonsterState(template_id=OBITOS[1], max_hp=1_000, hp=1_000)
        game.FakeFlashSession._activate_copy_monster_buff(monster, 9_411, time.monotonic())
        self.assertEqual(game.FakeFlashSession._apply_kage_shield(monster, 5_000), 0)

    def test_the_new_skills_have_their_effect_types_and_art(self):
        types = {s: self.catalog.get_skill_definition(s).effect_type for s in (9_411, 9_412)}
        files = [f'swf/Skill/Skill_000_skill_{s:07d}.swf' for s in (9_411, 9_412)]
        files += ['swf/Skill/Skill_000_skill_0009411_effect.swf', 'swf/Skill/Skill_000_skill_0009412_hit_0.swf']
        self.assertEqual((types, [f for f in files if not (WWW / f).exists()]), ({9_411: 'damage_reduce', 9_412: 'attack'}, []))

    def test_each_is_a_world_boss_standing_in_his_map_without_first_attack(self):
        entries = {int(e['mobId']): e for e in self.catalog.wang_boss_entries()}
        for template, map_id in HOMES.items():
            standing = [m for m in self.catalog.get_map(map_id).monsters if m.template_id == template]
            self.assertEqual((int(entries[template]['mapId']), [(m.x, m.y) for m in standing], template in self.session._world_boss_template_ids(),
                              any(m.first_attack for m in standing)),
                             (map_id, [(int(entries[template]['x']), int(entries[template]['y']))], True, False), template)

    def test_every_world_boss_list_entry_is_mapped_to_its_picture_swf(self):
        pictures = self.catalog._decode_section(self.catalog.raw_etc.get('effects'))['wangBossPic']
        entries = [int(e['index']) for e in self.catalog.wang_boss_entries()]
        missing = [i for i in entries if not (WWW / 'swf/Effect' / f"{pictures.get(str(i), {}).get('value', {}).get('swfName')}.swf").is_file()]
        self.assertEqual(missing, [])

    def test_the_world_boss_list_runs_in_level_order(self):
        levels = [(self.definition(e['mobId']).level, self.definition(e['mobId']).max_hp) for e in self.catalog.wang_boss_entries()]
        self.assertEqual([level for level, _ in levels], sorted(level for level, _ in levels))

    def test_each_boss_keeps_the_picture_painted_for_him(self):
        pictures = self.catalog._decode_section(self.catalog.raw_etc.get('effects'))['wangBossPic']
        names = {int(e['mobId']): pictures[str(e['index'])]['value']['swfName'] for e in self.catalog.wang_boss_entries()}
        self.assertEqual((names[2_100_001], names[2_100_025], names[2_100_092], names[2_100_052]),
                         ('Effect_Wang_0', 'Effect_Wang_12', 'Effect_Wang_22', 'Effect_Wang_14'))

    def test_the_new_bosses_cast_jutsu_in_most_of_their_attacks(self):
        plain = {8000, 8027, 8028}
        for template in (2_100_052, *game.FIVE_KAGE_BOSS_IDS, *OBITOS):
            attacks = self.definition(template).attacks
            weight = sum(a.probability for a in attacks)
            plain_weight = sum(a.probability for a in attacks if a.skill_id in plain)
            self.assertLess(plain_weight / weight, 0.25, template)

    def test_each_has_his_own_listing_picture(self):
        pictures = [(WWW / f'swf/Effect/Effect_Wang_{i}.swf').read_bytes() for i in range(0, 23)]
        self.assertEqual(len(set(pictures)), len(pictures))

    def test_each_pays_ten_yuanbao_bags_and_his_own_cards(self):
        for template, card in zip(OBITOS, (1_210_253, 1_210_540, 1_410_011)):
            drops = rewards.kill(rewards.session(1), template, extras=True)
            items = [d.item_id for d in drops if not d.is_money]
            rows = rewards.session(1)._five_kage_reward_rows(template)
            chance = next(row['prob10000'] for row in rows if row.get('itemId') == card)
            transform = card in range(1_210_000, 1_220_000)
            self.assertEqual((items.count(BAG), chance), (10, game.FOUR_WAR_TRANSFORM_CARD_PER_10K if transform else 10_000), template)


if __name__ == '__main__':
    unittest.main()
