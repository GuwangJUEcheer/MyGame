"""模拟充值: a signed-in player adds a fixed 元宝 package to their own character from the web page."""
import functools
import json
import os
import re
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer
from pathlib import Path
from unittest import mock
from urllib.error import HTTPError
from urllib.request import Request, urlopen

import fake_flash_server as game
import gm_admin
import static_flash_http
from license_service import LicenseService


class SimulatedRechargeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="simulated-recharge-")
        root = Path(self.temp.name)
        self.accounts = game.AccountService(root / "accounts.json", root / "characters", root / "absent-legacy.json")
        self.hub = game.MultiplayerHub(self.accounts)
        self.own_character = self.register("rechargeuser", "rich")
        self.other_character = self.register("otheruser", "poor")
        for module, name, value in (
            (game, "ACCOUNT_SERVICE", self.accounts),
            (game, "DEFAULT_HUB", self.hub),
            (static_flash_http, "ACCOUNT_SERVICE", self.accounts),
            (static_flash_http, "LICENSE_SERVICE", LicenseService(root / "licenses.json", required=False)),
        ):
            patcher = mock.patch.object(module, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        handler = functools.partial(static_flash_http.FlashStaticHandler, directory=str(root))
        self.server = ThreadingHTTPServer(("127.0.0.1", 0), handler)
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)

    def tearDown(self):
        self.temp.cleanup()

    def register(self, username, character_name):
        account = self.accounts.account_by_id(self.accounts.register(username, "test-only-password")["id"])
        return self.accounts.create_character(account, character_name)

    def post(self, path, body, token=""):
        request = Request(
            f"http://127.0.0.1:{self.server.server_port}{path}",
            data=json.dumps(body).encode("utf-8"),
            headers={"Content-Type": "application/json", "X-Naruto-Player-Token": token},
        )
        try:
            with urlopen(request) as response:
                return response.status, json.load(response)
        except HTTPError as error:
            return error.code, json.load(error)

    def login(self, username="rechargeuser"):
        _, data = self.post("/api/account/login", {"username": username, "password": "test-only-password"})
        return data["playerApiToken"]

    def stored_state(self, character):
        return self.hub.character_store(self.accounts.character_path(character)).state

    def test_a_player_adds_a_package_to_their_own_character(self):
        status, result = self.post(
            "/api/player/simulate-recharge", {"characterId": self.own_character["id"], "yuan": 68}, self.login()
        )
        state = self.stored_state(self.own_character)
        self.assertEqual((status, result["cashAdded"], state.cash_money, state.recharge_total), (200, 680, 680, 680))

    def test_a_player_cannot_recharge_someone_elses_character(self):
        status, _ = self.post(
            "/api/player/simulate-recharge", {"characterId": self.other_character["id"], "yuan": 6}, self.login()
        )
        self.assertEqual((status, self.stored_state(self.other_character).cash_money), (403, 0))

    def test_an_amount_outside_the_packages_is_refused(self):
        status, _ = self.post(
            "/api/player/simulate-recharge", {"characterId": self.own_character["id"], "yuan": 1}, self.login()
        )
        self.assertEqual((status, self.stored_state(self.own_character).cash_money), (400, 0))

    def test_without_a_login_nothing_is_credited(self):
        status, _ = self.post("/api/player/simulate-recharge", {"characterId": self.own_character["id"], "yuan": 6})
        self.assertEqual((status, self.stored_state(self.own_character).cash_money), (401, 0))

    def test_the_big_packages_credit_ten_times_their_price(self):
        status, result = self.post(
            "/api/player/simulate-recharge", {"characterId": self.own_character["id"], "yuan": 1_000_000}, self.login()
        )
        self.assertEqual((status, result["cashAdded"]), (200, 10_000_000))

    def test_a_recharge_past_two_billion_keeps_two_billion(self):
        token = self.login()
        for _ in range(21):                 # 21 packages of 100 million: the last one only partly fits
            _, result = self.post("/api/player/simulate-recharge", {"characterId": self.own_character["id"], "yuan": 10_000_000}, token)
        self.assertEqual((result["cashMoney"], self.stored_state(self.own_character).cash_money), (2_000_000_000, 2_000_000_000))

    def test_the_page_offers_every_package_the_server_accepts(self):
        page = (Path(__file__).resolve().parents[1] / "www" / "recharge.html").read_text(encoding="utf-8")
        offered = {int(yuan) for yuan in re.findall(r"\[(\d+), \d+\]", page.split("var PACKAGES")[1].split(";")[0])}
        self.assertEqual(offered, set(gm_admin.SIMULATED_RECHARGE_PACKAGES))

    def test_the_switch_turns_the_page_off(self):
        token = self.login()
        with mock.patch.dict(os.environ, {"NARUTO_SIMULATED_RECHARGE": "0"}):
            status, _ = self.post("/api/player/simulate-recharge", {"characterId": self.own_character["id"], "yuan": 6}, token)
            labels = [link["label"] for link in static_flash_http.runtime_top_links("127.0.0.1:19280")]
        self.assertEqual((status, "充值" in labels), (403, False))

    def test_the_top_links_gain_a_recharge_entry(self):
        links = static_flash_http.runtime_top_links("127.0.0.1:19280")
        recharge = next(link for link in links if link["label"] == "充值")
        self.assertTrue(recharge["url"].endswith("/recharge.html"))


if __name__ == "__main__":
    unittest.main()
