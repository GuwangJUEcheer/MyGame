"""Make the client's bag (背包) pages hold 100 cells each instead of 30, as a 15 x 7 grid in a wider window.

The bag window and the item factory that groups the bag's items into pages hard-code 30 cells per page and a
275 x 394 window. This rewrites, in the ABC of MainLib*.swf:

  ItemFactory.createInitItems   page size 30 -> 100 (two places)
  ItemWindow2                   page size 30 -> 100 in every method that maps a slot to its page and cell,
                                the cell grid 6 columns -> 15, the window 275 x 394 -> 644 x 476, and the
                                positions of everything under the grid (+82 px) or at the right edge (+369 px),
                                plus a divider line stretched to the new width
  the constructor               builds 100 cells instead of the default 30

The warehouse (StorageWindow2) is a separate window and keeps its 30. Only the code of a few straight-line
methods changes size, and none of them contains a branch, so no jump offset moves; every other edit keeps the
instruction size. Each edit must match the exact expected number of instructions or the script fails closed.

Run with --apply to update asset/MainLib*.swf (the original is kept once beside each as .before-bag-100.swf.bak).
"""
from pathlib import Path
import argparse
import struct
import sys
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import abc_method_bodies as abc_tools

ASSET_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset"
OLD_PAGE, NEW_PAGE = 30, 100
COLUMNS = 15
OLD_SIZE, NEW_SIZE = (275, 394), (644, 476)
GRID_WIDTH, GRID_HEIGHT = 622, 294           # the cell container: 4 + 14 * 41 + 40 + 4 and 4 + 6 * 41 + 40 + 4
DOWN = NEW_SIZE[1] - OLD_SIZE[1]             # 82: how far everything under the grid moves
RIGHT = NEW_SIZE[0] - OLD_SIZE[0]            # 369: how far things at the right edge move

# Opcodes (AVM2): operand layouts
PUSHBYTE, PUSHSHORT, GETLEX, GETPROPERTY, SETPROPERTY, CALLPROPVOID, NOP = 0x24, 0x25, 0x60, 0x66, 0x61, 0x4F, 0x02
U30_ONE = {0x08, 0x2C, 0x2D, 0x2E, 0x2F, 0x31, 0x40, 0x41, 0x42, 0x49, 0x53, 0x55, 0x56, 0x58, 0x59, 0x5A, 0x5D, 0x5E,
           0x5F, 0x60, 0x61, 0x62, 0x63, 0x65, 0x66, 0x68, 0x6A, 0x6C, 0x6D, 0x6E, 0x6F, 0x80, 0x86, 0xB2, 0x92, 0x94,
           0xC2, 0xC3, 0xF0, 0xF1, 0xF2, 0x25}
U30_TWO = {0x43, 0x44, 0x45, 0x46, 0x4A, 0x4C, 0x4E, 0x4F, 0x32}
BRANCHES = set(range(0x0C, 0x1B)) | {0x1B}   # branches, jump and lookupswitch


def encode_u30(value: int) -> bytes:
    result = bytearray()
    while value > 127:
        result.append((value & 127) | 128)
        value >>= 7
    return bytes(result) + bytes([value])


class Instruction:
    def __init__(self, start: int, end: int, opcode: int, operands: list[int]):
        self.start, self.end, self.opcode, self.operands = start, end, opcode, operands


def decode(code: bytes) -> list[Instruction]:
    result, pos = [], 0
    while pos < len(code):
        start, opcode = pos, code[pos]
        pos += 1
        operands: list[int] = []
        reader = abc_tools.Reader(code, pos)
        if opcode == PUSHBYTE:
            operands, pos = [reader.u8()], reader.offset
        elif opcode in U30_ONE:
            operands, pos = [reader.u30()], reader.offset
        elif opcode in U30_TWO:
            operands, pos = [reader.u30(), reader.u30()], reader.offset
        elif opcode == 0xEF:                       # debug
            operands = [reader.u8(), reader.u30(), reader.u8(), reader.u30()]
            pos = reader.offset
        elif opcode == 0x1B:                       # lookupswitch
            reader.skip(3)
            count = reader.u30()
            reader.skip(3 * (count + 1))
            pos = reader.offset
        elif opcode in BRANCHES:
            pos += 3
        result.append(Instruction(start, pos, opcode, operands))
    if pos != len(code):
        raise ValueError("The code does not decode to its exact end")
    return result


