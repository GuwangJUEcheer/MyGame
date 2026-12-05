"""Makes the countdown over a player's head read "距离本次活动结束：N" instead of "距离神器战场结束：N", so the hidden maps and every battlefield can share it.

The text is one string of the client's language table (SHENQI_ZHANCHANG_OVER_REMAINING). The new wording has the same number of UTF-8 bytes (nine characters of
three bytes), so nothing in the swf moves. It is in MainLib.swf and in the language swf UISwf_GetHuoyingBiIcon.swf. A copy of each file is kept as <name>.before-clock-text.bak.

    python patch_warfield_clock_text.py            check only
    python patch_warfield_clock_text.py --apply    write the files
"""
from __future__ import annotations

import argparse
import shutil
import zlib
from pathlib import Path

LIVE = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated"
FILES = ("asset/MainLib.swf", "swf/UISwf/UISwf_GetHuoyingBiIcon.swf")
OLD = "距离神器战场结束：".encode("utf-8")
NEW = "距离本次活动结束：".encode("utf-8")
BACKUP_SUFFIX = ".before-clock-text.bak"


def replaced(data: bytes) -> bytes | None:
    """The swf with the new text, or None when it has no old text (already patched)."""
    compressed = data[:3] == b"CWS"
    body = zlib.decompress(data[8:]) if compressed else data[8:]
    if body.count(OLD) != 1:
        return None
    body = body.replace(OLD, NEW)
    return data[:8] + (zlib.compress(body, 9) if compressed else body)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    assert len(OLD) == len(NEW)
    for relative in FILES:
        path = LIVE / relative
        patched = replaced(path.read_bytes())
        if patched is None:
            print(relative, "has no old text; nothing to do")
            continue
        print(relative, "will be patched" if not apply else "patched")
        if apply:
            shutil.copy2(path, path.with_name(path.name + BACKUP_SUFFIX))
            path.write_bytes(patched)


if __name__ == "__main__":
    main()
