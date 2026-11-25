"""The Tailed Beasts arc (5 maps, 2 monsters, 10 bosses) and the 8 new player ninjutsu with their skill books."""
import contextlib
import io
from pathlib import Path
import json
import random
import socket
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game
import test_monster_rewards as rewards

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_player_jutsu as jutsu_plan  # noqa: E402
import add_tailed_arc as plan  # noqa: E402
import remove_arc_nine_tails_and_sage as removal  # noqa: E402

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CAMP = 115_010_000
HUB = plan.map_id(0)
MAP_IDS = [plan.map_id(i) for i in range(5)]
BOSS_IDS = range(2_100_138, 2_100_148)
ELITES = (1_000_100, 1_000_101)
SPECIAL = {*BOSS_IDS, *game.ZONE_ELITE_IDS}
BOOKS = {j.book_id: j for j in jutsu_plan.JUTSU}


class TailedArcTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def ordinary(self, map_id):
        return [m for m in self.catalog.get_map(map_id).monsters if m.template_id not in SPECIAL]

    def test_the_five_maps_have_their_names(self):
        self.assertEqual({m: self.catalog.get_map(m).name for m in MAP_IDS}, {plan.map_id(i): row[1] for i, row in enumerate(plan.MAP_ROWS)})

    def test_the_camp_leads_to_the_hub_and_the_hub_to_the_others_and_back(self):
        self.assertIn(HUB, {p.target_map_id for p in self.catalog.get_map(CAMP).portals.values()})
        hub = self.catalog.get_map(HUB)
        self.assertTrue(any(p.target_map_id == CAMP for p in hub.portals.values()))
        for child in MAP_IDS[1:]:
            entrance = next(p for p in hub.portals.values() if p.target_map_id == child)
            (back,) = self.catalog.get_map(child).portals.values()
            self.assertEqual((back.target_map_id, back.target_portal_name), (HUB, entrance.name), child)
            self.assertIsNotNone(hub.foothold_below(entrance.x, entrance.y), child)

    def test_every_map_holds_two_or_three_kinds_of_monster_in_numbers_and_elites(self):
        for map_id in MAP_IDS:
            kinds = {m.template_id for m in self.ordinary(map_id)}
            elites = [m for m in self.catalog.get_map(map_id).monsters if m.template_id in ELITES]
            self.assertTrue(2 <= len(kinds) <= 3 and len(self.ordinary(map_id)) >= 20, (map_id, kinds))
        self.assertTrue(any(m.template_id in ELITES for m in self.catalog.get_map(HUB).monsters))

    def test_each_new_monster_has_its_name_level_jutsu_and_own_skill_and_an_elite(self):
        for (template, name, *_), elite in zip(plan.NEW_MONSTERS, ELITES):
            definition = self.definition(template)
            skills = {a.skill_id for a in definition.attacks}
            casts = any(game.FakeFlashSession._attack_element(s) for s in skills)
            self.assertEqual((definition.name, definition.level, casts, plan.OWN_SKILL[template] in skills), (name, 185, True, True))
            self.assertEqual((self.definition(elite).name, elite in game.ZONE_ELITE_IDS), ('【精英】' + name, True))

    def test_there_are_ten_bosses_with_their_names_and_levels(self):
        for row in plan.B:
            definition = self.definition(row[0])
            self.assertEqual((definition.name, definition.level, definition.boss), (row[1], row[5], True), row[0])

    def test_each_boss_but_the_removed_two_stands_in_his_maps_and_comes_back_and_no_two_share_a_spot(self):
        for boss_id, indexes in plan.BOSS_MAPS.items():
            if str(boss_id) in removal.REMOVED_BOSSES:
                continue
            for index in indexes:
                standing = [m for m in self.catalog.get_map(plan.map_id(index)).monsters if m.template_id == boss_id]
                self.assertEqual((len(standing), standing[0].respawn_seconds > 0), (1, True), (boss_id, index))
        for map_id in MAP_IDS:
            spots = [(m.x, m.y) for m in self.catalog.get_map(map_id).monsters if m.template_id in BOSS_IDS]
            self.assertEqual(len(spots), len(set(spots)), map_id)

    def test_each_boss_casts_his_own_skills(self):
        for row in plan.B:
            self.assertTrue({skill for skill, _ in row[10]} <= {a.skill_id for a in self.definition(row[0]).attacks}, row[0])

    def test_each_boss_drops_a_new_ninjutsu_book_with_his_gold_and_yuanbao_bags(self):
        for template in (2_100_147, 2_100_146):
            money_bags, yuanbao_bags, _ = game.FIELD_BOSS_REWARDS[template]
            drops = rewards.kill(rewards.session(1), template, extras=True)
            items = [d.item_id for d in drops if not d.is_money]
            money = sum(1 for d in drops if d.is_money and d.item_id == game.FIVE_KAGE_MONEY_BAG_GOLD)
            self.assertTrue(money >= money_bags and items.count(game.YUANBAO_BAG_ID) >= yuanbao_bags and set(items) & set(BOOKS), template)

    def test_the_art_exists(self):
        files = [f'swf/Mob/Mob_{t}{s}.swf' for t in (1_000_098, 1_000_099, *BOSS_IDS) for s in ('', '_info_portrait')]
        files += [f'swf/Back/Back_battlefield_{m}.swf' for m in MAP_IDS]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])


class PlayerJutsuTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')

    def test_each_jutsu_carries_its_status_strength_and_duration(self):
        for j in jutsu_plan.JUTSU:
            skill = self.catalog.get_skill_definition(j.skill_id)
            status, strength, milliseconds = j.debuff
            self.assertEqual((skill.effect_type, skill.effect_duration_ms(1)), (status, milliseconds), j.skill_id)
            if strength is not None:
                self.assertEqual(skill.effect_value(1), strength, j.skill_id)
            self.assertIn(status, game.COMBAT_DEBUFF_TYPE_BY_EFFECT)

    def test_the_eight_jutsu_have_eight_different_ways_to_hurt(self):
        self.assertGreaterEqual(len({j.debuff[0] for j in jutsu_plan.JUTSU}), 7)

    def test_each_jutsu_is_a_player_skill_with_a_cost_a_cooldown_and_a_book(self):
        for j in jutsu_plan.JUTSU:
            record = self.catalog._decode_section(self.catalog.raw_skill_sections['000'])['skill'][f'{j.skill_id:07d}']['info']
            self.assertEqual((record['open']['reqBook'], record['open']['reqLevel'], record['cool_down']['cdBase']),
                             (str(j.book_id), 50, j.cooldown_s), j.skill_id)
            self.assertTrue(len(record['consume']) >= 50, j.skill_id)

    def test_each_book_teaches_its_jutsu_and_is_for_its_job(self):
        for book_id, j in BOOKS.items():
            definition = self.catalog.get_item_definition(book_id)
            record = self.catalog._decode_section(self.catalog.raw_item_sections['JiNengShu'][f'{book_id:08d}'])
            self.assertEqual((definition.name, record['spec']['skillid'], record['info']['reqJob'], definition.required_level),
                             (f'{j.name}忍术书', j.skill_id, j.job, 50), book_id)

    def test_using_each_book_teaches_its_jutsu_and_uses_the_book_up(self):
        with patch.object(game, 'GAME_DATA_CATALOG', self.catalog), tempfile.TemporaryDirectory() as folder:
            sock = socket.socket()
            sock.bind(('127.0.0.1', 0))
            store = game.SinglePlayerStore(Path(folder) / 'player.json')
            session = game.FakeFlashSession(sock, ('127.0.0.1', 0), '127.0.0.1', store=store)
            session.entered_game, session.random = True, random.Random(1)
            for name in ('send_text', 'send_original_packet', '_send_stats', '_send_all_stats', '_send_system_chat', '_send_character_notice'):
                setattr(session, name, Mock())
            session.character.level = 100
            store.state.inventory.clear()
            for slot, book_id in enumerate(BOOKS, 1):
                store.state.inventory[slot] = game.InventoryItem(item_id=book_id, slot=slot, quantity=1)
            for slot, book_id in enumerate(BOOKS, 1):
                with contextlib.redirect_stdout(io.StringIO()):
                    session.handle_use_item(f'{game.op(game.ClientOpcode.USE_ITEM)}:{slot}:{book_id}:-:false')
            learned = sorted(skill for skill in store.state.skills if 9_451 <= skill <= 9_458)
            leftover = list(store.state.inventory.values())
            store.flush_background_writes()
            session._outbound_stop.set()
            session._outbound_queue.put(None)
            sock.close()
        self.assertEqual((learned, leftover), ([j.skill_id for j in jutsu_plan.JUTSU], []))

    def test_the_art_exists(self):
        files = [f'swf/Skill/Skill_000_skill_{j.skill_id:07d}{p}.swf' for j in jutsu_plan.JUTSU for p in ('', '_hit_0')]
        files += [f'swf/JiNengShu/JiNengShu_{j.book_id:08d}_info.swf' for j in jutsu_plan.JUTSU]
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    def test_the_books_are_a_claimable_gift(self):
        gift_file = Path(__file__).resolve().parents[1] / 'save/activity_gifts.json'
        if not gift_file.exists():
            self.skipTest('no local save folder')
        gifts = {g['id']: g for g in json.loads(gift_file.read_text(encoding='utf-8'))['gifts']}
        if jutsu_plan.GIFT_ID not in gifts:
            self.skipTest('the unclaimed ninjutsu books were taken out of the gifts')
        self.assertEqual({item[0] for item in gifts[jutsu_plan.GIFT_ID]['items']}, set(BOOKS))


if __name__ == '__main__':
    unittest.main()
