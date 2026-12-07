"""Activation codes: only people who bought a license may own an account.

A code is bound to one account for good. Registering needs an unused code; logging in from an IP the account has not used before needs the account's code once, and the IP is remembered afterwards, up to MAX_IPS_PER_CODE (a shared or cloud-PC-farmed code runs out of IPs).
Accounts that existed before licensing have no code yet: their first login asks for one and binds it.
"""
from __future__ import annotations

import json
import os
import secrets
import threading
import time
from pathlib import Path
from typing import Any

from multiplayer_backend import ACCOUNT_SERVICE, MULTIPLAYER_ROOT

LICENSE_PATH = MULTIPLAYER_ROOT / "licenses.json"
CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"   # no 0/O/1/I, easy to read out loud
CODE_GROUPS = 4
CODE_GROUP_LENGTH = 4
LOOPBACK_ADDRESSES = frozenset({"127.0.0.1", "::1"})
MAX_IPS_PER_CODE = int(os.environ.get("NARUTO_LICENSE_MAX_IPS", "2"))   # one home plus one spare; a cloud-PC farm hits this wall


class LicenseError(ValueError):
    """The request is refused; `needs_code` tells the page to show the activation-code box."""

    def __init__(self, message: str, *, needs_code: bool = False):
        super().__init__(message)
        self.needs_code = needs_code


def normalize_code(raw: str) -> str:
    return "".join(character for character in str(raw).upper() if character.isalnum())


def format_code(normalized: str) -> str:
    return "-".join(
        normalized[start:start + CODE_GROUP_LENGTH]
        for start in range(0, len(normalized), CODE_GROUP_LENGTH)
    )


def client_ip(handler: Any) -> str:
    """The caller's address; a forwarded header is believed only when the proxy in front of us is local."""
    address = str(handler.client_address[0])
    forwarded = str(handler.headers.get("X-Forwarded-For", "")).split(",")[0].strip()
    if address in LOOPBACK_ADDRESSES and forwarded:
        return forwarded
    return address


class LicenseService:
    def __init__(self, path: Path = LICENSE_PATH, *, required: bool = True):
        self.path = path
        self.required = required
        self.lock = threading.RLock()
        self.codes: dict[str, dict[str, Any]] = self._load()

    def _load(self) -> dict[str, dict[str, Any]]:
        if not self.path.is_file():
            return {}
        return json.loads(self.path.read_text(encoding="utf-8")).get("codes", {})

    def _save_locked(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        temporary = self.path.with_name(f".{self.path.name}.{os.getpid()}.tmp")
        temporary.write_text(json.dumps({"codes": self.codes}, ensure_ascii=False, indent=2), encoding="utf-8")
        temporary.replace(self.path)

    def generate(self, count: int, note: str = "") -> list[str]:
        with self.lock:
            created: list[str] = []
            while len(created) < count:
                normalized = "".join(secrets.choice(CODE_ALPHABET) for _ in range(CODE_GROUPS * CODE_GROUP_LENGTH))
                if normalized in self.codes:
                    continue
                self.codes[normalized] = {"createdAt": int(time.time()), "note": note, "accountId": 0, "ips": []}
                created.append(format_code(normalized))
            self._save_locked()
            return created

    def register(self, username: str, password: str, raw_code: str, ip: str) -> dict[str, Any]:
        """Create the account only when the code is real and unused, then bind the code and remember the IP."""
        if not self.required:
            return ACCOUNT_SERVICE.register(username, password)
        with self.lock:
            record = self._unused_record(raw_code)
            account = ACCOUNT_SERVICE.register(username, password)
            self._bind(record, int(account["id"]), ip)
            return account

    def check_login(self, account: dict[str, Any], raw_code: str, ip: str) -> None:
        """Let a licensed account in from a known IP; otherwise the code must be given, and then the IP is remembered."""
        if not self.required:
            return
        with self.lock:
            record = self._record_of(int(account["id"]))
            if record is not None and ip in record["ips"]:
                return
            if not normalize_code(raw_code):
                raise LicenseError("请输入激活码", needs_code=True)
            if record is None:
                self._bind(self._unused_record(raw_code), int(account["id"]), ip)
                return
            if normalize_code(raw_code) != self._normalized_code(record):
                raise LicenseError("激活码与该账号不符", needs_code=True)
            if len(record["ips"]) >= MAX_IPS_PER_CODE:
                raise LicenseError(f"该激活码已在 {MAX_IPS_PER_CODE} 个网络使用过，不能再增加；请联系管理员", needs_code=False)
            record["ips"].append(ip)
            self._save_locked()

    def _unused_record(self, raw_code: str) -> dict[str, Any]:
        record = self.codes.get(normalize_code(raw_code))
        if record is None:
            raise LicenseError("激活码无效", needs_code=True)
        if record["accountId"]:
            raise LicenseError("激活码已被使用", needs_code=True)
        return record

    def _bind(self, record: dict[str, Any], account_id: int, ip: str) -> None:
        record["accountId"] = account_id
        record["ips"] = [ip]
        record["usedAt"] = int(time.time())
        self._save_locked()

    def _record_of(self, account_id: int) -> dict[str, Any] | None:
        return next((record for record in self.codes.values() if record["accountId"] == account_id), None)

    def _normalized_code(self, record: dict[str, Any]) -> str:
        return next(code for code, value in self.codes.items() if value is record)


LICENSE_SERVICE = LicenseService(required=os.environ.get("NARUTO_LICENSE_REQUIRED", "1") != "0")