class Abc:
    """The parts of one ABC blob the patch needs: names, method bodies and the class constructors."""

    def __init__(self, data: bytes):
        self.data = bytearray(data)
        reader = abc_tools.Reader(data)
        reader.u16()
        reader.u16()
        _, self.multinames = abc_tools.read_constant_pool(reader)
        abc_tools.skip_methods_and_metadata(reader)
        class_count = reader.u30()
        self.instance_traits, self.constructor_method, order = {}, {}, []
        for _ in range(class_count):
            name = self.multinames[reader.u30()]
            reader.u30()
            flags = reader.u8()
            if flags & abc_tools.CLASS_PROTECTED_NS:
                reader.u30()
            reader.many_u30(reader.u30())
            self.constructor_method[name] = reader.u30()
            self.instance_traits[name] = abc_tools.read_traits(reader)
            order.append(name)
        self.static_traits = {}
        for index in range(class_count):
            reader.u30()
            self.static_traits[order[index]] = abc_tools.read_traits(reader)
        for _ in range(reader.u30()):
            reader.u30()
            abc_tools.read_traits(reader)
        self.bodies = {}                             # method index -> (code length position, code start, code length)
        for _ in range(reader.u30()):
            method = reader.u30()
            reader.many_u30(4)
            length_position = reader.offset
            length = reader.u30()
            self.bodies[method] = (length_position, reader.offset, length)
            reader.skip(length)
            for _ in range(reader.u30()):
                reader.many_u30(5)
            abc_tools.read_traits(reader)

    def method_index(self, class_name: str, method_name: str | None, static: bool = False) -> int:
        if method_name is None:
            return self.constructor_method[class_name]
        table = (self.static_traits if static else self.instance_traits).get(class_name, [])
        found = [method for name, kind, method in table if self.multinames[name] == method_name and method >= 0]
        if len(found) != 1:
            raise ValueError(f"{class_name}.{method_name} found {len(found)} times")
        return found[0]

    def code(self, method: int) -> bytes:
        _, start, length = self.bodies[method]
        return bytes(self.data[start:start + length])

    def set_code(self, method: int, new_code: bytes) -> None:
        length_position, start, length = self.bodies[method]
        old_header = start - length_position
        self.data[length_position:start + length] = encode_u30(len(new_code)) + new_code
        shift = len(encode_u30(len(new_code))) - old_header + len(new_code) - length
        for other, (position, code_start, code_length) in self.bodies.items():
            if position > length_position:
                self.bodies[other] = (position + shift, code_start + shift, code_length)
        self.bodies[method] = (length_position, length_position + len(encode_u30(len(new_code))), len(new_code))

    def name(self, multiname_index: int) -> str | None:
        return self.multinames[multiname_index] if multiname_index < len(self.multinames) else None


def expect(count: int, wanted: int, what: str) -> None:
    if count != wanted:
        raise ValueError(f"Expected {wanted} x {what}, found {count}")


def change_operands(code: bytes, instructions: list[Instruction], opcode: int, values: dict[int, int], what: str) -> bytes:
    """Same-size edits: every `opcode value` becomes `opcode values[value]`; each listed value must occur once."""
    patched = bytearray(code)
    seen: dict[int, int] = {}
    for instruction in instructions:
        if instruction.opcode != opcode or instruction.operands[0] not in values:
            continue
        old = instruction.operands[0]
        seen[old] = seen.get(old, 0) + 1
        new = encode_u30(values[old]) if opcode == PUSHSHORT else bytes([values[old]])
        if instruction.end - instruction.start != 1 + len(new):
            raise ValueError(f"{what}: the new value {values[old]} changes the instruction size")
        patched[instruction.start + 1:instruction.end] = new
    for old in values:
        expect(seen.get(old, 0), 1, f"{what} {old}")
    return bytes(patched)


