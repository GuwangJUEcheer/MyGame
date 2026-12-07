"""The 昼虎 / 夜凯 books (add_secret_art_books.py) take the form of 天照's book: its generic book icon (JiNengShu_06000054_info) and its price (90000).

They are only dropped (the 奥义禁书 pool of the Bosses), never sold or given out; the painted book icons are not needed any more and are deleted.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "secret-art-books-form-v1"
REFERENCE_BOOK = "06000058"                  # 天照
OUR_BOOKS = ("06000431", "06000432")


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    books = fields(node)["JiNengShu"]
    reference = fields(unpack(fields(books)[REFERENCE_BOOK]))["info"]
    for key in OUR_BOOKS:
        record = unpack(fields(books)[key])
        info = fields(record)["info"]
        put(info, "icon", story.clone(fields(reference)["icon"]))
        put(info, "price", fields(reference)["price"])
        put(books, key, story.pack(record))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    for key in OUR_BOOKS:
        (LIVE / "swf" / "JiNengShu" / f"JiNengShu_{key}_info.swf").unlink(missing_ok=True)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
