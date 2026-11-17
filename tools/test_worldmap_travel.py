"""Native map resource contract and real transfers with disposable player saves."""
import json
import os
from pathlib import Path
import socket
import struct
import sys
import tempfile
import time
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET

# Keep activity state isolated before the server module is imported.
GM_TEMP = tempfile.TemporaryDirectory(prefix='worldmap-travel-gm-')
os.environ.setdefault('NARUTO_GM_STATE_PATH', str(Path(GM_TEMP.name) / 'gm.json'))
import fake_flash_server as game
sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import build_worldmap_travel as art
from PIL import Image


class ResourceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.backup = Path((art.AUDIT / 'backup-path.txt').read_text(encoding='utf-8'))
        cls.before = (cls.backup / 'www/act_web_nya_208_isolated/dat/GameData.dat').read_bytes()
        cls.after = (art.CANDIDATE / 'dat/GameData.dat').read_bytes()
        cls.old = art.fields(art.amf.Parser(cls.before).value())
        cls.new = art.fields(art.amf.Parser(cls.after).value())
        cls.xml = ET.parse(art.AUDIT / 'after.xml').getroot()

    def test_only_worldmap_data_changes_and_old_destinations_survive(self):
        for key in self.old.keys() - {'Etc'}:
            self.assertEqual(art.amf.write(self.old[key]), art.amf.write(self.new[key]), key)
        a, b = art.fields(self.old['Etc']), art.fields(self.new['Etc'])
        for key in a.keys() - {'WorldMap'}:
            self.assertEqual(art.amf.write(a[key]), art.amf.write(b[key]), key)
        a, b = art.fields(art.unpack(a['WorldMap'])), art.fields(art.unpack(b['WorldMap']))
        self.assertEqual(art.amf.write(a['back']), art.amf.write(b['back']))
        old, new = art.fields(a['front']), art.fields(b['front'])
        for key, value in old.items():
            self.assertEqual(art.amf.write(value), art.amf.write(new[key]), key)
        self.assertEqual(set(new) - set(old), {'13', '14'})

    def test_data_patch_is_idempotent_and_authority_matches(self):
        manifest = json.loads((art.CANDIDATE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        self.assertEqual(manifest['runtimeGameDataSha256'], art.digest(self.after))
        self.assertEqual(art.patch_data(self.after, manifest), (self.after, manifest))

    def test_every_destination_has_named_button_and_flag(self):
        catalog = game.GameDataCatalog(art.CANDIDATE / 'dat/GameData.dat')
        front = art.fields(art.fields(art.unpack(art.fields(self.new['Etc'])['WorldMap']))['front'])
        sprite = next(t for t in self.xml.find('tags') if t.get('spriteId') == '42')
        names = [t.get('name') for t in sprite.find('subTags') if t.get('name')]
        for index in range(15):
            self.assertEqual(names.count(f'worldMapItem_{index + 1}'), 1)
            self.assertEqual(names.count(f'bangqi_{index + 1}'), 1)
            item = art.fields(front[str(index)])
            self.assertIsNotNone(catalog.get_map(int(item['mapid'])))
        for d in art.DESTINATIONS:
            row = art.fields(front[str(d['index'])])
            self.assertEqual(row['mapid'], d['mapid'])
            target = catalog.get_map(int(row['mapid']))
            self.assertEqual(target.required_level, row['reqLevel'])
            self.assertIn(str(row['portalId']), target.portals)

    def test_original_native_tags_abc_and_button_positions_are_preserved(self):
        before_header, before = art.swf_parts((self.backup / 'www/act_web_nya_208_isolated' / art.FRONT).read_bytes())
        after_header, after = art.swf_parts((art.CANDIDATE / art.FRONT).read_bytes())
        self.assertEqual(before_header, after_header)
        sprite = lambda pair: pair[0] == 39 and struct.unpack_from('<H', pair[1])[0] == 42
        for pair in before:
            if sprite(pair):
                updated = next(p for p in after if sprite(p))[1]
                for old_tag in art.tag_stream(pair[1][4:]):
                    self.assertIn(old_tag, art.tag_stream(updated[4:]))
            else:
                self.assertIn(pair, after)
        self.assertEqual([p for p in before if p[0] == 82], [p for p in after if p[0] == 82])

    def test_new_click_targets_contain_only_shapes_and_are_within_map(self):
        tags = list(self.xml.find('tags'))
        parent = next(t for t in tags if t.get('spriteId') == '42')
        for number in (14, 15):
            placement = next(t for t in parent.find('subTags') if t.get('name') == f'worldMapItem_{number}')
            button = next(t for t in tags if t.get('spriteId') == placement.get('characterId'))
            children = [t for t in button.find('subTags') if t.get('type') == 'PlaceObject2Tag']
            self.assertEqual(len(children), 1)
            self.assertTrue(any(t.get('shapeId') == children[0].get('characterId') for t in tags))
            matrix = placement.find('matrix')
            x, y = int(matrix.get('translateX')) / 20, int(matrix.get('translateY')) / 20
            self.assertTrue(0 <= x <= 745 - 80 and 0 <= y <= 422 - 86)

    def test_model_icons_have_visible_art_and_real_transparency(self):
        for d in art.DESTINATIONS:
            image = Image.open(art.ART / 'icons' / (d['stem'] + '.png'))
            self.assertEqual(image.size, (80, 86))
            self.assertEqual(image.getchannel('A').getextrema(), (0, 255))
            self.assertGreater(sum(a > 128 for a in image.getchannel('A').get_flattened_data()), 1400)


class TravelTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(art.CANDIDATE / 'dat/GameData.dat')
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='worldmap-travel-player-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.s = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s = self.s
        s.entered_game = True
        s.character.level = 100
        s.character.vip = False
        s.store.state.vip_expires_at = 0
        s.character.map_id = 100000000
        s.current_map = self.catalog.get_map(100000000)
        s.store.state.inventory.clear()
        s.store.state.pets.clear()
        s.store.state.inventory[1] = game.InventoryItem(slot=1, item_id=16000010, quantity=3)
        s._trigger_editor_events = lambda *args, **kwargs: None
        s._refresh_scheduled_map_bgm_config = lambda: None
        self.messages = []
        s.send_text = self.messages.append
        s.send_original_packet = lambda *args: None

    def tearDown(self):
        self.store.flush_background_writes()
        self.s._outbound_stop.set()
        self.s._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def travel(self, mapid):
        self.s.handle_move_to_npc_map(f'{game.op(game.ClientOpcode.MOVETO_NPCMAP)}:0:{mapid}:0:1:0')

    def test_both_map_buttons_transfer_and_charge_one_crane_at_level_100(self):
        for d in art.DESTINATIONS:
            with self.subTest(map=d['mapName']):
                old = self.s._inventory_item_quantity(16000010)
                self.travel(d['mapid'])
                self.assertEqual(self.s.character.map_id, int(d['mapid']))
                self.assertEqual(self.s._inventory_item_quantity(16000010), old - 1)
                self.assertIsNone(self.s.active_copy_id)
                self.assertIn(int(d['mapid']), self.store.state.progression.visited_maps)
                self.store.flush_background_writes()
                self.assertIn(str(d['mapid']), self.store.path.read_text(encoding='utf-8'))

    def test_level_99_rejects_both_destinations_without_spending_cranes(self):
        self.s.character.level = 99
        for d in art.DESTINATIONS:
            self.travel(d['mapid'])
            self.assertEqual(self.s.character.map_id, 100000000)
            self.assertEqual(self.s._inventory_item_quantity(16000010), 3)
        self.assertTrue(any('100' in text for text in self.messages))

    def test_vip_card_transfers_to_both_without_cranes(self):
        self.s.character.vip = True
        self.store.state.vip_expires_at = int(time.time()) + 3600
        self.store.state.inventory.clear()
        for d in art.DESTINATIONS:
            self.travel(d['mapid'])
            self.assertEqual(self.s.character.map_id, int(d['mapid']))

    def test_missing_crane_or_expired_vip_does_not_transfer(self):
        self.store.state.inventory.clear()
        self.travel('113010000')
        self.assertEqual(self.s.character.map_id, 100000000)
        self.s.character.vip = True
        self.store.state.vip_expires_at = int(time.time()) - 1
        self.travel('114010000')
        self.assertEqual(self.s.character.map_id, 100000000)

    def test_copy_restriction_does_not_spend_cranes(self):
        for attribute in ('active_copy_id', 'active_hero_copy_id'):
            setattr(self.s, attribute, 1)
            self.travel('114010000')
            self.assertEqual(self.s.character.map_id, 100000000)
            self.assertEqual(self.s._inventory_item_quantity(16000010), 3)
            setattr(self.s, attribute, None)

    def test_live_boss_combat_lock_still_blocks_worldmap_transfers(self):
        self.s.character.map_id = 114040000
        self.s.current_map = self.catalog.get_map(114040000)
        self.s._prepare_map_objects()
        boss = next(m for m in self.s.monsters.values() if m.template_id == 2100025)
        self.s._mark_boss_combat(boss)
        self.assertGreater(self.s._boss_teleport_lock_remaining(), 0)
        self.travel('113010000')
        self.assertEqual(self.s.character.map_id, 114040000)
        self.assertEqual(self.s._inventory_item_quantity(16000010), 3)


if __name__ == '__main__':
    unittest.main()
