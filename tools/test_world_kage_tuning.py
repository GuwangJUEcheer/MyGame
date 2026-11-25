"""纲手 / 我爱罗 / 雷影 stay on the ground and swing faster; 纲手 heals herself and crits hard; 第七班 pays 100 尾兽残魂宝箱."""
from pathlib import Path
from unittest.mock import patch
import json
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
TSUNADE, GAARA, RAIKAGE = 2_100_080, 2_100_081, 2_100_083
CREATION_REBIRTH, PALM_SAGE = 3_001, 3_000


class KageTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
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
        self.patch.stop()

    def monster(self, template_id, hp_share=1.0):
        max_hp = CATALOG.get_monster_definition(template_id).max_hp
        return game.MonsterState(object_id=1, template_id=template_id, max_hp=max_hp, hp=round(max_hp * hp_share))

    def test_the_three_do_not_jump(self):
        self.assertEqual([CATALOG.get_monster_definition(t).can_jump for t in (TSUNADE, GAARA, RAIKAGE)], [False] * 3)

    def test_they_swing_every_0_6_seconds_and_other_bosses_every_1_25(self):
        for template in (TSUNADE, GAARA, RAIKAGE):
            self.assertEqual(self.session._monster_attack_interval(self.monster(template)), 0.6)
        self.assertEqual(self.session._monster_attack_interval(self.monster(2_100_085)), 1.25)

    def test_tsunade_knows_creation_rebirth_and_palm_sage(self):
        skills = {attack.skill_id for attack in CATALOG.get_monster_definition(TSUNADE).attacks}
        self.assertTrue({CREATION_REBIRTH, PALM_SAGE, 9_406} <= skills)

    def test_creation_rebirth_and_palm_sage_heal_her_and_never_past_full(self):
        tsunade = self.monster(TSUNADE, 0.5)
        before = tsunade.hp
        self.session._activate_copy_monster_buff(tsunade, CREATION_REBIRTH, 0.0)
        self.assertEqual(tsunade.hp - before, tsunade.max_hp * 8 // 100)
        self.session._activate_copy_monster_buff(tsunade, PALM_SAGE, 0.0)
        self.assertEqual(tsunade.hp, before + tsunade.max_hp * 11 // 100)
        full = self.monster(TSUNADE)
        self.session._activate_copy_monster_buff(full, CREATION_REBIRTH, 0.0)
        self.assertEqual(full.hp, full.max_hp)

    def test_her_critical_hits_do_four_times_the_damage_and_the_others_twice(self):
        self.assertEqual(game.WORLD_KAGE_CRITICAL_MULTIPLIER, {TSUNADE: 4})
        self.assertEqual(game.WORLD_KAGE_CRITICAL_MULTIPLIER.get(GAARA, game.FakeFlashSession.CRITICAL_DAMAGE_MULTIPLIER), 2)

    def test_the_seventh_squad_pays_a_hundred_tailed_beast_chests_and_the_rest_as_before(self):
        prize = dict(game.FakeFlashSession._copy_prize(5, game.COPY_REWARD_MULTIPLIER))
        authored = dict(CATALOG.copy_rewards(5))
        self.assertEqual(prize[11_010_091], 100)
        self.assertEqual({k: v for k, v in prize.items() if k != 11_010_091},
                         {k: v * game.COPY_REWARD_MULTIPLIER for k, v in authored.items() if k != 11_010_091})
        self.assertEqual(CATALOG.get_item_definition(11_010_091).name, '尾兽残魂宝箱')

    def test_the_other_copies_pay_what_they_did(self):
        prize = game.FakeFlashSession._copy_prize(4, game.COPY_REWARD_MULTIPLIER)
        self.assertEqual(prize, tuple((i, n * game.COPY_REWARD_MULTIPLIER) for i, n in CATALOG.copy_rewards(4)))


class GiftTests(unittest.TestCase):
    def gifts(self):
        path = Path(__file__).resolve().parents[1] / 'save/activity_gifts.json'
        if not path.exists():
            self.skipTest('no local save folder')
        return {g['id']: g for g in json.loads(path.read_text(encoding='utf-8'))['gifts']}

    def test_the_unclaimed_ninjutsu_book_gifts_are_gone(self):
        gifts = self.gifts()
        self.assertNotIn(6_100_036, gifts)
        self.assertNotIn(6_100_039, gifts)

    def test_there_is_a_gift_of_upgrade_stones(self):
        self.assertEqual(self.gifts()[6_100_042]['items'], [[16_000_122, 999]])


if __name__ == '__main__':
    unittest.main()
