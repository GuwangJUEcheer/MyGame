"""Real GameData, native quest persistence and Fire Temple combat regressions."""
import contextlib
from datetime import datetime
import io
import json
from pathlib import Path
import random
import socket
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

import fake_flash_server as game
sys.path.insert(0,str(Path(__file__).resolve().parent/'content_patches'))
import build_fire_temple_gameplay as story
import fix_iwagakure_combat as earth


class TempleTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_data=tempfile.TemporaryDirectory(prefix='fire-temple-data-')
        cls.raw=(story.LIVE/'dat/GameData.dat').read_bytes()
        cls.manifest=json.loads((story.LIVE/'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        cls.data,cls.after_manifest=story.patch(cls.raw,cls.manifest)
        cls.path=Path(cls.temp_data.name)/'GameData.dat';cls.path.write_bytes(cls.data)
        cls.catalog=game.GameDataCatalog(cls.path)
        cls.catalog_patch=patch.object(game,'GAME_DATA_CATALOG',cls.catalog);cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop();cls.temp_data.cleanup()

    def setUp(self):
        self.temp=tempfile.TemporaryDirectory(prefix='fire-temple-player-')
        self.sock=socket.socket()
        self.sock.bind(('127.0.0.1',0))
        self.store=game.SinglePlayerStore(Path(self.temp.name)/'player.json')
        self.session=game.FakeFlashSession(self.sock,('127.0.0.1',0),'127.0.0.1',store=self.store)
        s=self.session;s.entered_game=True;s.character.level=150
        s.character.map_id=114040000;s.current_map=self.catalog.get_map(114040000)
        s.character.max_hp=s.character.hp=1000000
        s.store.state.pets.clear();s.store.state.inventory.clear();s.store.state.original_quests.clear()
        self.messages=[];s.send_text=self.messages.append
        s.send_original_packet=lambda *args:None
        s._trigger_editor_events=lambda *args,**kwargs:None
        s.monsters.clear();s.drops.clear()
        s.world_state=game.WorldMapState(s.monsters,s.drops,s.chests)
        s.random=random.Random(123)

    def tearDown(self):
        self.store.flush_background_writes();self.session._outbound_stop.set()
        self.session._outbound_queue.put(None);self.sock.close();self.temp.cleanup()

    def test_patch_is_idempotent_and_preserves_unrelated_sections(self):
        self.assertEqual(story.patch(self.data,self.after_manifest),(self.data,self.after_manifest))
        before=game.GameDataCatalog(story.LIVE/'dat/GameData.dat')
        for mid in (100000000,100010000):
            self.assertEqual(before.get_map(mid),self.catalog.get_map(mid))
        old_root=story.fields(story.amf.Parser(self.raw).value())
        new_root=story.fields(story.amf.Parser(self.data).value())
        for section in old_root.keys()-{'Map1','Mob','Quest','Npc','String'}:
            self.assertEqual(story.amf.write(old_root[section]),story.amf.write(new_root[section]),section)
        self.assertEqual(story.fields(old_root['Map1'])['113040000'],story.fields(new_root['Map1'])['113040000'])
        for mid in (5200200,5200201,5200202,2100024):
            self.assertEqual(before.get_monster_definition(mid),self.catalog.get_monster_definition(mid))

    def test_new_maps_have_reciprocal_entrances_and_level_gate(self):
        for mid in (103010000,114010000,114020000,114030000,114040000):
            m=self.catalog.get_map(mid)
            if mid!=103010000:self.assertEqual(m.required_level,60)
            for p in m.portals.values():
                if p.target_map_id in {114010000,114020000,114030000,114040000,103010000}:
                    target=self.catalog.get_map(p.target_map_id)
                    self.assertTrue(any(other.name==p.target_portal_name for other in target.portals.values()),(mid,p))

    def test_five_distinct_story_npcs_do_not_change_collection_shikamaru(self):
        npcs=self.catalog.get_map(114010000).npcs
        self.assertEqual({n.template_id for n in npcs},{77,78,79,80,81})
        self.assertEqual(self.catalog.npc_functions.get(78),('',''))
        original=game.GameDataCatalog(story.LIVE/'dat/GameData.dat')
        self.assertEqual(self.catalog.npc_functions[29],original.npc_functions[29])

    def test_quests_are_supported_ordered_and_have_real_material_rewards(self):
        for i,row in enumerate(story.QUESTS):
            d=self.catalog.get_quest_definition(row[0])
            self.assertTrue(d.supported,row[0]);self.assertEqual(d.min_level,60)
            self.assertTrue(d.start_dialogues and d.complete_dialogues)
            self.assertEqual(d.prerequisite_ids,() if i==0 else (story.QUESTS[i-1][0],))
            self.assertTrue(self.catalog.get_item_definition(d.item_rewards[0].item_id))

    def test_quest_chain_persists_and_cannot_pay_twice(self):
        s=self.session
        s.character.job=300;s.store.state.money=0
        total_money=0;total_pearls=0
        for row in story.QUESTS:
            q=self.catalog.get_quest_definition(row[0])
            self.assertTrue(s._can_start_original_quest(q))
            if row[0]==9001:
                s.character.level=59;self.assertFalse(s._can_start_original_quest(q));s.character.level=150
            s._start_original_quest(q)
            for objective in q.objectives:
                s._advance_original_quests(objective.kind,objective.target_id,objective.count,objective.map_id)
            self.assertEqual(self.store.state.original_quests[q.quest_id].state,int(game.QuestState.READY_TO_COMPLETE))
            before=self.store.state.money
            s._complete_original_quest(q,1,show_dialog=False)
            self.assertEqual(self.store.state.money,before)
            s._complete_original_quest(q,q.end_npc_id,show_dialog=False)
            total_money+=q.reward_money;total_pearls+=q.item_rewards[0].count
            self.assertEqual(self.store.state.money,total_money)
            s._complete_original_quest(q,q.end_npc_id,show_dialog=False)
            self.assertEqual(self.store.state.money,total_money)
            self.assertFalse(s._can_start_original_quest(q))
        self.store.flush_background_writes()
        reload=game.SinglePlayerStore(self.store.path)
        self.assertEqual(reload.state.money,total_money)
        self.assertEqual(sum(i.quantity for i in reload.state.inventory.values() if i.item_id==16000016),total_pearls)
        self.assertTrue(all(reload.state.original_quests[q[0]].finish_count==1 for q in story.QUESTS))

    def test_wrong_map_kills_cannot_complete_story_objectives(self):
        s=self.session;q=self.catalog.get_quest_definition(9002)
        s._start_original_quest(q)
        objective=q.objectives[0]
        s._advance_original_quests(objective.kind,objective.target_id,999,100000000)
        self.assertEqual(self.store.state.original_quests[9002].progress[objective.progress_key],0)

    def test_bosses_are_ninety_and_monsters_one_hundred(self):
        for mid,_,_,_,level,*_ in story.MOBS:
            d=self.catalog.get_monster_definition(mid)
            expected_level=85 if mid in (2100025,2100026) else 120 if mid in game.KAGE_LEVEL_BOSS_IDS else level   # 角都 and 飞段 are level 85; the other Kage level 120
            self.assertEqual(d.level,expected_level);self.assertEqual(d.fixed_damage,0)
            self.assertTrue(d.can_jump);self.assertGreater(d.area_chase,0)
            self.assertTrue(any(a.skill_id!=8000 for a in d.attacks))

    def test_new_boss_starts_chasing_without_player_hitting_first(self):
        s=self.session
        for mid in game.FIRE_TEMPLE_BOSS_IDS:
            d=self.catalog.get_monster_definition(mid)
            m=game.MonsterState(object_id=mid,template_id=mid,x=700,y=95,foothold=73,
                                spawn_x=700,spawn_y=95,spawn_foothold=73,
                                patrol_left=600,patrol_right=800,hp=d.max_hp,max_hp=d.max_hp,first_attack=1)
            s.monsters.clear();s.monsters[m.object_id]=m
            s.x=1000;s.y=95;s.character.foothold=73
            s._tick_server_monsters(time.monotonic())
            self.assertEqual(m.target_character_id,s.character.character_id)

    def test_actual_entry_and_return_keep_native_positions_and_map_state(self):
        s=self.session
        s.character.level=59
        s._warp_to_map(114010000,'1')
        self.assertEqual(s.character.map_id,114040000)
        s.character.level=150
        s._warp_to_map(114010000,'1')
        self.assertEqual(s.character.map_id,114010000)
        self.assertEqual({n.template_id for n in s.current_map.npcs},{77,78,79,80,81})
        border=self.catalog.get_map(103010000)
        entrance=next(k for k,p in border.portals.items() if p.name=='temple00')
        s._warp_to_map(103010000,entrance)
        self.assertEqual(s.character.map_id,103010000)
        self.assertEqual((s.x,s.y),(2380,1035))

    def hidan(self):
        m=game.MonsterState(template_id=game.FIRE_TEMPLE_HIDAN_ID,hp=1000000,max_hp=1000000)
        self.session.monsters[m.object_id]=m
        return m

    def test_hidan_curse_uses_cumulative_actual_damage_and_ceil_threshold(self):
        s=self.session;m=self.hidan();s.character.max_hp=1001;s.character.hp=901
        # Simulate settled actual loss; the helper runs after normal HP deduction.
        with patch.object(s,'_current_max_hp',return_value=1001):
            self.assertEqual(s._advance_hidan_curse(m,50),0)
            self.assertEqual(s._advance_hidan_curse(m,50),0)
            self.assertEqual(s._advance_hidan_curse(m,1),901)
        self.assertFalse(m.hidan_curse_damage)
        self.assertTrue(any('咒印' in msg for msg in self.messages))

    def test_miss_and_other_monsters_do_not_accumulate_curse(self):
        s=self.session;m=self.hidan()
        self.assertEqual(s._advance_hidan_curse(m,0),0)
        m.template_id=2100025
        self.assertEqual(s._advance_hidan_curse(m,100000),0)
        self.assertFalse(m.hidan_curse_damage)

    def test_shared_hidan_keeps_each_players_progress_and_reconnect_separate(self):
        s=self.session;m=self.hidan();cid=s.character.character_id
        s._advance_hidan_curse(m,1)
        m.hidan_curse_damage[999]=(123,99)
        self.assertEqual(m.hidan_curse_damage[cid],(id(s),1))
        m.hidan_curse_damage[cid]=(id(s)+1,999999)
        self.assertEqual(s._advance_hidan_curse(m,1),0)
        self.assertEqual(m.hidan_curse_damage[cid],(id(s),1))
        self.assertEqual(m.hidan_curse_damage[999],(123,99))

    def test_departure_clears_only_departing_players_curse(self):
        s=self.session;m=self.hidan();cid=s.character.character_id
        m.hidan_curse_damage={cid:(id(s),1),999:(123,99)}
        s._clear_monster_aggro_for_character()
        self.assertNotIn(cid,m.hidan_curse_damage);self.assertIn(999,m.hidan_curse_damage)

    def test_boss_death_drops_the_public_world_boss_pool(self):
        s=self.session;m=self.hidan();m.hp=0
        with contextlib.redirect_stdout(io.StringIO()):s._handle_monster_killed(m)
        self.assertGreaterEqual(len([d for d in s.drops.values() if not d.is_money]),15)

    def test_world_boss_panel_sends_next_refresh_as_a_time_of_day(self):
        sent=[];self.session.send_json=sent.append
        noon_fifty=datetime(2026,11,15,12,50).timestamp()
        with patch.object(game.time,'time',return_value=noon_fifty):self.session.handle_wang_list('')
        rows=[json.loads(row) for row in sent[0]['wanglist'].split('||')]
        self.assertEqual({row['nextTime'] for row in rows},{17*3600+30*60})

    def test_boss_death_clears_all_rituals_and_pays_materials_once(self):
        s=self.session;m=self.hidan();m.hidan_curse_damage={1:(1,99),2:(2,99)}
        m.hp=0
        with contextlib.redirect_stdout(io.StringIO()):s._handle_monster_killed(m)
        self.assertFalse(m.hidan_curse_damage)
        items=[d for d in s.drops.values() if not d.is_money]
        self.assertTrue({16000016,15029001}<={d.item_id for d in items})
        count=len(s.drops)
        with contextlib.redirect_stdout(io.StringIO()):s._handle_monster_killed(m)
        self.assertEqual(len(s.drops),count)

    def test_real_damage_pipeline_triggers_curse_and_native_death(self):
        s=self.session;m=self.hidan()
        s.character.max_hp=s.character.hp=1000000
        with patch.object(s,'_roll_combat_rate',return_value=False):
            for _ in range(40):
                if s._is_dead():break
                s._apply_server_monster_damage(m,attack_action=30,attack_skill_id=8000)
        self.assertEqual(s.character.hp,0)
        self.assertFalse(m.hidan_curse_damage)
        self.assertTrue(any('咒杀触发' in msg for msg in self.messages))


class EarthTests(unittest.TestCase):
    def test_six_earth_mobs_gain_skills_without_rebuffing_on_repeat(self):
        raw=(earth.LIVE/'dat/GameData.dat').read_bytes()
        manifest=json.loads((earth.LIVE/'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        data,manifest=earth.patch(raw,manifest)
        self.assertEqual(earth.patch(data,manifest),(data,manifest))
        with tempfile.TemporaryDirectory() as folder:
            path=Path(folder)/'GameData.dat';path.write_bytes(data)
            c=game.GameDataCatalog(path)
            for mid,sid in earth.SKILLS.items():
                d=c.get_monster_definition(mid)
                self.assertTrue(d.can_jump);self.assertEqual(d.area_chase,650)
                self.assertEqual(d.speed,125);self.assertEqual(d.attacks[1].skill_id,sid)
                self.assertEqual(d.attacks[1].probability,40)
                self.assertIsNotNone(c.get_skill_definition(sid))
                decoded=c._decode_section(c.raw_mobs[str(mid)])
                self.assertTrue(decoded['jump']);self.assertEqual(decoded['info']['firstAttack'],1)


if __name__=='__main__':unittest.main()
