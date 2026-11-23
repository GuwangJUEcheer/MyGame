"""宇智波鼬 and 佩恩六道 bring out a second phase when their first phase falls."""
import contextlib
import io
from pathlib import Path
import random
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
ITACHI, PAIN = 2_100_008, 2_100_009
ITACHI_MAP = 109_040_000
TSUKUYOMI, AMATERASU = 3204, 3205
OPENED_BLADE_ATK, OPENED_BLADE_HP = 6500 + 600, 100_000


class SecondPhaseTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='second-phase-player-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.character.level = 150
        s.character.map_id = ITACHI_MAP
        s.current_map = self.catalog.get_map(ITACHI_MAP)
        s.character.max_hp = s.character.hp = 1_000_000
        s.store.state.inventory.clear()
        s.send_text = lambda *args: None
        s.send_original_packet = lambda *args: None
        s._trigger_editor_events = lambda *args, **kwargs: None
        s.monsters.clear()
        s.drops.clear()
        s.world_state = game.WorldMapState(s.monsters, s.drops, s.chests)
        s.random = random.Random(7)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def kill(self, template_id, **flags):
        monster = game.MonsterState(template_id=template_id, x=1000, y=800, hp=0, max_hp=1, **flags)
        self.session.monsters[monster.object_id] = monster
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._handle_monster_killed(monster)
        return monster

    def alive_templates(self):
        return sorted(m.template_id for m in self.session.monsters.values() if m.second_phase and m.hp > 0)

    def item_drops(self):
        return [d for d in self.session.drops.values() if not d.is_money]

    def test_itachi_phase_two_adds_the_opened_blade_and_two_skills(self):
        one, two = (self.catalog.get_monster_definition(t) for t in (ITACHI, game.ITACHI_PHASE_TWO))
        weakened = lambda value: value * game.BOSS_STAT_PERCENT // 100
        self.assertEqual(two.level, 120)
        self.assertAlmostEqual(two.attack - one.attack, weakened(OPENED_BLADE_ATK), delta=1)
        self.assertAlmostEqual(two.max_hp - one.max_hp, weakened(OPENED_BLADE_HP), delta=1)
        self.assertTrue({TSUKUYOMI, AMATERASU} <= {attack.skill_id for attack in two.attacks})

    def test_pain_phase_two_is_ten_times_phase_one_at_level_150(self):
        one = self.catalog.get_monster_definition(PAIN)
        for template_id in game.WORLD_BOSS_SECOND_PHASE[PAIN].bodies:
            body = self.catalog.get_monster_definition(template_id)
            self.assertEqual((body.level, body.max_hp, body.attack), (150, one.max_hp * 10, one.attack * 10))

    def test_killing_itachi_brings_out_his_susanoo(self):
        self.kill(ITACHI)
        self.assertEqual(self.alive_templates(), [game.ITACHI_PHASE_TWO])

    def test_killing_pain_brings_out_six_paths_and_nagato(self):
        self.kill(PAIN)
        self.assertEqual(self.alive_templates(), sorted(game.WORLD_BOSS_SECOND_PHASE[PAIN].bodies))

    def test_phase_two_bodies_never_respawn(self):
        body = self.kill(game.ITACHI_PHASE_TWO, second_phase=True)
        definition = self.catalog.get_monster_definition(body.template_id)
        self.assertEqual(self.session._monster_respawn_delay(body, definition), float('inf'))

    def test_itachi_phase_two_drops_ten_cards_and_fifty_of_every_spirit(self):
        self.kill(game.ITACHI_PHASE_TWO, second_phase=True)
        drops = self.item_drops()
        cards = set(self.catalog.collection_card_candidates())
        spirits = {d.item_id: d.quantity for d in drops if d.item_id in game.SHARINGAN_SPIRIT_ITEM_IDS}
        self.assertEqual(sum(d.item_id in cards for d in drops), 10)
        self.assertEqual(spirits, {item_id: 50 for item_id in game.SHARINGAN_SPIRIT_ITEM_IDS})

    def test_nagato_drops_ten_cards_and_a_hundred_lunhui_spirits(self):
        self.kill(game.NAGATO_PHASE_TWO, second_phase=True)
        drops = self.item_drops()
        cards = set(self.catalog.collection_card_candidates())
        boxes = sum(d.quantity for d in drops if d.item_id == game.LUNHUI_SPIRIT_BOX_ID)
        self.assertEqual((sum(d.item_id in cards for d in drops), boxes), (10, 100))

    def test_the_six_paths_drop_nothing(self):
        self.kill(game.WORLD_BOSS_SECOND_PHASE[PAIN].bodies[0], second_phase=True)
        self.assertEqual(self.item_drops(), [])
