"""Remove four old ranking tabs and their title badges: 连斩竞速榜 (18), 美女榜 (19), 玩家代表榜 (20), 帅哥榜 (21).

GameData: menus 18-21 of Etc.PaiHangBang are deleted; the other menu ids stay (players' earned titles refer to them).
Effect_PaiHangBang.swf: symbols Effect_PaiHangBang_20..23 lose their bitmap, shape, sprite and SymbolClass entry.
Run with --apply to write the live files (back both up first).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import zlib

import build_byakugan_rank_title as base
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "retire-four-rankings-v1"
RETIRED = {"18": "FB_USETIMESHORT", "19": "MENGMEI_PH", "20": "REBUG_CHARA", "21": "SHUAIGE_PH"}


def patch_game_data(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already retired")
    node = story.amf.Parser(raw).value()
    etc = fields(node)["Etc"]
    table = unpack(fields(etc)["PaiHangBang"])
    for menu_id, value_type in RETIRED.items():
        if fields(fields(table)[menu_id]).get("valueType") != value_type:
            raise ValueError(f"menu {menu_id} is not {value_type}")
    table.dynamic[:] = [(key, value) for key, value in table.dynamic if key not in RETIRED]
    put(etc, "PaiHangBang", story.pack(table))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def patch_swf(data: bytes) -> bytes:
    header, tags = base.read_swf(data)
    known = base.symbols(tags)
    dropped = {f"Effect_PaiHangBang_{menu_id}" for menu_id in RETIRED}
    gone = set()
    for name in dropped:
        sprite = known[name]
        gone |= {sprite, sprite - 1, sprite - 2}          # sprite, its shape, its bitmap
    kept = []
    for code, payload in tags:
        if code in (base.JPEG3, base.SHAPE, base.SPRITE) and struct.unpack_from("<H", payload)[0] in gone:
            continue
        if code == base.SYMBOL_CLASS:
            payload = symbol_class_without(payload, dropped)
        kept.append((code, payload))
    body = base.write_tags(header, kept)
    return b"CWS" + data[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)


def symbol_class_without(payload: bytes, dropped: set[str]) -> bytes:
    count, offset, entries = struct.unpack_from("<H", payload)[0], 2, []
    for _ in range(count):
        end = payload.index(0, offset + 2)
        if payload[offset + 2:end].decode() not in dropped:
            entries.append(payload[offset:end + 1])
        offset = end + 1
    return struct.pack("<H", len(entries)) + b"".join(entries)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest = patch_game_data((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    swf_path = base.SWF
    swf = patch_swf(swf_path.read_bytes())
    remaining = base.symbols(base.read_swf(swf)[1])
    assert len(remaining) == 27 and not any(f"Effect_PaiHangBang_{n}" in remaining for n in RETIRED), remaining
    print("sha256", manifest["runtimeGameDataSha256"], "| swf symbols left", len(remaining))
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    swf_path.write_bytes(swf)
    print("applied")


if __name__ == "__main__":
    main()
