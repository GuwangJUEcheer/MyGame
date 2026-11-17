"""雷影 calls 奇拉比 at half HP (a 50% chance, once per life); 奇拉比 turns into the 八尾, which pays cards."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
LIGHTNING = game.LIGHTNING_SHADOW_ID


class KillerBeeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='killer-bee-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s._is_wild_boss = lambda monster, definition: True
        s._spawn_second_phase_body = Mock()
        s._broadcast_scrolling_announcement = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def lightning_shadow(self, hp_fraction=1.0):
        definition = self.catalog.get_monster_definition(LIGHTNING)
        return game.MonsterState(template_id=LIGHTNING, max_hp=definition.max_hp, hp=round(definition.max_hp * hp_fraction))

    def roll(self, value):
        self.session.random = Mock(random=Mock(return_value=value))

    def test_the_brothers_exist_as_bosses_with_their_names(self):
        names = [self.catalog.get_monster_definition(template).name
                 for template in (game.KILLER_BEE_SUMMON_ID, game.EIGHT_TAILS_ID)]
        self.assertEqual(names, ['【召唤】奇拉比', '【八尾】牛鬼'])

    def test_a_lucky_roll_at_half_hp_summons_the_brother(self):
        self.roll(0.49)
        monster = self.lightning_shadow(0.6)
        self.session._maybe_summon_killer_bee(monster, monster.max_hp // 5)
        self.session._spawn_second_phase_body.assert_called_once_with(
            game.KILLER_BEE_SUMMON_ID, monster, game.KILLER_BEE_SUMMON_OFFSET)

    def test_an_unlucky_roll_summons_nobody(self):
        self.roll(0.5)
        monster = self.lightning_shadow(0.6)
        self.session._maybe_summon_killer_bee(monster, monster.max_hp // 5)
        self.session._spawn_second_phase_body.assert_not_called()

    def test_above_half_hp_nothing_is_rolled(self):
        self.roll(0.0)
        monster = self.lightning_shadow(1.0)
        self.session._maybe_summon_killer_bee(monster, monster.max_hp // 10)
        self.session._spawn_second_phase_body.assert_not_called()

    def test_the_roll_happens_once_per_life(self):
        self.roll(0.0)
        monster = self.lightning_shadow(0.6)
        self.session._maybe_summon_killer_bee(monster, monster.max_hp // 5)
        monster.hp -= monster.max_hp // 5
        self.session._maybe_summon_killer_bee(monster, monster.max_hp // 10)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 1)

    def test_a_new_life_rolls_again(self):
        self.roll(0.0)
        monster = self.lightning_shadow(0.6)
        self.session._maybe_summon_killer_bee(monster, monster.max_hp // 5)
        monster.hp = monster.max_hp
        self.session._maybe_summon_killer_bee(monster, 1)
        monster.hp -= monster.max_hp // 2
        self.session._maybe_summon_killer_bee(monster, 1)
        self.assertEqual(self.session._spawn_second_phase_body.call_count, 2)

    def test_the_brother_turns_into_the_eight_tails(self):
        self.assertEqual(game.ALL_SECOND_PHASES[game.KILLER_BEE_SUMMON_ID].bodies, (game.EIGHT_TAILS_ID,))

    def test_the_eight_tails_pays_ten_album_cards(self):
        rows = self.session._second_phase_drop_rows(game.EIGHT_TAILS_ID)
        self.assertEqual(len(rows), game.SECOND_PHASE_CARD_COUNT)


if __name__ == '__main__':
    unittest.main()
