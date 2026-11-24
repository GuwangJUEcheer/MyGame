"""Native countdown packets, disposable item saves, and real Tsuchikage assets."""
import os
from pathlib import Path
import socket
import struct
import sys
import tempfile
import unittest
from unittest.mock import patch

_sandbox = tempfile.TemporaryDirectory(prefix="timed-items-tests-")
os.environ["NARUTO_MULTIPLAYER_ROOT"] = str(Path(_sandbox.name) / "accounts")
os.environ["NARUTO_SAVE_PATH"] = str(Path(_sandbox.name) / "default.json")
sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))

import fake_flash_server as game
import amf3rt as amf
import patch_tsuchikage_model as model


class CountdownTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="scroll-save-")
        self.path = Path(self.temp.name) / "player.json"
        self.store = game.SinglePlayerStore(self.path)
        self.connection = socket.socket()
        self.connection.bind(("127.0.0.1", 0))
        self.session = game.FakeFlashSession(self.connection, ("127.0.0.1", 0), "127.0.0.1", store=self.store)
        self.session.wire_mode = "text"
        self.messages = []
        self.session.send_text = self.messages.append

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def native_expiry(self, item):
        payload = self.session._original_item_payload(item)
        offset = struct.calcsize("<BiiHiii") + len(self.session._original_utf(self.session.character.name))
        expiry, unique_id = struct.unpack_from("<id", payload, offset)
        self.assertEqual(unique_id, float(item.unique_id))
        return expiry

    def test_all_seal_scrolls_start_half_hour_countdown_before_first_inventory_packet(self):
        epoch = 1_800_000_000
        for item_id in sorted(game.BAGUA_SEAL_REEL_ITEM_IDS):
            with patch.object(game.time, "time", return_value=epoch):
                item, created = self.session._add_inventory_item(item_id, 1)
            self.assertTrue(created)
            self.assertEqual(item.expires_at, epoch + 1800)
            self.assertEqual(self.native_expiry(item), epoch + 1800)
            self.assertEqual(int(self.session._encode_item_payload(item).split("&")[8]), epoch + 1800)

    def test_old_scroll_deadline_survives_updates_and_real_save_reload(self):
        item = game.InventoryItem(slot=1, item_id=15_031_002, expires_at=1_800_000_020, unique_id=123)
        self.store.state.inventory[1] = item
        self.store.save()
        self.store.flush_background_writes()
        loaded = game.SinglePlayerStore(self.path)
        try:
            restored = loaded.state.inventory[1]
            self.assertEqual(self.native_expiry(restored), item.expires_at)
            self.assertEqual(self.native_expiry(restored), item.expires_at)
            self.assertEqual(self.session._start_missing_item_countdowns(1_800_000_010), [])
        finally:
            loaded.flush_background_writes()

    def test_legacy_missing_deadline_is_saved_and_stamped_only_once(self):
        self.store.state.inventory[1] = game.InventoryItem(slot=1, item_id=15_031_001)
        stamped = self.session._start_missing_item_countdowns(1_800_000_000)
        self.assertEqual([item.slot for item in stamped], [1])
        self.assertEqual(self.native_expiry(stamped[0]), 1_800_001_800)
        self.assertEqual(self.session._start_missing_item_countdowns(1_800_000_100), [])
        self.assertEqual(stamped[0].expires_at, 1_800_001_800)

    def test_expired_scroll_disappears_while_permanent_items_remain(self):
        self.store.state.inventory = {
            1: game.InventoryItem(slot=1, item_id=15_031_001, expires_at=1_800_000_000),
            2: game.InventoryItem(slot=2, item_id=16_000_016),
        }
        self.session.entered_game = True
        self.session._item_expiry_next_check_at = 0
        with patch.object(game.time, "time", return_value=1_800_000_001):
            self.session._tick_item_expiry(1)
        self.assertEqual(set(self.store.state.inventory), {2})
        self.assertTrue(any("已过期消失" in text for text in self.messages))

    def test_a_new_kusanagi_sword_lasts_seven_days_from_the_moment_it_is_held(self):
        epoch = 1_800_000_000
        with patch.object(game.time, "time", return_value=epoch):
            item, _ = self.session._add_inventory_item(game.KUSANAGI_SWORD_ITEM_ID, 1)
        self.assertEqual(item.expires_at, epoch + 7 * 24 * 60 * 60)

    def test_a_kusanagi_sword_held_for_ever_gets_its_seven_days_once_and_then_disappears(self):
        epoch = 1_800_000_000
        item, _ = self.session._add_inventory_item(game.KUSANAGI_SWORD_ITEM_ID, 1)
        item.expires_at = 0                                   # one the character already carried, with no deadline
        self.assertEqual(self.session._start_missing_item_countdowns(epoch), [item])
        self.assertEqual(item.expires_at, epoch + 7 * 24 * 60 * 60)
        self.assertEqual(self.session._start_missing_item_countdowns(epoch + 100), [])
        self.session.entered_game = True
        with patch.object(game.time, "time", return_value=epoch + 7 * 24 * 60 * 60 + 1):
            self.session._item_expiry_next_check_at = 0
            self.session._tick_item_expiry(1)
        self.assertNotIn(item.slot, self.store.state.inventory)

    def test_the_true_kusanagi_of_the_artifact_war_keeps_the_wars_own_deadline(self):
        self.assertEqual(game._timed_item_lifetime_seconds(17_200_001), 0)

    def test_treasure_scroll_and_transform_card_keep_their_distinct_lifetimes(self):
        for item_id, duration in ((15_030_010, 1800), (1_210_517, 86400), (1_210_516, 0), (16_000_016, 0)):
            with patch.object(game.time, "time", return_value=1_800_000_000):
                item, _ = self.session._add_inventory_item(item_id, 1)
            expected = 1_800_000_000 + duration if duration else 0
            self.assertEqual(self.native_expiry(item), expected)


class TsuchikageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = (model.ROOT / "dat/GameData.dat").read_bytes()
        cls.art = model.character_art((model.ROOT / f"swf/Char/{model.CHARACTER}.swf").read_bytes())
        cls.candidate = model.patch(cls.source, cls.art)
        cls.before = model.fields(amf.Parser(cls.source).value())
        cls.after = model.fields(amf.Parser(cls.candidate).value())

    def test_patch_is_idempotent_and_keeps_every_unrelated_mob_and_configuration(self):
        self.assertEqual(model.patch(self.candidate, self.art), self.candidate)
        for section in self.before.keys() - {"Mob", "Etc"}:
            self.assertEqual(amf.write(self.before[section]), amf.write(self.after[section]), section)
        for section, changed in (("Mob", {"2100024"}), ("Etc", {"effects"})):
            for key, value in model.fields(self.before[section]).items():
                if key not in changed:
                    self.assertEqual(amf.write(value), amf.write(model.fields(self.after[section])[key]), (section, key))

    def test_all_boss_animations_resolve_to_actual_onoki_art_and_valid_hit_boxes(self):
        boss = model.fields(model.unpack(model.fields(self.after["Mob"])["2100024"]))
        original = model.fields(model.unpack(model.fields(self.before["Mob"])["2100024"]))
        for action in model.ANIMATIONS:
            frames = model.fields(boss[action])
            self.assertTrue(frames)
            for frame in frames.values():
                frame = model.fields(frame)
                value = model.fields(frame["value"])
                self.assertEqual(value["swfName"], model.CHARACTER)
                self.assertIn(value["className"], self.art)
                lt, rb = model.fields(frame["lt"]), model.fields(frame["rb"])
                self.assertLess(lt["x"], rb["x"])
                self.assertLess(lt["y"], rb["y"])
                self.assertLess(max(abs(v) for v in (*lt.values(), *rb.values())), 500)
        info, old_info = model.fields(boss["info"]), model.fields(original["info"])
        for key in old_info.keys() - {"portrait"}:
            self.assertEqual(amf.write(info[key]), amf.write(old_info[key]), key)
        self.assertEqual(model.fields(model.fields(info["portrait"])["value"])["swfName"], model.CHARACTER)

    def test_world_boss_list_has_new_portrait_without_changing_existing_pictures(self):
        before = model.fields(model.unpack(model.fields(self.before["Etc"])["effects"]))
        after = model.fields(model.unpack(model.fields(self.after["Etc"])["effects"]))
        for key in before.keys() - {"wangBossPic"}:
            self.assertEqual(amf.write(before[key]), amf.write(after[key]), key)
        pictures = model.fields(after["wangBossPic"])
        for key, value in model.fields(before["wangBossPic"]).items():
            if key != "11":
                self.assertEqual(amf.write(value), amf.write(pictures[key]))
        self.assertEqual(model.fields(model.fields(pictures["11"])["value"])["className"], "Effect_Wang_11")

    def test_portrait_swf_exports_loadable_bitmap_in_original_cell_dimensions(self):
        template = (model.ROOT / "swf/Effect/Effect_Wang_10.swf").read_bytes()
        packed, image = model.build_portrait(template, self.art)
        exported = model.character_art(packed)
        self.assertEqual(set(exported), {"Effect_Wang_11"})
        self.assertEqual(exported["Effect_Wang_11"].size, (174, 116))
        self.assertEqual(exported["Effect_Wang_11"].tobytes(), image.tobytes())


if __name__ == "__main__":
    unittest.main(verbosity=2)
