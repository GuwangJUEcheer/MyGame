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

    def test_a_full_xielunyan_adds_a_tenth_of_its_authored_attack(self):
        stage = CATALOG.cultivation_max_stage('XieLunYan')
        self.store.state.progression.stages['写轮眼'] = stage
        self.store.state.progression.stage_progress['写轮眼'] = 10 ** 9
        full = self.session._xielunyan_current_attributes(stage)['atk']
        bonus = self.session._growth_attribute_bonuses()[game.CultivationAttribute.ATTACK]
        self.assertEqual(bonus, full // 10)

    def test_the_sage_benchmark_is_not_shrunk(self):
        self.assertEqual(self.session._sage_benchmark()['atk'], 420_000)


if __name__ == '__main__':
    unittest.main()
