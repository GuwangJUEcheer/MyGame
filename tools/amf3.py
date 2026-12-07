"""Minimal AMF3 reader shared by the game server and the asset pipeline."""
from __future__ import annotations

import struct
from datetime import datetime
from typing import Any


class Amf3Reader:
    """Minimal AMF3 reader for the dynamic objects sent by this Flash client."""

    def __init__(self, data: bytes):
        """Keep packet bytes and a cursor for incremental AMF3 reads."""
        self.data = data
        self.pos = 0
        self.string_refs: list[str] = []
        self.object_refs: list[Any] = []
        self.trait_refs: list[Any] = []

    def read_value(self) -> Any:
        """Read one AMF3 value and return the equivalent Python value."""
        marker = self._read_u8()
        if marker in (0x00, 0x01):
            return None
        if marker == 0x02:
            return False
        if marker == 0x03:
            return True
        if marker == 0x04:
            value = self._read_u29()
            return value - 0x20000000 if value & 0x10000000 else value
        if marker == 0x05:
            return struct.unpack(">d", self._read(8))[0]
        if marker == 0x06:
            return self._read_string()
        if marker == 0x08:
            return self._read_date()
        if marker == 0x09:
            return self._read_array()
        if marker == 0x0A:
            return self._read_object()
        if marker == 0x0C:
            return self._read_byte_array()
        raise ValueError(f"Unsupported AMF3 marker: 0x{marker:02x}")

    def _read_date(self) -> datetime:
        """Read an inline AMF3 Date as a local naive datetime."""
        header = self._read_u29()
        if not header & 1:
            return self.object_refs[header >> 1]
        value = datetime.fromtimestamp(struct.unpack(">d", self._read(8))[0] / 1000.0)
        self.object_refs.append(value)
        return value

    def _read_byte_array(self) -> bytes:
        """Read an AMF3 byte array used for compressed GameData.dat sections."""
        header = self._read_u29()
        if not header & 1:
            return self.object_refs[header >> 1]
        value = self._read(header >> 1)
        self.object_refs.append(value)
        return value

    def _read_array(self) -> list[Any]:
        """Read a dense AMF3 array while skipping associative entries."""
        header = self._read_u29()
        if not header & 1:
            return self.object_refs[header >> 1]
        dense_count = header >> 1
        while self._read_string():
            self.read_value()
        items = [self.read_value() for _ in range(dense_count)]
        self.object_refs.append(items)
        return items

    def _read_object(self) -> dict[str, Any]:
        """Read a dynamic AMF3 object into a dictionary."""
        trait_info = self._read_u29()
        if not trait_info & 1:
            return self.object_refs[trait_info >> 1]
        if not trait_info & 2:
            trait = self.trait_refs[trait_info >> 2]
            sealed_names = trait["sealed_names"]
            is_dynamic = trait["dynamic"]
        else:
            is_dynamic = bool(trait_info & 0x08)
            sealed_count = trait_info >> 4
            self._read_string()
            sealed_names = [self._read_string() for _ in range(sealed_count)]
            self.trait_refs.append({"sealed_names": sealed_names, "dynamic": is_dynamic})

        obj: dict[str, Any] = {}
        self.object_refs.append(obj)
        for name in sealed_names:
            obj[name] = self.read_value()
        if is_dynamic:
            while True:
                name = self._read_string()
                if not name:
                    break
                obj[name] = self.read_value()
        return obj

    def _read_string(self) -> str:
        """Read an AMF3 UTF-8 string, including simple string references."""
        header = self._read_u29()
        if not header & 1:
            return self.string_refs[header >> 1]
        length = header >> 1
        if length == 0:
            return ""
        value = self._read(length).decode("utf-8", errors="replace")
        self.string_refs.append(value)
        return value

    def _read_u29(self) -> int:
        """Read an AMF3 variable-length unsigned 29-bit integer."""
        value = 0
        for index in range(4):
            byte = self._read_u8()
            if index == 3:
                return (value << 8) | byte
            value = (value << 7) | (byte & 0x7F)
            if not byte & 0x80:
                return value
        return value

    def _read_u8(self) -> int:
        """Read one unsigned byte from the current cursor."""
        return self._read(1)[0]

    def _read(self, size: int) -> bytes:
        """Read an exact number of bytes or raise when the packet is truncated."""
        if self.pos + size > len(self.data):
            raise ValueError("Truncated AMF3 packet")
        chunk = self.data[self.pos : self.pos + size]
        self.pos += size
        return chunk
