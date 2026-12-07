"""写轮眼/轮回眼 add a tenth of their authored values; bosses are cut to 80% (elites and plain monsters are not)."""
from pathlib import Path
from unittest.mock import patch
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
KAGE = 2_100_023


def authored(template_id, key):
    info = CATALOG._decode_section(CATALOG.raw_mobs[str(template_id)])['info']
    return int(info[key])


class BossNerfTests(unittest.TestCase):
    def test_a_boss_has_eighty_percent_of_its_authored_hp_attack_and_defence(self):
        definition = CATALOG.get_monster_definition(KAGE)
        self.assertEqual((definition.max_hp, definition.attack, definition.defence),
                         tuple(authored(KAGE, key) * 80 // 100 for key in ('maxHP', 'atk', 'def')))

    def test_a_plain_monster_keeps_its_authored_values(self):
        definition = CATALOG.get_monster_definition(1_000_067)
        self.assertEqual((definition.max_hp, definition.attack), (authored(1_000_067, 'maxHP'), authored(1_000_067, 'atk')))

    def test_an_elite_keeps_its_authored_values(self):
        definition = CATALOG.get_monster_definition(1_000_075)
        self.assertEqual(definition.max_hp, authored(1_000_075, 'maxHP'))


class EyeNerfTests(unittest.TestCase):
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

    def test_the_eye_stages_in_the_data_follow_the_budget_curve(self):
        susanoo = {a['type']: a['value'] for a in CATALOG.get_cultivation_stage('XieLunYan', 7)['attrs'].values()}
        self.assertEqual((susanoo['maxhp'], susanoo['atk'], susanoo['def']), (107_124, 153_035, 45_910))      # stage 7 on the 800万 budget curve (docs/数值方案2)
        six_paths = {a['type']: a['value'] for a in CATALOG.get_cultivation_stage('LunHuiYan', 9)['attrs'].values()}
        self.assertEqual((six_paths['maxhp'], six_paths['atk']), (1_800_000, 1_200_000))      # 六道 on the 800万 budget

    def test_the_small_counters_are_left_alone(self):
        values = {a['type']: a['value'] for a in CATALOG.get_cultivation_stage('XieLunYan', 7)['attrs'].values()}
        self.assertEqual((values['damage_reflect'], values['damage_reduce'], values['anqi_trigger']), (5, 4, 7))

    def test_the_sage_benchmark_is_the_fixed_part_of_the_sage_budget(self):
        self.assertEqual(self.session._sage_benchmark()['atk'], 20_000)

if __name__ == '__main__':
    unittest.main()
