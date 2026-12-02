"""Let the client's local copy of a monster's life be a Number: a boss may have more than 2,147,483,647 life.

Monster.clientCombatHp (a field, default -1), Monster.clientCombatMaxHp (a getter) and MobInfo.maxHP (the life GameData gives a monster template) are `int`. Client.applyClientPveAttack clips every hit to clientCombatHp and sets
`alive = clientCombatHp > 0`; with a life above 2**31 the int wraps negative or small and the client takes the boss for dead. The compiled code already does its arithmetic
in Number (convert_d) and has no convert_i around these two, so only the declarations change:

  - the getter's return type          int -> Number
  - the fields' types                 int -> Number; clientCombatHp's default -1 becomes the double -1.0 (added to the constant pool when it is not there)

Everything is found by name in the ABC; every part must match exactly once or nothing is written. Run with --apply to update asset/MainLib.swf (a one-time .bak copy is kept).
"""
from __future__ import annotations

import argparse
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from abc_method_bodies import (  # noqa: E402
    CLASS_PROTECTED_NS, DO_ABC, DO_ABC_DEFINE, HAS_OPTIONAL, HAS_PARAM_NAMES, MULTINAME_FIELD_COUNT, ONE_NAME_KINDS, QNAMES, TRAIT_CONST, TRAIT_GETTER,
    TRAIT_HAS_METADATA, TRAIT_METHOD, TRAIT_SETTER, TRAIT_SLOT, Reader,
)

DOUBLE_KIND = 0x06
PACKAGE_NAMESPACE = 0x16


def u30(value: int) -> bytes:
    out = bytearray()
    while True:
        byte = value & 0x7F
        value >>= 7
        out.append(byte | (0x80 if value else 0))
        if not value:
            return bytes(out)


class AbcMap:
    """The positions inside one ABC that the patch needs."""

    def __init__(self, abc: bytes):
        self.abc = abc
        reader = Reader(abc)
        reader.u16()
        reader.u16()
        self.read_pool(reader)
        self.read_methods(reader)
        self.read_classes(reader)

    def read_pool(self, reader: Reader) -> None:
        reader.many_u30(max(0, reader.u30() - 1))                        # ints
        reader.many_u30(max(0, reader.u30() - 1))                        # uints
        self.double_count_at = reader.offset
        count = reader.u30()
        self.doubles_start = reader.offset
        self.doubles = [struct.unpack_from("<d", self.abc, reader.offset + 8 * i)[0] for i in range(max(0, count - 1))]
        reader.skip(8 * max(0, count - 1))
        self.doubles_end = reader.offset
        self.strings = [""] + [reader.string() for _ in range(max(0, reader.u30() - 1))]
        self.namespaces = [(0, 0)]
        for _ in range(max(0, reader.u30() - 1)):
            kind = reader.u8()
            self.namespaces.append((kind, reader.u30()))
        for _ in range(max(0, reader.u30() - 1)):
            reader.many_u30(reader.u30())
        self.multinames: list[tuple[int, list[int]]] = [(0, [])]
        for _ in range(max(0, reader.u30() - 1)):
            kind = reader.u8()
            if kind == 0x1D:
                reader.u30()
                reader.many_u30(reader.u30())
                self.multinames.append((kind, []))
                continue
            self.multinames.append((kind, reader.many_u30(MULTINAME_FIELD_COUNT[kind])))

    def qname_index(self, name: str, package: str) -> int:
        found = [index for index, (kind, fields) in enumerate(self.multinames)
                 if kind in QNAMES and self.strings[fields[1]] == name
                 and self.namespaces[fields[0]][0] == PACKAGE_NAMESPACE and self.strings[self.namespaces[fields[0]][1]] == package]
        if len(found) != 1:
            raise ValueError(f"expected one QName {package}.{name}, found {len(found)}")
        return found[0]

    def multiname_name(self, index: int) -> str:
        kind, fields = self.multinames[index]
        return self.strings[fields[1]] if kind in QNAMES else self.strings[fields[0]] if kind in ONE_NAME_KINDS else ""

    def read_methods(self, reader: Reader) -> None:
        self.return_type_at: list[int] = []
        for _ in range(reader.u30()):
            parameter_count = reader.u30()
            self.return_type_at.append(reader.offset)
            reader.u30()
            reader.many_u30(parameter_count)
            reader.u30()
            flags = reader.u8()
            if flags & HAS_OPTIONAL:
                for _ in range(reader.u30()):
                    reader.u30()
                    reader.u8()
            if flags & HAS_PARAM_NAMES:
                reader.many_u30(parameter_count)
        for _ in range(reader.u30()):
            reader.u30()
            reader.many_u30(2 * reader.u30())

    def read_traits(self, reader: Reader) -> list[dict]:
        traits = []
        for _ in range(reader.u30()):
            trait = {"name": reader.u30()}
            kind = reader.u8()
            trait["type"] = kind & 0x0F
            if trait["type"] in (TRAIT_SLOT, TRAIT_CONST):
                reader.u30()
                trait["type_at"] = reader.offset
                trait["type_name"] = reader.u30()
                trait["value_at"] = reader.offset
                trait["vindex"] = reader.u30()
                trait["value_end"] = reader.offset
                if trait["vindex"]:
                    reader.u8()
                    trait["value_end"] = reader.offset
            elif trait["type"] in (TRAIT_METHOD, TRAIT_GETTER, TRAIT_SETTER):
                reader.u30()
                trait["method"] = reader.u30()
            else:
                reader.u30()
                reader.u30()
            if kind & TRAIT_HAS_METADATA:
                reader.many_u30(reader.u30())
            traits.append(trait)
        return traits

    def read_classes(self, reader: Reader) -> None:
        self.instance_traits: dict[tuple[str, str], list[dict]] = {}
        for _ in range(reader.u30()):
            name_index = reader.u30()
            reader.u30()
            flags = reader.u8()
            if flags & CLASS_PROTECTED_NS:
                reader.u30()
            reader.many_u30(reader.u30())
            reader.u30()
            kind, fields = self.multinames[name_index]
            package = self.strings[self.namespaces[fields[0]][1]] if kind in QNAMES else ""
            self.instance_traits[(package, self.multiname_name(name_index))] = self.read_traits(reader)


