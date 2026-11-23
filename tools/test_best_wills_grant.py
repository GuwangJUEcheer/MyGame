"""The strongest level-20 Will of every kind is put into the 意志背包 once, and what they give is added when equipped."""
from pathlib import Path
from unittest.mock import patch
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
# the largest value of each attribute a Will gives, at level 20
STRONGEST = {'maxmp': 201, 'def': 505, 'avd': 506, 'atk': 701, 'bsk': 507, 'atkspeed': 508, 'wlkspeed': 703,
             'damage_reduce': 802, 'damage_reflect': 801, 'maxhp': 702, 'anqi_trigger': 504}


class BestWillsTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.progression = self.store.state.progression
        self.progression.spirit_items.clear()
        self.progression.spirit_pack_limit = 5
        self.progression.stage_progress.pop(game.FakeFlashSession.BEST_WILLS_GRANT_KEY, None)    # a new character has had no grant yet

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def bag(self):
        return {w.item_id: w for w in self.progression.spirit_items if w.slot > 0}

    def test_the_strongest_will_of_each_kind_is_chosen(self):
        self.assertEqual(self.session._best_will_per_attribute(), sorted(STRONGEST.values()))

    def test_all_of_them_go_into_the_bag_at_level_20_with_the_experience_of_level_20(self):
        self.session._grant_best_wills_once()
        wills = self.bag()
        self.assertEqual(sorted(wills), sorted(STRONGEST.values()))
        for item_id, will in wills.items():
            self.assertEqual((will.level, will.experience, will.color),
                             (20, CATALOG.spirit_level_threshold(item_id, 20), self.session._spirit_color_id(item_id)), item_id)

    def test_the_bag_grows_to_hold_them_and_the_slots_are_distinct(self):
        self.session._grant_best_wills_once()
        slots = sorted(w.slot for w in self.progression.spirit_items)
        self.assertEqual((len(set(slots)), self.progression.spirit_pack_limit), (len(STRONGEST), len(STRONGEST)))
        self.assertEqual(slots, list(range(1, len(STRONGEST) + 1)))

    def test_a_will_already_owned_at_level_20_is_not_given_again(self):
        self.progression.spirit_items.append(game.SpiritState(
            item_id=701, color=self.session._spirit_color_id(701), slot=-1, experience=1, level=20))
        self.session._grant_best_wills_once()
        self.assertEqual([w.item_id for w in self.progression.spirit_items].count(701), 1)
        self.assertEqual(len(self.progression.spirit_items), len(STRONGEST))

    def test_it_happens_only_once(self):
        self.session._grant_best_wills_once()
        self.progression.spirit_items.clear()
        self.session._grant_best_wills_once()
        self.assertEqual(self.progression.spirit_items, [])

    def test_equipping_one_adds_its_value_to_the_character(self):
        self.session._grant_best_wills_once()
        before = self.session._growth_attribute_bonuses()[game.CultivationAttribute.ATTACK]
        self.bag()[701].slot = -1
        after = self.session._growth_attribute_bonuses()[game.CultivationAttribute.ATTACK]
        self.assertEqual(after - before, CATALOG.spirit_attribute_values(701, 20)['atk'])


if __name__ == '__main__':
    unittest.main()