def change_page_size(abc: Abc, class_name: str, method_name: str, occurrences: int, static: bool = False) -> None:
    method = abc.method_index(class_name, method_name, static)
    code = abc.code(method)
    instructions = decode(code)
    patched = bytearray(code)
    found = 0
    for instruction in instructions:
        if instruction.opcode == PUSHBYTE and instruction.operands[0] == OLD_PAGE:
            patched[instruction.start + 1] = NEW_PAGE
            found += 1
    expect(found, occurrences, f"page size in {class_name}.{method_name}")
    abc.set_code(method, bytes(patched))


def widen_window_constructor(abc: Abc) -> None:
    """Window size, and the cell grid built with 100 cells (initCellCount gets its argument)."""
    method = abc.method_index("ItemWindow2", None)
    code = abc.code(method)
    instructions = decode(code)
    if any(instruction.opcode in BRANCHES for instruction in instructions):
        raise ValueError("The ItemWindow2 constructor has a branch")
    code = change_operands(code, instructions, PUSHSHORT, {OLD_SIZE[0]: NEW_SIZE[0], OLD_SIZE[1]: NEW_SIZE[1]}, "window size")
    instructions = decode(code)
    calls = [i for i in instructions if i.opcode == CALLPROPVOID and abc.name(i.operands[0]) == "initCellCount"]
    expect(len(calls), 1, "initCellCount call")
    call = calls[0]
    expect(call.operands[1], 0, "initCellCount arguments")
    replaced = code[:call.start] + bytes([PUSHBYTE, NEW_PAGE]) + code[call.start:call.end - 1] + bytes([1]) + code[call.end:]
    abc.set_code(method, replaced)


def relayout_init(abc: Abc) -> None:
    """The window's backgrounds, the divider line (also stretched) and the currency rows under the grid."""
    method = abc.method_index("ItemWindow2", "init")
    code = abc.code(method)
    instructions = decode(code)
    if any(instruction.opcode in BRANCHES for instruction in instructions):
        raise ValueError("ItemWindow2.init has a branch")
    values = {263: NEW_SIZE[0] - 12, 349: NEW_SIZE[1] - 45, 253: GRID_WIDTH, 212: GRID_HEIGHT}
    values.update({old: old + DOWN for old in (307, 314, 338, 362, 316, 342, 366, 313)})
    code = change_operands(code, instructions, PUSHSHORT, values, "init layout")
    instructions = decode(code)
    # stretch the divider: `this.line.y = <y>` is followed by `this.line.width = GRID_WIDTH`
    line_y = [n for n, i in enumerate(instructions) if i.opcode == PUSHSHORT and i.operands[0] == 307 + DOWN]
    expect(len(line_y), 1, "divider line y")
    n = line_y[0]
    receiver, set_y = instructions[n - 2], instructions[n + 1]
    if not (instructions[n - 2].opcode == 0xD0 and instructions[n - 1].opcode == GETPROPERTY and set_y.opcode == SETPROPERTY):
        raise ValueError("Unexpected divider line code")
    width_sets = [instructions[k + 1] for k, i in enumerate(instructions[:-1])
                  if i.opcode == PUSHBYTE and i.operands[0] == 124 and instructions[k + 1].opcode == SETPROPERTY]
    width_name = width_sets[0].operands[0]
    if abc.name(width_name) != "width":
        raise ValueError("Could not find the width property")
    stretch = (bytes([0xD0, GETPROPERTY]) + encode_u30(instructions[n - 1].operands[0])
               + bytes([PUSHSHORT]) + encode_u30(GRID_WIDTH) + bytes([SETPROPERTY]) + encode_u30(width_name))
    code = code[:set_y.end] + stretch + code[set_y.end:]
    abc.set_code(method, code)


