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

from license_service import LicenseError, LicenseService, format_code, normalize_code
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
        return self.licenses.register(name, "test-only-password", self.code if code is None else code, HOME_IP)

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
        self.register("taken", code=self.code)
        other_code = [code for code in self.licenses.codes if not self.licenses.codes[code]["accountId"]][0]
        with self.assertRaises(ValueError):
            self.licenses.register("taken", "test-only-password", other_code, HOME_IP)
        self.assertEqual(self.licenses.codes[other_code]["accountId"], 0)

    def test_the_registering_ip_logs_in_without_a_code(self):
        account = self.register()
        self.licenses.check_login(self.accounts.account_by_id(account["id"]), "", HOME_IP)

    def test_a_new_ip_needs_the_code_and_is_remembered_afterwards(self):
        account = self.accounts.account_by_id(self.register()["id"])
        with self.assertRaises(LicenseError) as refused:
            self.licenses.check_login(account, "", OTHER_IP)
        self.licenses.check_login(account, self.code.lower(), OTHER_IP)
        self.licenses.check_login(account, "", OTHER_IP)
        self.assertTrue(refused.exception.needs_code)

    def test_a_code_cannot_be_spread_over_more_networks_than_the_limit(self):
        account = self.accounts.account_by_id(self.register()["id"])
        self.licenses.check_login(account, self.code, OTHER_IP)
        with self.assertRaises(LicenseError):
            self.licenses.check_login(account, self.code, "192.0.2.77")

    def test_another_accounts_code_does_not_unlock_a_new_ip(self):
        account = self.accounts.account_by_id(self.register()["id"])
        spare = [format_code(code) for code, record in self.licenses.codes.items() if not record["accountId"]][0]
        with self.assertRaises(LicenseError):
            self.licenses.check_login(account, spare, OTHER_IP)

    def test_an_account_from_before_licensing_binds_a_code_at_its_first_login(self):
        old = self.accounts.register("veteran", "test-only-password")
        with self.assertRaises(LicenseError):
            self.licenses.check_login(self.accounts.account_by_id(old["id"]), "", HOME_IP)
        self.licenses.check_login(self.accounts.account_by_id(old["id"]), self.code, HOME_IP)
        self.licenses.check_login(self.accounts.account_by_id(old["id"]), "", HOME_IP)

    def test_bindings_survive_a_restart(self):
        account = self.register()
        reloaded = LicenseService(self.licenses.path)
        reloaded.check_login(self.accounts.account_by_id(account["id"]), "", HOME_IP)

    def test_codes_ignore_case_and_dashes(self):
        self.assertEqual(normalize_code("ab12-cd34"), "AB12CD34")

    def test_a_switched_off_service_lets_anyone_register(self):
        open_service = LicenseService(Path(self.temp.name) / "off.json", required=False)
        self.assertEqual(open_service.register("free", "test-only-password", "", HOME_IP)["username"], "free")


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


if __name__ == "__main__":
    unittest.main()
