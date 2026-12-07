"""Read SWF headers and tag counts, and detect which SWF files changed since the last scan."""
from __future__ import annotations

import hashlib
import json
import re
import struct
import zlib
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

from .config import PipelinePaths

# "Mob_1000001[1]" and "Skill_200_x (2)" are copies of "Mob_1000001" / "Skill_200_x"; GameData only names the base.
VARIANT_SUFFIX = re.compile(r"(?:\[\d+\]| \(\d+\))+$")

BITMAP_TAGS = {6, 20, 21, 35, 36, 90}
SHAPE_TAGS = {2, 22, 32, 83}
SPRITE_TAG = 39
MORPH_TAGS = {46, 84}
FONT_TAGS = {10, 48, 62, 75}
TEXT_TAGS = {11, 33, 37, 14}
EXPORT_TAGS = (56, 76)  # ExportAssets, SymbolClass
ABC_TAGS = (82, 72)


def base_name(stem: str) -> str:
    return VARIANT_SUFFIX.sub("", stem)


def numeric_ids_of(stem: str) -> list[str]:
    """Numeric tokens after the category prefix: Mob_1000001 -> ['1000001'], Skill_200_skill_2001003_effect -> ['200', '2001003']."""
    return [token for token in base_name(stem).split("_")[1:] if token.isdigit()]


def read_swf(raw: bytes) -> tuple[bytes, str]:
    signature = raw[:3].decode("latin1")
    if signature == "CWS":
        return raw[:8] + zlib.decompress(raw[8:]), signature
    if signature == "FWS":
        return raw, signature
    raise ValueError(f"unsupported signature {signature!r} (ZWS/LZMA or not a SWF)")


def read_rect(data: bytes, offset: int) -> tuple[tuple[int, int, int, int], int]:
    bits = data[offset] >> 3
    total = 5 + bits * 4
    byte_count = (total + 7) // 8
    value = int.from_bytes(data[offset:offset + byte_count], "big")
    shift = byte_count * 8 - total
    fields = []
    for index in range(4):
        raw = (value >> (shift + bits * (3 - index))) & ((1 << bits) - 1)
        fields.append(raw - (1 << bits) if raw >> (bits - 1) else raw)
    return tuple(fields), offset + byte_count


def walk_tags(data: bytes, offset: int):
    while offset + 2 <= len(data):
        header, = struct.unpack_from("<H", data, offset)
        code, length = header >> 6, header & 0x3F
        offset += 2
        if length == 0x3F:
            length, = struct.unpack_from("<I", data, offset)
            offset += 4
        yield code, data[offset:offset + length]
        offset += length
        if code == 0:
            return


def exported_symbol_names(body: bytes) -> list[str]:
    count, = struct.unpack_from("<H", body, 0)
    names, cursor = [], 2
    for _ in range(count):
        cursor += 2
        end = body.index(b"\0", cursor)
        names.append(body[cursor:end].decode("utf-8", "replace"))
        cursor = end + 1
    return names


def describe_swf(raw: bytes) -> dict:
    data, signature = read_swf(raw)
    frame_rect, offset = read_rect(data, 8)
    frame_rate, frame_count = struct.unpack_from("<HH", data, offset)
    tag_counts: Counter = Counter()
    symbols: list[str] = []
    for code, body in walk_tags(data, offset + 4):
        tag_counts[code] += 1
        if code in EXPORT_TAGS:
            symbols += exported_symbol_names(body)
    return {
        "signature": signature, "version": data[3], "uncompressed_size": len(data),
        "width_px": (frame_rect[1] - frame_rect[0]) // 20, "height_px": (frame_rect[3] - frame_rect[2]) // 20,
        "frame_rate": frame_rate / 256, "frames": frame_count,
        "bitmaps": sum(tag_counts[c] for c in BITMAP_TAGS),
        "sprites": tag_counts[SPRITE_TAG], "shapes": sum(tag_counts[c] for c in SHAPE_TAGS),
        "morph_shapes": sum(tag_counts[c] for c in MORPH_TAGS), "fonts": sum(tag_counts[c] for c in FONT_TAGS),
        "texts": sum(tag_counts[c] for c in TEXT_TAGS), "has_abc_code": any(tag_counts[c] for c in ABC_TAGS),
        "exported_symbols": len(symbols), "symbol_sample": symbols[:3],
    }


def describe_file(swf_root: Path, path: Path) -> dict:
    raw = path.read_bytes()
    relative = path.relative_to(swf_root)
    ids = numeric_ids_of(path.stem)
    row = {
        "resource_id": (ids[0] if ids else ""), "numeric_ids": ids, "category": path.parent.name, "name": path.stem,
        "base_name": base_name(path.stem), "is_variant": base_name(path.stem) != path.stem,
        "path": relative.as_posix(), "size_bytes": len(raw), "sha1": hashlib.sha1(raw).hexdigest(), "format": "swf",
    }
    try:
        row.update(describe_swf(raw))
    except Exception as error:  # keep the file in the index and report why it could not be read
        row["parse_error"] = f"{type(error).__name__}: {error}"
    return row


def file_sha1(path: Path) -> str:
    return hashlib.sha1(path.read_bytes()).hexdigest()


@dataclass
class ScanResult:
    added: list[str] = field(default_factory=list)
    changed: list[str] = field(default_factory=list)
    removed: list[str] = field(default_factory=list)
    unchanged: list[str] = field(default_factory=list)
    stats: dict[str, list[int]] = field(default_factory=dict)

    @property
    def dirty(self) -> bool:
        return bool(self.added or self.changed or self.removed)

    def summary(self) -> str:
        return (f"{len(self.unchanged)} unchanged, {len(self.added)} added, "
                f"{len(self.changed)} changed, {len(self.removed)} removed")


class StatCache:
    """Remembers (size, mtime) per SWF so unchanged files are not re-hashed. Safe to delete."""

    def __init__(self, paths: PipelinePaths):
        self.file = paths.cache_dir / "swf_stats.json"

    def load(self) -> dict[str, list[int]]:
        return json.loads(self.file.read_text(encoding="utf-8")) if self.file.exists() else {}

    def save(self, stats: dict[str, list[int]]) -> None:
        self.file.parent.mkdir(parents=True, exist_ok=True)
        self.file.write_text(json.dumps(stats), encoding="utf-8")


def scan_swf_tree(paths: PipelinePaths, previous_rows: list[dict]) -> ScanResult:
    previous = {row["path"]: row for row in previous_rows}
    cached = StatCache(paths).load()
    result = ScanResult()
    present = {p.relative_to(paths.swf_root).as_posix(): p for p in sorted(paths.swf_root.rglob("*.swf"))}
    for relative, path in present.items():
        info = path.stat()
        stat = [info.st_size, info.st_mtime_ns]
        result.stats[relative] = stat
        row = previous.get(relative)
        if row is None:
            result.added.append(relative)
        elif cached.get(relative) == stat or (info.st_size == row["size_bytes"] and file_sha1(path) == row["sha1"]):
            result.unchanged.append(relative)
        else:
            result.changed.append(relative)
    result.removed = sorted(set(previous) - set(present))
    return result