def relayout_text_fields(abc: Abc) -> None:
    method = abc.method_index("ItemWindow2", "initTextField")
    code = abc.code(method)
    instructions = decode(code)
    values = {old: old + DOWN for old in (281, 341, 364, 340)}
    values.update({244: 244 + RIGHT, 220: 220 + RIGHT})
    patched = bytearray(code)
    seen: dict[int, int] = {}
    for instruction in instructions:
        if instruction.opcode == PUSHSHORT and instruction.operands[0] in values.keys() | {316}:
            old = instruction.operands[0]
            new = old + DOWN if old == 316 else values[old]
            seen[old] = seen.get(old, 0) + 1
            patched[instruction.start + 1:instruction.end] = encode_u30(new)
            if len(encode_u30(new)) + 1 != instruction.end - instruction.start:
                raise ValueError("A text field position changes the instruction size")
    expect({old: seen.get(old, 0) for old in (281, 341, 340, 244, 220, 316, 364)},
           {281: 1, 341: 1, 340: 1, 244: 1, 220: 1, 316: 2, 364: 2}, "text field positions")
    abc.set_code(method, bytes(patched))


def widen_cell_grid(abc: Abc) -> None:
    """initCellCount reads the static const rowCount; it now reads the number of columns."""
    method = abc.method_index("ItemWindow2", "initCellCount")
    code = abc.code(method)
    instructions = decode(code)
    patched = bytearray(code)
    found = 0
    for instruction in instructions:
        if instruction.opcode == GETLEX and abc.name(instruction.operands[0]) == "rowCount":
            size = instruction.end - instruction.start
            patched[instruction.start:instruction.end] = bytes([PUSHBYTE, COLUMNS]) + bytes([NOP] * (size - 2))
            found += 1
    expect(found, 8, "rowCount reads in initCellCount")
    abc.set_code(method, bytes(patched))


def patch_abc(data: bytes) -> bytes:
    abc = Abc(data)
    change_page_size(abc, "ItemFactory", "createInitItems", 2, static=True)
    for method, count in (("setSingleData", 2), ("onItemClick", 1), ("onEventFrame", 1), ("createTabBtn", 1),
                          ("updateSlotData", 2), ("setItemCellData", 1), ("onItemUp", 1), ("clearSlot", 2)):
        change_page_size(abc, "ItemWindow2", method, count)
    widen_cell_grid(abc)
    widen_window_constructor(abc)
    relayout_init(abc)
    relayout_text_fields(abc)
    return bytes(abc.data)


def abc_start(payload: bytes, tag: int) -> int:
    return 0 if tag == 72 else payload.index(b"\0", 4) + 1


def patch_swf(data: bytes) -> bytes:
    if data[:3] not in (b"FWS", b"CWS"):
        raise ValueError("Unsupported SWF compression")
    raw = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    pos = (5 + (raw[0] >> 3) * 4 + 7) // 8 + 4
    patched_tags = 0
    while pos < len(raw):
        start = pos
        header = struct.unpack_from("<H", raw, pos)[0]
        pos += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from("<I", raw, pos)[0]
            pos += 4
        payload = raw[pos:pos + length]
        if tag in (72, 82) and b"ItemWindow2" in payload and b"createInitItems" in payload:
            head = abc_start(payload, tag)
            rebuilt = payload[:head] + patch_abc(payload[head:])
            tag_header = struct.pack("<HI", (tag << 6) | 63, len(rebuilt))
            raw = raw[:start] + tag_header + rebuilt + raw[pos + length:]
            pos = start + len(tag_header) + len(rebuilt)
            patched_tags += 1
            continue
        pos += length
    if patched_tags != 1:
        raise ValueError(f"Expected exactly one ABC with the bag window, found {patched_tags}")
    return data[:4] + struct.pack("<I", len(raw) + 8) + (zlib.compress(raw) if data[:3] == b"CWS" else raw)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    for path in sorted(ASSET_DIR.glob("MainLib*.swf")):
        original = path.read_bytes()
        try:
            result = patch_swf(original)
        except (ValueError, KeyError, IndexError) as error:
            print(f"{path.name}: skipped ({error})")
            continue
        if apply:
            backup = path.with_name(path.stem + ".before-bag-100.swf.bak")
            if not backup.exists():
                backup.write_bytes(original)
            temporary = path.with_suffix(".swf.tmp")
            temporary.write_bytes(result)
            temporary.replace(path)
        print(f"{path.name}: {'patched' if apply else 'patch validated; use --apply to write'}")


if __name__ == "__main__":
    main()
