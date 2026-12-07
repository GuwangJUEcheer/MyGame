"""Activation codes: only people who bought a license may own an account, and one license plays on a few devices only.

Every way into the game goes through LicenseService (the login page, the old micro-client endpoints; the game socket only takes launch tokens that those issued).
- A code is bound to one account for good. Registering needs an unused code.
- Entering the account's code on a browser enrols that browser: the server hands back a random device token, keeps only its hash, and the browser sends it on every later login.
  A code enrols at most MAX_DEVICES_PER_CODE devices, so a cloud-PC farm runs out of seats; an IP is logged for the admin but never trusted.
- Guessing codes is rate limited per IP. An admin can reset a code's devices or switch a code off.
Accounts that existed before licensing have no code yet: their first login asks for one and binds it.
"""
from __future__ import annotations

import hashlib
import hmac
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
MAX_DEVICES_PER_CODE = int(os.environ.get("NARUTO_LICENSE_MAX_DEVICES", "2"))   # one main machine plus one spare
FAILURE_WINDOW_SECONDS = 10 * 60
MAX_FAILURES_PER_WINDOW = 8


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


def _token_hash(token: str) -> str:
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


class LicenseService:
    def __init__(self, path: Path = LICENSE_PATH, *, required: bool = True):
        self.path = path
        self.required = required
        self.lock = threading.RLock()
        self.codes: dict[str, dict[str, Any]] = self._load()
        self._failures: dict[str, list[float]] = {}

    # ----- storage -----

    def _load(self) -> dict[str, dict[str, Any]]:
        if not self.path.is_file():
            return {}
        codes = json.loads(self.path.read_text(encoding="utf-8")).get("codes", {})
        for record in codes.values():
            record.setdefault("devices", [])
        return codes

    def _save_locked(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        temporary = self.path.with_name(f".{self.path.name}.{os.getpid()}.tmp")
        temporary.write_text(json.dumps({"codes": self.codes}, ensure_ascii=False, indent=2), encoding="utf-8")
        temporary.replace(self.path)

    # ----- the gateway: every login and registration passes through these two -----

    def register(self, username: str, password: str, raw_code: str, ip: str) -> tuple[dict[str, Any], str]:
        """Create the account only when the code is real and unused; returns the account and the new device token."""
        if not self.required:
            return ACCOUNT_SERVICE.register(username, password), ""
        with self.lock:
            record = self._unused_record(raw_code, ip)
            account = ACCOUNT_SERVICE.register(username, password)
            record["accountId"] = int(account["id"])
            record["usedAt"] = int(time.time())
            return account, self._enroll_device(record, ip)

    def admit(self, account: dict[str, Any], raw_code: str, device_token: str, ip: str) -> str:
        """Let a licensed account in from an enrolled device; otherwise the code is needed and enrols this one. Returns a new device token, or '' when the device was already known."""
        if not self.required:
            return ""
        with self.lock:
            record = self._record_of(int(account["id"]))
            if record is not None and record.get("revoked"):
                raise LicenseError("该激活码已被停用，请联系管理员")
            if record is not None and self._touch_device(record, device_token, ip):
                return ""
            if not normalize_code(raw_code):
                raise LicenseError("请输入激活码", needs_code=True)
            if record is None:
                record = self._unused_record(raw_code, ip)
                record["accountId"] = int(account["id"])
                record["usedAt"] = int(time.time())
            else:
                self._require_matching_code(record, raw_code, ip)
            return self._enroll_device(record, ip)

    # ----- devices -----

    def _touch_device(self, record: dict[str, Any], device_token: str, ip: str) -> bool:
        if not device_token:
            return False
        digest = _token_hash(device_token)
        for device in record["devices"]:
            if hmac.compare_digest(device["hash"], digest):
                device["lastSeen"] = int(time.time())
                device["lastIp"] = ip
                self._save_locked()
                return True
        return False

    def _enroll_device(self, record: dict[str, Any], ip: str) -> str:
        if len(record["devices"]) >= MAX_DEVICES_PER_CODE:
            raise LicenseError(f"该激活码已绑定 {MAX_DEVICES_PER_CODE} 台设备，不能再增加；请联系管理员")
        token = secrets.token_urlsafe(32)
        now = int(time.time())
        record["devices"].append({"hash": _token_hash(token), "createdAt": now, "lastSeen": now, "firstIp": ip, "lastIp": ip})
        self._save_locked()
        return token

    # ----- codes -----

    def generate(self, count: int, note: str = "") -> list[str]:
        with self.lock:
            created: list[str] = []
            while len(created) < count:
                normalized = "".join(secrets.choice(CODE_ALPHABET) for _ in range(CODE_GROUPS * CODE_GROUP_LENGTH))
                if normalized in self.codes:
                    continue
                self.codes[normalized] = {"createdAt": int(time.time()), "note": note, "accountId": 0, "devices": [], "revoked": False}
                created.append(format_code(normalized))
            self._save_locked()
            return created

    def _unused_record(self, raw_code: str, ip: str) -> dict[str, Any]:
        self._refuse_when_guessing(ip)
        record = self.codes.get(normalize_code(raw_code))
        if record is None:
            raise self._wrong_code("激活码无效", ip)
        if record["accountId"]:
            raise self._wrong_code("激活码已被使用", ip)
        if record.get("revoked"):
            raise self._wrong_code("激活码已被停用", ip)
        return record

    def _require_matching_code(self, record: dict[str, Any], raw_code: str, ip: str) -> None:
        self._refuse_when_guessing(ip)
        if normalize_code(raw_code) != self._normalized_code(record):
            raise self._wrong_code("激活码与该账号不符", ip)

    def _record_of(self, account_id: int) -> dict[str, Any] | None:
        return next((record for record in self.codes.values() if record["accountId"] == account_id), None)

    def _normalized_code(self, record: dict[str, Any]) -> str:
        return next(code for code, value in self.codes.items() if value is record)

    # ----- guessing guard -----

    def _recent_failures(self, ip: str) -> list[float]:
        cutoff = time.time() - FAILURE_WINDOW_SECONDS
        self._failures[ip] = [moment for moment in self._failures.get(ip, []) if moment > cutoff]
        return self._failures[ip]

    def _refuse_when_guessing(self, ip: str) -> None:
        if len(self._recent_failures(ip)) >= MAX_FAILURES_PER_WINDOW:
            raise LicenseError("激活码尝试次数过多，请稍后再试")

    def _wrong_code(self, message: str, ip: str) -> LicenseError:
        self._recent_failures(ip).append(time.time())
        return LicenseError(message, needs_code=True)

    # ----- admin -----

    def rows(self) -> list[dict[str, Any]]:
        with self.lock:
            return [self._row(code, record) for code, record in self.codes.items()]

    def _row(self, code: str, record: dict[str, Any]) -> dict[str, Any]:
        account = ACCOUNT_SERVICE.account_by_id(record["accountId"]) if record["accountId"] else None
        return {
            "code": format_code(code),
            "note": record.get("note", ""),
            "username": account["username"] if account else "",
            "createdAt": record["createdAt"],
            "usedAt": record.get("usedAt", 0),
            "revoked": bool(record.get("revoked")),
            "devices": [
                {"createdAt": device["createdAt"], "lastSeen": device["lastSeen"], "firstIp": device["firstIp"], "lastIp": device["lastIp"]}
                for device in record["devices"]
            ],
        }

    def reset_devices(self, raw_code: str) -> None:
        with self.lock:
            self._existing(raw_code)["devices"] = []
            self._save_locked()

    def set_revoked(self, raw_code: str, revoked: bool) -> None:
        with self.lock:
            self._existing(raw_code)["revoked"] = revoked
            self._save_locked()

    def _existing(self, raw_code: str) -> dict[str, Any]:
        record = self.codes.get(normalize_code(raw_code))
        if record is None:
            raise ValueError("激活码不存在")
        return record


LICENSE_SERVICE = LicenseService(required=os.environ.get("NARUTO_LICENSE_REQUIRED", "1") != "0")
