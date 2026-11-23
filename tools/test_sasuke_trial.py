"""Test actual scheduled trial actors, phase rewards and transformation assets."""
import contextlib
import copy
import io
import math
from pathlib import Path
import random
import socket
import struct
import sys
import tempfile
import time
import unittest

import fake_flash_server as game
sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import build_sasuke_trial as patch


class SasukeTrialTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.old_catalog = game.GAME_DATA_CATALOG
        cls.catalog = game.GameDataCatalog(patch.CANDIDATE / 'dat/GameData.dat')
        game.GAME_DATA_CATALOG = cls.catalog
        cls.round_time = time.mktime((2026, 11, 15, 18, 35, 0, 0, 0, -1))

    @classmethod
    def tearDownClass(cls):
        game.GAME_DATA_CATALOG = cls.old_catalog

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='sasuke-trial-test-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.messages, self.packets = [], []
        self.session.send_text = self.messages.append
        self.session.send_original_packet = lambda opcode, payload: self.packets.append((opcode, payload))
        # Prevent configured editor automations from affecting shared operator state.
        self.session._trigger_editor_events = lambda *args, **kwargs: None
        self.session.entered_game = True
        self.session.line_id = 2
        self.session.character.map_id = 100010000
        self.session.character.level = 150
        self.store.state.pets.clear()
        self.store.state.inventory.clear()
        self.session.current_map = self.catalog.get_map(100010000)
        self.session.monsters.clear()
        self.session.drops.clear()
        self.session.world_state = game.WorldMapState(self.session.monsters, self.session.drops, self.session.chests)
        self.session.random = random.Random(45)
        self.event = next(row for row in self.catalog.scheduled_monster_events() if row['groupId'] == patch.GROUP_ID)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def spawn(self):
        self.session._sync_monster_activity_events(self.round_time, publish=True)
        ids = self.session.world_state.scheduled_object_ids.get('monster-event:10', set())
        self.assertEqual(len(ids), 1)
        return self.session.monsters[next(iter(ids))]

    def kill(self, monster):
        previous = set(self.session.drops)
        monster.hp = 0
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._handle_monster_killed(monster)
        return [drop for key, drop in self.session.drops.items() if key not in previous]

    def assert_base_prizes(self, drops):
        items = [drop for drop in drops if not drop.is_money]
        money = [drop for drop in drops if drop.is_money]
        self.assertEqual([drop.item_id for drop in money], [10000] * 10)
        fixed = {1210362: 1, 11000160: 10, 16000053: 1, 15029001: 5}
        for item, count in fixed.items():
            self.assertEqual(sum(drop.quantity for drop in items if drop.item_id == item), count, item)
        cards = set(self.catalog.collection_card_candidates())
        self.assertEqual(sum(drop.quantity for drop in items if drop.item_id in cards), 10)
        self.assertEqual(sum(drop.item_id in cards for drop in items), 10)

    def test_exact_stats_and_normal_damage_for_all_three_phases(self):
        for mob_id, _, level, attack, hp, _ in patch.PHASES:
            definition = self.catalog.get_monster_definition(mob_id)
            self.assertEqual((definition.level, definition.attack, definition.max_hp), (level, attack * game.BOSS_STAT_PERCENT // 100, hp * game.BOSS_STAT_PERCENT // 100))
            self.assertEqual(definition.fixed_damage, 0)
            monster = game.MonsterState(template_id=mob_id, hp=hp, max_hp=hp)
            self.assertGreater(self.session._monster_damage_amount(monster, 20000), self.session._monster_damage_amount(monster, 10000))
            self.assertIn(3001001, {attack.skill_id for attack in definition.attacks})
        last = self.catalog.get_monster_definition(patch.PHASES[-1][0])
        self.assertIn(4005, {attack.skill_id for attack in last.attacks})

    def test_activity_spawns_only_in_line_two_school_during_its_window(self):
        for line in (1, 3):
            self.session.line_id = line
            # Real lines have separate world state and independent activity rounds.
            self.session.world_state = game.WorldMapState(self.session.monsters, self.session.drops, self.session.chests)
            self.session._sync_monster_activity_events(self.round_time, publish=False)
            self.assertFalse(self.session.world_state.scheduled_object_ids.get('monster-event:10'))
        self.session.line_id = 2
        self.session.world_state = game.WorldMapState(self.session.monsters, self.session.drops, self.session.chests)
        monster = self.spawn()
        self.assertEqual(monster.template_id, patch.PHASES[0][0])
        self.assertEqual(monster.first_attack, 1)
        self.session._sync_monster_activity_events(self.round_time + 3*3600, publish=True)
        self.assertFalse(self.session.world_state.scheduled_object_ids.get('monster-event:10'))

    def test_authored_attacks_send_raikiri_and_third_phase_susano_effect_skill_ids(self):
        self.session.wire_mode = 'original'
        damage_calls = []
        self.session._apply_server_monster_damage = lambda unit, **options: damage_calls.append(options)
        for index, (mob_id, _, _, _, hp, _) in enumerate(patch.PHASES):
            monster = game.MonsterState(object_id=700+index, template_id=mob_id, hp=hp, max_hp=hp)
            self.session.monsters[monster.object_id] = monster
            wanted = {8000, 3001001} | ({4005} if index == 2 else set())
            seen = set()
            for _ in range(100):
                self.packets.clear()
                self.session._broadcast_server_monster_attack(monster, self.session)
                packet = next(body for opcode, body in self.packets
                              if opcode == game.ServerOpcode.MOVE_MONSTER and body[0] == 1)
                skill_id = struct.unpack_from('<i', packet, 7)[0]
                self.assertEqual(damage_calls[-1]['attack_skill_id'], skill_id)
                seen.add(skill_id)
                if seen == wanted:
                    break
            self.assertEqual(seen, wanted)

    def test_three_kills_pay_each_stage_once_and_advance_in_order(self):
        monster = self.spawn()
        for index, row in enumerate(patch.PHASES):
            self.assertEqual(monster.template_id, row[0])
            self.assertEqual(self.session._scheduled_monster_event_for_instance(monster)[0]['groupId'], 10)
            drops = self.kill(monster)
            self.assert_base_prizes(drops)
            items = [drop for drop in drops if not drop.is_money]
            spirits = {drop.item_id: drop.quantity for drop in items if drop.item_id in patch.SPIRITS}
            fragments = [drop.item_id for drop in items if drop.item_id in patch.FRAGMENTS]
            if index == 0:
                self.assertFalse(spirits)
                self.assertFalse(fragments)
                self.assertEqual(len(drops), 24)
            else:
                self.assertEqual(spirits, {item: 99 for item in patch.SPIRITS})
                self.assertEqual(len(fragments), 4)
                self.assertEqual(len(set(fragments)), 4)
                self.assertEqual(len(drops), 40)
            count = len(self.session.drops)
            self.kill(monster)  # delayed duplicate death packet must be harmless
            self.assertEqual(len(self.session.drops), count)
            self.assertTrue(math.isinf(monster.respawn_at))
            if index < 2:
                ids = self.session.world_state.scheduled_object_ids['monster-event:10']
                self.assertNotIn(monster.object_id, ids)
                monster = self.session.monsters[next(iter(ids))]
                self.assertEqual(monster.hp, patch.PHASES[index+1][4] * game.BOSS_STAT_PERCENT // 100)
        self.assertEqual(sum(drop.is_money for drop in self.session.drops.values()), 30)
        self.assertTrue(any('完成佐助的试炼' in msg for msg in self.messages))
        self.session._sync_monster_activity_events(self.round_time + 60, publish=True)
        self.assertFalse(any(unit.hp > 0 for unit in self.session.monsters.values() if unit.template_id in {row[0] for row in patch.PHASES}))

    def test_stale_defeated_phase_cannot_attack_and_releases_its_map_lock(self):
        monster = self.spawn()
        self.session._mark_boss_combat(monster)
        self.assertGreater(self.session._boss_teleport_lock_remaining(), 0)
        self.kill(monster)
        self.assertEqual(self.session._boss_teleport_lock_remaining(), 0)
        before = self.session.character.hp
        self.session._apply_server_monster_damage(monster, attack_action=30)
        self.assertEqual(self.session.character.hp, before)
        self.assertFalse(self.session._monster_is_active(monster))

    def test_joining_or_syncing_during_phase_two_does_not_restart_the_trial(self):
        self.kill(self.spawn())
        live = next(unit for unit in self.session.monsters.values() if unit.hp > 0)
        live.hp -= 1000000
        self.session._sync_monster_activity_events(self.round_time + 60, publish=True)
        self.assertIs(self.session.monsters[live.object_id], live)
        self.assertEqual(live.hp, 200000000 * game.BOSS_STAT_PERCENT // 100 - 1000000)

    def test_all_phases_have_infinite_respawn_and_resolve_next_daily_round(self):
        for row in patch.PHASES:
            monster = game.MonsterState(template_id=row[0])
            definition = self.catalog.get_monster_definition(row[0])
            self.assertTrue(math.isinf(self.session._monster_respawn_delay(monster, definition)))
            next_round = self.session._scheduled_boss_next_spawn_epoch(row[0], now_epoch=self.round_time)
            self.assertIsNotNone(next_round)

    def test_naruto_keeps_existing_rewards_and_adds_one_random_album_card(self):
        self.session.line_id = 3
        self.session._sync_monster_activity_events(self.round_time, publish=True)
        ids = self.session.world_state.scheduled_object_ids['monster-event:3']
        monster = self.session.monsters[next(iter(ids))]
        self.assertEqual(monster.template_id, 5200017)
        drops = self.kill(monster)
        cards = set(self.catalog.collection_card_candidates())
        self.assertEqual(sum(drop.quantity for drop in drops if not drop.is_money and drop.item_id in cards), 1)
        # Existing rewards contain one default money drop plus eight authored bags.
        self.assertEqual(sum(drop.is_money for drop in drops), 9)
        self.assertEqual(sum(drop.quantity for drop in drops if not drop.is_money and drop.item_id==16000053), 7)

    def test_random_fragments_are_distinct_and_can_cover_all_six_variants(self):
        seen = set()
        for _ in range(40):
            rows = self.session._scheduled_phase_reward_rows(self.event, patch.PHASES[1][0])
            picked = [row['itemId'] for row in rows if row.get('itemId') in patch.FRAGMENTS]
            self.assertEqual(len(picked), 4)
            self.assertEqual(len(set(picked)), 4)
            seen.update(picked)
        self.assertEqual(seen, set(patch.FRAGMENTS))

    def test_phase_rewards_can_be_picked_up_and_persist_with_one_day_card_expiry(self):
        drops = self.kill(self.spawn())
        before_money = self.store.state.money
        before_time = int(time.time())
        for drop in drops:
            self.session.handle_item_pickup(f'{game.op(game.ClientOpcode.ITEM_PICKUP)}:{drop.object_id}')
        self.assertFalse(self.session.drops)
        self.store.flush_background_writes()
        restored = game.SinglePlayerStore(self.store.path)
        try:
            self.assertEqual(restored.state.money - before_money, 100000)
            inventory = tuple(restored.state.inventory.values())
            cards = [item for item in inventory if item.item_id == 1210362]
            self.assertEqual(len(cards), 1)
            self.assertAlmostEqual(cards[0].expires_at - before_time, 86400, delta=3)
            for item_id, count in ((11000160, 10), (16000053, 1), (15029001, 5)):
                self.assertEqual(sum(item.quantity for item in inventory if item.item_id == item_id), count)
            album = set(self.catalog.collection_card_candidates())
            self.assertEqual(sum(item.quantity for item in inventory if item.item_id in album), 10)
        finally:
            restored.flush_background_writes()

    def test_killer_bee_two_phase_event_still_transforms_without_sasuke_prizes(self):
        self.session.character.map_id = 100000000
        self.session.current_map = self.catalog.get_map(100000000)
        bee_event = next(row for row in self.catalog.scheduled_monster_events() if row['groupId']==9)
        self.session._install_scheduled_monsters('monster-event:9','regression',True,(2200049,),((1000,800),),first_attack=1,publish=False)
        unit = next(unit for unit in self.session.monsters.values() if unit.template_id==2200049)
        self.assertEqual(self.kill(unit), [])
        transformed = next(unit for unit in self.session.monsters.values() if unit.hp>0)
        self.assertEqual(transformed.template_id, 6000001)
        self.assertFalse(self.session._scheduled_phase_reward_rows(bee_event, 2200049))


class SasukeTrialAssets(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.before = patch.fields(patch.amf.Parser((patch.BASELINE/'GameData.dat').read_bytes()).value())
        cls.after = patch.fields(patch.amf.Parser((patch.CANDIDATE/'dat/GameData.dat').read_bytes()).value())
        cls.exports = {}

    def resolve(self, value):
        value = patch.fields(value)
        name = value['swfName']
        if name not in self.exports:
            self.exports[name] = patch.art_from_swf((patch.LIVE/f'swf/{name.split("_",1)[0]}/{name}.swf').read_bytes())
        self.assertIn(value['className'], self.exports[name])
        return self.exports[name][value['className']]

    def test_all_transformation_actions_and_portraits_load_existing_art(self):
        for mob_id, face, *_ in patch.PHASES:
            definition = patch.fields(patch.unpack(patch.fields(self.after['Mob'])[str(mob_id)]))
            for action in patch.ACTIONS:
                frames = patch.fields(definition[action])
                self.assertTrue(frames)
                for frame in frames.values():
                    frame = patch.fields(frame)
                    image = self.resolve(frame['value'])
                    self.assertIsNotNone(image.getchannel('A').getbbox())
                    self.assertEqual(patch.fields(frame['value'])['swfName'], f'Char_{face}')
            self.resolve(patch.fields(patch.fields(definition['info'])['portrait'])['value'])

    def test_raikiri_and_susano_skill_effect_frames_all_resolve(self):
        for section, skill_id in (('300','3001001'),('000','0004005')):
            skills = patch.fields(patch.unpack(patch.fields(self.after['Skill'])[section]))['skill']
            skill = patch.fields(patch.fields(skills)[skill_id])
            self.assertTrue(patch.fields(skill['effect']))
            for frame in patch.fields(skill['effect']).values():
                self.resolve(patch.fields(frame)['value'])

    def test_existing_equipment_tail_beasts_maps_and_mobs_are_unchanged(self):
        self.assertEqual(set(self.before), set(self.after))
        for section in self.before.keys()-{'Mob','String','Huodong'}:
            self.assertEqual(patch.amf.write(self.before[section]), patch.amf.write(self.after[section]), section)
        for section, excluded in (('Mob',set()),('String',{'Mob'}),('Huodong',{'monster','pubnotice'})):
            old, new = patch.fields(self.before[section]), patch.fields(self.after[section])
            for key in old.keys()-excluded:
                self.assertEqual(patch.amf.write(old[key]),patch.amf.write(new[key]),(section,key))


if __name__ == '__main__':
    unittest.main()
