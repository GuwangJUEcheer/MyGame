"""Signature skills: every one has a real combat effect, belongs to its monsters and bosses, and the 元宝光 plays on pickup."""
from pathlib import Path
import random
import socket
import tempfile
import time
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
# skill id -> (status, strength, seconds): a strength of None keeps the game's own number for that status
EFFECTS = {
    9421: ('poison', 3, 8), 9422: ('stun', None, 2), 9423: ('lose_eq_def', 25, 10), 9424: ('reduce_avd', None, 8),
    9425: ('lose_mp', 30, 10), 9426: ('lose_eq_atk', 25, 10), 9427: ('poison', 5, 6), 9428: ('stun', None, 2.5),
    9429: ('reduce_atk_speed', 30, 10), 9430: ('slow', 60, 4), 9431: ('lose_jump', None, 8), 9432: ('reduce_bsk', None, 8),
    9433: ('slow', 70, 4), 9434: ('poison', 6, 10), 9435: ('stun', None, 3), 9436: ('stun', None, 2.5),
    9437: ('lose_jump', None, 10), 9438: ('stun', None, 3.5), 9439: ('slow', 80, 5), 9440: ('poison', 5, 10),
}
SIGNATURE_OF_MONSTER = {1_000_062: 9421, 1_000_063: 9422, 1_000_064: 9423, 1_000_065: 9424, 1_000_066: 9425, 1_000_067: 9426,
                        1_000_068: 9427, 1_000_069: 9428, 1_000_078: 9429, 1_000_079: 9430, 1_000_080: 9431, 1_000_081: 9432}
ELITE_OF = {**{base: 1_000_070 + i for i, base in enumerate(range(1_000_062, 1_000_070))},
            **{base: 1_000_082 + i for i, base in enumerate(range(1_000_078, 1_000_082))}}
SIGNATURE_OF_BOSS = {2_100_095: 9433, 2_100_096: 9434, 2_100_097: 9435, 2_100_102: 9436, 2_100_098: 9437, 2_100_099: 9438,
                     2_100_100: 9439, 2_100_101: 9440}


class SignatureSkillTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='signature-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.random = random.Random(4)
        s.sent = []
        s.send_text = s.sent.append
        s._send_stats = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def skill(self, skill_id):
        return self.catalog.get_skill_definition(skill_id)

    def test_every_skill_carries_its_status_strength_and_duration(self):
        for skill_id, (status, strength, seconds) in EFFECTS.items():
            skill = self.skill(skill_id)
            self.assertEqual((skill.effect_type, skill.effect_duration_ms(1)), (status, round(seconds * 1000)), skill_id)
            if strength is not None:
                self.assertEqual(skill.effect_value(1), strength, skill_id)

    def test_every_status_is_one_the_server_inflicts_on_players(self):
        self.assertTrue({status for status, _, _ in EFFECTS.values()} <= set(game.COMBAT_DEBUFF_TYPE_BY_EFFECT))

    def test_the_skills_describe_what_they_do(self):
        import sys
        sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
        import build_fire_temple_gameplay as story
        from patch_tsuchikage_model import fields, unpack
        root = fields(story.amf.Parser((WWW / 'dat/GameData.dat').read_bytes()).value())
        table = fields(unpack(fields(root['String'])['Skill']))
        entries = table
        for skill_id in EFFECTS:
            desc = fields(entries[f'{skill_id:07d}'])['desc']
            self.assertTrue(len(desc) > 15, skill_id)

    def test_each_monster_and_its_elite_casts_its_signature_skill(self):
        for base, skill_id in SIGNATURE_OF_MONSTER.items():
            for template in (base, ELITE_OF[base]):
                self.assertIn(skill_id, {a.skill_id for a in self.catalog.get_monster_definition(template).attacks}, template)

    def test_each_field_boss_casts_his_signature_skill(self):
        for boss, skill_id in SIGNATURE_OF_BOSS.items():
            self.assertIn(skill_id, {a.skill_id for a in self.catalog.get_monster_definition(boss).attacks}, boss)

    def test_a_hit_by_the_skill_puts_the_status_on_the_player(self):
        for skill_id, (status, _, seconds) in EFFECTS.items():
            self.store.state.active_skill_buffs.clear()
            applied = self.session._apply_player_skill_status(self.skill(skill_id), 1, source_character_id=0, source_monster_id=7)
            buff = self.store.state.active_skill_buffs.get(game.op(game.COMBAT_DEBUFF_TYPE_BY_EFFECT[status]))
            self.assertTrue(applied and buff is not None, skill_id)
            remaining = (buff['expires_at'] - int(time.time() * 1000)) / 1000
            self.assertTrue(seconds - 1 <= remaining <= seconds + 1, (skill_id, remaining))

    def test_the_art_exists(self):
        files = [f'swf/Skill/Skill_000_skill_{s:07d}.swf' for s in (*EFFECTS, 9441)]
        files += [f'swf/Skill/Skill_000_skill_{s:07d}_hit_0.swf' for s in EFFECTS]
        files.append('swf/Skill/Skill_000_skill_0009441_effect.swf')
        self.assertEqual([f for f in files if not (WWW / f).exists()], [])

    def test_picking_up_a_yuanbao_bag_plays_the_gold_burst(self):
        self.session._send_yuanbao_pickup_effect()
        packet = f'{game.op(game.ServerOpcode.GIVE_BUFF)}:{game.op(game.CombatBuffType.ADD_ATK)}&0&9441&1&2000'
        self.assertEqual(self.session.sent, [packet])

    def test_the_gold_burst_is_a_harmless_attack_buff_of_zero_strength(self):
        skill = self.skill(9441)
        self.assertEqual((skill.effect_type, skill.effect_value(1)), ('add_atk', 0))


if __name__ == '__main__':
    unittest.main()
