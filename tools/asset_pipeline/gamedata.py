"""Read GameData.dat: an AMF3 object whose sections hold per-item zlib-compressed AMF3 blobs."""
from __future__ import annotations

import sys
import zlib
from collections import Counter
from pathlib import Path
from typing import Any, Iterator

TOOLS_DIR = Path(__file__).resolve().parents[1]
if str(TOOLS_DIR) not in sys.path:  # `amf3` lives next to the server so both share one implementation
    sys.path.insert(0, str(TOOLS_DIR))
from amf3 import Amf3Reader  # noqa: E402


def decode_item(value: Any) -> Any:
    """Per-item values are zlib-compressed AMF3 byte arrays; anything else is already plain."""
    if not isinstance(value, bytes):
        return value
    return Amf3Reader(zlib.decompress(value)).read_value()


class GameData:
    def __init__(self, path: Path):
        self.path = path
        self.root: dict[str, Any] = Amf3Reader(path.read_bytes()).read_value()
        self.decode_errors: list[str] = []

    def section_names(self) -> list[str]:
        return list(self.root)

    def records(self, section: str) -> Iterator[tuple[str, Any]]:
        items = self.root[section]
        if not isinstance(items, dict):
            return
        for key, value in items.items():
            try:
                yield str(key), decode_item(value)
            except (ValueError, zlib.error) as error:
                self.decode_errors.append(f"{section}/{key}: {error}")


def swf_references(value: Any, path: str = "") -> Iterator[tuple[str, str, str]]:
    """Yield (path, swfName, className) for every resource reference nested in a record."""
    if isinstance(value, dict):
        if "swfName" in value:
            yield path, value["swfName"], value.get("className", "")
        for key, child in value.items():
            yield from swf_references(child, f"{path}.{key}" if path else str(key))
    elif isinstance(value, list):
        for index, child in enumerate(value):
            yield from swf_references(child, f"{path}.{index}" if path else str(index))


def describe(value: Any) -> str:
    if isinstance(value, dict):
        return f"object[{len(value)} keys]"
    if isinstance(value, list):
        return f"array[{len(value)}]"
    return type(value).__name__


def structure_report(game_data: GameData) -> dict:
    sections = {name: {"stored": describe(items), "items": len(items) if isinstance(items, dict) else 0}
                for name, items in game_data.root.items()}
    return {
        "file": game_data.path.name, "size": game_data.path.stat().st_size,
        "encrypted_header_XGD2": game_data.path.read_bytes()[:4] == b"XGD2",
        "section_count": len(sections), "stored_kinds": dict(Counter(s["stored"].split("[")[0] for s in sections.values())),
        "sections": sections,
    }
