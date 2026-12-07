"""Activation codes: registering needs an unused code, a new IP needs the account's code once."""
import functools
import json
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer
from pathlib import Path
from unittest import mock
from urllib.error import HTTPError
from urllib.request import Request, urlopen

from license_service import LicenseError, LicenseService, normalize_code
import license_service
import static_flash_http
from multiplayer_backend import AccountService

HOME_IP = "203.0.113.5"
OTHER_IP = "198.51.100.9"


class LicenseServiceTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="license-")
        root = Path(self.temp.name)
        self.accounts = AccountService(root / "accounts.json", root / "characters", root / "absent.json")
        original = license_service.ACCOUNT_SERVICE
        license_service.ACCOUNT_SERVICE = self.accounts
        self.addCleanup(setattr, license_service, "ACCOUNT_SERVICE", original)
        self.addCleanup(self.temp.cleanup)
        self.licenses = LicenseService(root / "licenses.json")
        self.code = self.licenses.generate(2)[0]

    def register(self, name="buyer", code=None):
        account, token = self.licenses.register(name, "test-only-password", self.code if code is None else code, HOME_IP)
        return self.accounts.account_by_id(account["id"]), token

    def test_registering_without_a_code_is_refused(self):
        with self.assertRaises(LicenseError):
            self.register(code="")

    def test_an_unknown_code_is_refused(self):
        with self.assertRaises(LicenseError):
            self.register(code="AAAA-AAAA-AAAA-AAAA")

    def test_a_code_works_for_one_account_only(self):
        self.register("first")
        with self.assertRaises(LicenseError):
            self.register("second")

    def test_a_refused_registration_leaves_the_code_unused(self):
        self.register("taken")
        spare = self.licenses.generate(1)[0]
        with self.assertRaises(ValueError):
            self.licenses.register("taken", "test-only-password", spare, HOME_IP)
        self.assertEqual(self.licenses.rows()[-1]["username"], "")

    def test_the_registering_device_logs_in_with_its_token_and_no_code(self):
        account, token = self.register()
        self.assertEqual(self.licenses.admit(account, "", token, OTHER_IP), "")

    def test_a_device_without_the_token_needs_the_code_and_gets_its_own_token(self):
        account, _ = self.register()
        with self.assertRaises(LicenseError) as refused:
            self.licenses.admit(account, "", "", OTHER_IP)
        second = self.licenses.admit(account, self.code.lower(), "", OTHER_IP)
        self.assertEqual((refused.exception.needs_code, self.licenses.admit(account, "", second, OTHER_IP)), (True, ""))

    def test_a_guessed_token_is_not_accepted(self):
        account, _ = self.register()
        with self.assertRaises(LicenseError):
            self.licenses.admit(account, "", "not-a-real-token", HOME_IP)

    def test_a_code_enrols_no_more_devices_than_the_limit(self):
        account, _ = self.register()
        self.licenses.admit(account, self.code, "", OTHER_IP)
        with self.assertRaises(LicenseError):
            self.licenses.admit(account, self.code, "", "192.0.2.77")

    def test_resetting_devices_frees_the_seats_and_drops_old_tokens(self):
        account, token = self.register()
        self.licenses.reset_devices(self.code)
        with self.assertRaises(LicenseError):
            self.licenses.admit(account, "", token, HOME_IP)
        self.assertNotEqual(self.licenses.admit(account, self.code, "", HOME_IP), "")

    def test_a_revoked_code_locks_its_account_out(self):
        account, token = self.register()
        self.licenses.set_revoked(self.code, True)
        with self.assertRaises(LicenseError):
            self.licenses.admit(account, self.code, token, HOME_IP)

    def test_another_accounts_code_does_not_enrol_a_device(self):
        account, _ = self.register()
        spare = self.licenses.generate(1)[0]
        with self.assertRaises(LicenseError):
            self.licenses.admit(account, spare, "", OTHER_IP)

    def test_guessing_codes_is_blocked_after_too_many_failures(self):
        account, _ = self.register()
        for _ in range(license_service.MAX_FAILURES_PER_WINDOW):
            with self.assertRaises(LicenseError):
                self.licenses.admit(account, "WRONG-CODE", "", OTHER_IP)
        with self.assertRaises(LicenseError) as blocked:
            self.licenses.admit(account, self.code, "", OTHER_IP)
        self.assertFalse(blocked.exception.needs_code)

    def test_an_account_from_before_licensing_binds_a_code_at_its_first_login(self):
        old = self.accounts.register("veteran", "test-only-password")
        account = self.accounts.account_by_id(old["id"])
        with self.assertRaises(LicenseError):
            self.licenses.admit(account, "", "", HOME_IP)
        token = self.licenses.admit(account, self.code, "", HOME_IP)
        self.assertEqual(self.licenses.admit(account, "", token, HOME_IP), "")

    def test_the_file_keeps_only_a_hash_of_the_token_and_survives_a_restart(self):
        account, token = self.register()
        self.assertNotIn(token, self.licenses.path.read_text(encoding="utf-8"))
        self.assertEqual(LicenseService(self.licenses.path).admit(account, "", token, HOME_IP), "")

    def test_codes_ignore_case_and_dashes(self):
        self.assertEqual(normalize_code("ab12-cd34"), "AB12CD34")

    def test_a_switched_off_service_lets_anyone_register(self):
        open_service = LicenseService(Path(self.temp.name) / "off.json", required=False)
        self.assertEqual(open_service.register("free", "test-only-password", "", HOME_IP)[0]["username"], "free")


class LoginPageEndpointTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="license-http-")
        root = Path(self.temp.name)
        accounts = AccountService(root / "accounts.json", root / "characters", root / "absent.json")
        licenses = LicenseService(root / "licenses.json")
        self.code = licenses.generate(1)[0]
        for name, value in (("ACCOUNT_SERVICE", accounts), ("LICENSE_SERVICE", licenses)):
            patcher = mock.patch.object(static_flash_http, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        mock.patch.object(license_service, "ACCOUNT_SERVICE", accounts).start()
        self.addCleanup(mock.patch.stopall)
        handler = functools.partial(static_flash_http.FlashStaticHandler, directory=str(root))
        self.server = ThreadingHTTPServer(("127.0.0.1", 0), handler)
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)
        self.addCleanup(self.temp.cleanup)

    def post(self, path, body):
        request = Request(f"http://127.0.0.1:{self.server.server_port}{path}", data=json.dumps(body).encode(), headers={"Content-Type": "application/json"})
        try:
            with urlopen(request) as response:
                return response.status, json.load(response)
        except HTTPError as error:
            return error.code, json.load(error)

    def test_the_register_page_refuses_a_missing_code_and_accepts_a_real_one(self):
        account = {"username": "newbuyer", "password": "test-only-password"}
        refused = self.post("/api/account/register", account)
        accepted = self.post("/api/account/register", {**account, "licenseCode": self.code})
        self.assertEqual((refused[0], refused[1]["needsLicense"], accepted[0]), (403, True, 200))

    def test_a_registered_device_logs_in_with_its_token_and_a_bare_browser_is_asked_for_the_code(self):
        account = {"username": "tokenuser", "password": "test-only-password"}
        token = self.post("/api/account/register", {**account, "licenseCode": self.code})[1]["deviceToken"]
        with_token = self.post("/api/account/login", {**account, "deviceToken": token})
        bare = self.post("/api/account/login", account)
        self.assertEqual((with_token[0], bare[0], bare[1]["needsLicense"]), (200, 403, True))


class GameSocketLoginTests(unittest.TestCase):
    def test_a_bare_password_cannot_open_the_game_socket_while_licensing_is_required(self):
        import fake_flash_server as game

        session = mock.Mock()
        with mock.patch.object(game, "LICENSE_SERVICE", LicenseService(Path(tempfile.gettempdir()) / "unused-licenses.json")):
            refused = game.FakeFlashSession._authenticate_licensed(session, "someone", "right-password")
        self.assertEqual((refused, session.accounts.authenticate_game_login.called), (None, False))


class LaunchPassTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="launch-pass-")
        root = Path(self.temp.name)
        self.accounts = AccountService(root / "accounts.json", root / "characters", root / "absent.json")
        self.addCleanup(self.temp.cleanup)
        self.owner = self.accounts.register("owner", "test-only-password")
        self.other = self.accounts.register("other", "test-only-password")
        self.token = self.accounts.issue_native_launch_token(self.owner["id"])

    def use(self, username="owner", ip=HOME_IP):
        return self.accounts.consume_native_launch_token(username, self.token, ip)

    def test_a_pass_does_not_log_in_as_another_account(self):
        self.assertIsNone(self.use("other"))

    def test_a_pass_works_again_only_from_the_address_that_first_used_it(self):
        self.use()
        self.assertEqual((self.use(ip=OTHER_IP), self.use()["username"]), (None, "owner"))

    def test_a_stranger_cannot_burn_the_owners_pass(self):
        self.use("other")
        self.use(ip=HOME_IP)
        self.use(ip=OTHER_IP)
        self.assertIsNotNone(self.use())

    def test_a_pass_runs_out_after_a_few_uses(self):
        uses = [self.use() for _ in range(7)]
        self.assertEqual([value is not None for value in uses], [True] * 6 + [False])


if __name__ == "__main__":
    unittest.main()