# (package, class, field): every `int` slot that carries a monster's life; Monster also has the getter clientCombatMaxHp
SLOTS = (("com.mxw.roles", "Monster", "clientCombatHp"), ("com.mxw.roles.data", "MobInfo", "maxHP"))


def find_slot(parsed: "AbcMap", package: str, class_name: str, field: str) -> dict | None:
    traits = parsed.instance_traits.get((package, class_name))
    if traits is None:
        return None
    found = [t for t in traits if t["type"] == TRAIT_SLOT and parsed.multiname_name(t["name"]) == field]
    if len(found) != 1:
        raise ValueError(f"{class_name}.{field} not found exactly once")
    return found[0]


def patch_abc(abc: bytes) -> bytes | None:
    """The patched ABC, or None when it holds none of the classes (or they are patched already)."""
    parsed = AbcMap(abc)
    if not any(key in parsed.instance_traits for key in (("com.mxw.roles", "Monster"), ("com.mxw.roles.data", "MobInfo"))):
        return None
    number, integer = parsed.qname_index("Number", ""), parsed.qname_index("int", "")
    edits: list[tuple[int, int, bytes]] = []                         # (start, end, replacement)
    minus_one = [index + 1 for index, value in enumerate(parsed.doubles) if value == -1.0]
    double_index = minus_one[0] if minus_one else len(parsed.doubles) + 1
    need_double = False
    for package, class_name, field in SLOTS:
        slot = find_slot(parsed, package, class_name, field)
        if slot is None or slot["type_name"] == number:
            continue
        if slot["type_name"] != integer:
            raise ValueError(f"{class_name}.{field} is neither int nor Number")
        edits.append((slot["type_at"], slot["type_at"] + len(u30(integer)), u30(number)))
        if slot["vindex"]:                                           # a default (-1): becomes the double -1.0
            edits.append((slot["value_at"], slot["value_end"], u30(double_index) + bytes([DOUBLE_KIND])))
            need_double = not minus_one
    traits = parsed.instance_traits.get(("com.mxw.roles", "Monster"))
    if traits is not None:
        getter = [t for t in traits if t["type"] == TRAIT_GETTER and parsed.multiname_name(t["name"]) == "clientCombatMaxHp"]
        if len(getter) != 1:
            raise ValueError("clientCombatMaxHp not found exactly once")
        at = parsed.return_type_at[getter[0]["method"]]
        if abc[at:at + len(u30(integer))] == u30(integer):
            edits.append((at, at + len(u30(integer)), u30(number)))
    if not edits:
        return None
    if need_double:
        edits.append((parsed.doubles_end, parsed.doubles_end, struct.pack("<d", -1.0)))
        edits.append((parsed.double_count_at, parsed.double_count_at + len(u30(len(parsed.doubles) + 1)), u30(len(parsed.doubles) + 2)))
    patched = bytearray(abc)
    for start, end, replacement in sorted(edits, key=lambda edit: -edit[0]):
        patched[start:end] = replacement
    return bytes(patched)


