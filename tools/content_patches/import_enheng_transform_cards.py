"""Copies the chosen 变身卡 of the 嗯哼休闲服单机3.0 package into our game: the item record, its name, the icon, and the character model (M_Char record + swf).

A card is skipped when we already have it, or when the source has no swf/Char/Char_<face>.swf for it (the model checks of this game look for that file name).
Run with --apply to write the live files (a backup of GameData and the manifest must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import build_fire_temple_gameplay as story  # noqa: E402
from imported_transform_cards import ENHENG_TRANSFORM_CARD_IDS, RENAMED_CARDS  # noqa: E402
from patch_tsuchikage_model import fields, put, unpack  # noqa: E402

LIVE = story.LIVE
SOURCE = Path(r"C:/Users/tani/Documents/实验用/嗯哼休闲服单机3.0/www/act_web_nya_208_isolated")
MARKER = "enheng-transform-cards-v1"


def as_record(value):
    return unpack(value) if isinstance(value, (bytes, bytearray)) else value


def referenced_swf_names(node) -> set[str]:
    names = set()
    if hasattr(node, "dynamic"):
        for key, value in fields(node).items():
            names |= {value} if key == "swfName" else referenced_swf_names(value)
    return names


class CardImport:
    def __init__(self, source_root, own_root):
        self.source, self.own = source_root, own_root
        self.files: dict[str, bytes] = {}
        self.skipped: dict[int, str] = {}
        self.imported: list[int] = []

    def card_files(self, card_id: int, record) -> dict[str, Path] | str:
        """The source files the card needs, or the reason it cannot be imported."""
        info = fields(fields(record)["info"])
        face = str(info["face"])
        wanted = {f"swf/Char/Char_{face}.swf"}
        icon_swf = fields(fields(info["icon"])["value"])["swfName"]
        wanted.add(f"swf/ZhuangBei/{icon_swf}.swf")
        for relative in wanted:
            if not (SOURCE / relative).exists():
                return f"source has no {relative}"
        return {relative: SOURCE / relative for relative in wanted}

    def add_card(self, card_id: int, source_root, own_root, source_names, own_names) -> None:
        key = f"0{card_id}"
        if key in fields(own_root["ZhuangBei"]):
            self.skipped[card_id] = "we already have it"
            return
        value = fields(source_root["ZhuangBei"]).get(key)
        if value is None:
            self.skipped[card_id] = "not in the source"
            return
        record = as_record(value)
        files = self.card_files(card_id, record)
        if isinstance(files, str):
            self.skipped[card_id] = files
            return
        face = str(fields(fields(record)["info"])["face"])
        if face not in fields(own_root["M_Char"]):
            face_value = fields(source_root["M_Char"])[face]
            put(own_root["M_Char"], face, face_value)
            for name in referenced_swf_names(as_record(face_value)):
                files[f"swf/Char/{name}.swf"] = SOURCE / f"swf/Char/{name}.swf"
        put(own_root["ZhuangBei"], key, value)
        entry = fields(source_names)[str(card_id)]
        if card_id in RENAMED_CARDS:
            put(entry, "name", RENAMED_CARDS[card_id])
        put(own_names, str(card_id), entry)
        for relative, path in files.items():
            if not (LIVE / relative).exists():
                self.files[relative] = path.read_bytes()
        self.imported.append(card_id)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already imported")
    node = story.amf.Parser(raw).value()
    own = fields(node)
    source = fields(story.amf.Parser((SOURCE / "dat/GameData.dat").read_bytes()).value())
    source_names = unpack(fields(source["String"])["ZhuangBei"])
    own_names = unpack(fields(own["String"])["ZhuangBei"])
    job = CardImport(source, own)
    for card_id in ENHENG_TRANSFORM_CARD_IDS:
        job.add_card(card_id, source, own, source_names, own_names)
    put(own["String"], "ZhuangBei", story.pack(own_names))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, job


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, job = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print(f"imported {len(job.imported)} cards, {len(job.files)} files, {sum(map(len, job.files.values())) / 1e6:.1f} MB")
    for card_id, reason in job.skipped.items():
        print("skipped", card_id, reason)
    if not apply:
        print("validated; use --apply to write")
        return
    for relative, body in job.files.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