def patch_swf(data: bytes) -> bytes:
    if data[:3] != b"CWS":
        raise ValueError("expected a zlib-compressed SWF")
    body = bytearray(zlib.decompress(data[8:]))
    offset = (5 + (body[0] >> 3) * 4 + 7) // 8 + 4
    while offset < len(body):
        tag_start = offset
        header = struct.unpack_from("<H", body, offset)[0]
        offset += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from("<I", body, offset)[0]
            offset += 4
        payload_start = offset
        if tag in (DO_ABC, DO_ABC_DEFINE):
            prefix = 0 if tag == DO_ABC else body.index(b"\0", payload_start + 4) + 1 - payload_start
            abc = bytes(body[payload_start + prefix:payload_start + length])
            patched = patch_abc(abc)
            if patched is not None:
                new_payload = bytes(body[payload_start:payload_start + prefix]) + patched
                new_tag = struct.pack("<HI", (tag << 6) | 63, len(new_payload)) + new_payload
                body[tag_start:payload_start + length] = new_tag
                result = bytes(body)
                return data[:4] + struct.pack("<I", len(result) + 8) + zlib.compress(result)
        offset = payload_start + length
    return data


def verify(data: bytes) -> str:
    """What the three declarations are, e.g. 'Monster.clientCombatHp: Number, Monster.clientCombatMaxHp returns Number, MobInfo.maxHP: Number'."""
    body = zlib.decompress(data[8:])
    offset = (5 + (body[0] >> 3) * 4 + 7) // 8 + 4
    while offset < len(body):
        header = struct.unpack_from("<H", body, offset)[0]
        offset += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from("<I", body, offset)[0]
            offset += 4
        if tag in (DO_ABC, DO_ABC_DEFINE):
            payload = body[offset:offset + length]
            abc = payload if tag == DO_ABC else payload[payload.index(b"\0", 4) + 1:]
            parsed = AbcMap(abc)
            if parsed.instance_traits.get(("com.mxw.roles", "Monster")):
                parts = []
                for package, class_name, field in SLOTS:
                    slot = find_slot(parsed, package, class_name, field)
                    parts.append(f"{class_name}.{field}: {parsed.multiname_name(slot['type_name'])}")
                    if class_name == "Monster":
                        getter = next(t for t in parsed.instance_traits[(package, class_name)] if t["type"] == TRAIT_GETTER and parsed.multiname_name(t["name"]) == "clientCombatMaxHp")
                        parts.append(f"Monster.clientCombatMaxHp returns {parsed.multiname_name(Reader(abc, parsed.return_type_at[getter['method']]).u30())}")
                return ", ".join(parts)
        offset += length
    return "Monster not found"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    path = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"
    original = path.read_bytes()
    result = patch_swf(original)
    print("before:", verify(original))
    print("after: ", verify(result))
    if args.apply and result != original:
        backup = path.with_name("MainLib.before-monster-hp-number.swf.bak")
        if not backup.exists():
            backup.write_bytes(original)
        temporary = path.with_suffix(".swf.tmp")
        temporary.write_bytes(result)
        temporary.replace(path)
        print("patched")
    elif result == original:
        print("already patched")
    else:
        print("patch validated; use --apply to write")
