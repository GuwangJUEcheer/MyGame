"""Add a "写轮眼设置" button to the 写轮眼 window (TongshuWindow) that opens the effect switch menu, where a player picks which 须佐 form shows.

The client already has the menu (CharactorInfoPane.showEffectPickerWithOptions, opened when the server answers a state request while
UIConfig.effectSwitchPendingPopup is set) but nothing ever asked for it. This patch

  * appends to TongshuWindow.createChildren a button "写轮眼设置" at the right edge just above the stage attributes, named "susanooPicker",
    whose click goes to the window's own onClickBtn;
  * prefixes TongshuWindow.onClickBtn with: if (event.target.name == "susanooPicker") { UIConfig.effectSwitchPendingPopup = 1;
    API.client.requestEffectSwitch(1, -100); return; }      // a negative value only asks for the state; the menu opens when it arrives
  * opens the form menu as wide as its longest label instead of 120 px (the names of the 须佐 views were cut off);
  * shortens the labels of the three 须佐 stage buttons (须佐之男一阶段 ...) so they fit the 70 px buttons instead of being cut off.

Two strings are added at the end of the ABC string pool; every other string, multiname and instruction keeps its index, and the only
code that changes size is the end of createChildren and the start of onClickBtn (neither is jumped over by a branch).
Fails closed unless each method is what is expected. Run with --apply to update asset/MainLib*.swf (the original is kept once beside
each as .before-susanoo-picker.swf.bak, and --apply always starts from that original).
"""
from collections import Counter
from pathlib import Path
import argparse
import struct
import sys
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import abc_method_bodies as abc_tools
import patch_bag_pages_client as bag

ASSET_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset"
QUERY_VALUE = -100
PICKER_NAME = "susanooPicker"
PICKER_LABEL = "写轮眼设置"
PICKER_BOX = {"x": 303, "y": 166, "width": 110}      # high enough that the window's lower edge does not cut the label
MENU_WIDTH_ARGUMENT = 120               # MPopupMenu(labels, 120) in showEffectPickerWithOptions: a fixed width that cuts the longer form names
AUTO_MENU_WIDTH = 0                     # 0 makes the menu as wide as its widest label
SHORT_LABELS = {"须佐之男一阶段": "须佐一阶段", "须佐之男二阶段": "须佐二阶段", "完全体须佐能乎": "完全体须佐"}   # five characters fit a button
GETLOCAL0, GETLOCAL1, DUP, SWAP, RETURNVOID = 0xD0, 0xD1, 0x2A, 0x2B, 0x47
PUSHBYTE, PUSHSHORT, PUSHSTRING, PUSHTRUE, PUSHFALSE = 0x24, 0x25, 0x2C, 0x26, 0x27
GETLEX, GETPROPERTY, SETPROPERTY, CALLPROPVOID, FINDPROPSTRICT, CONSTRUCTPROP, IFNE = 0x60, 0x66, 0x61, 0x4F, 0x5D, 0x4A, 0x14


def u30(value: int) -> bytes:
    return bag.encode_u30(value)


def s24(value: int) -> bytes:
    return (value & 0xFFFFFF).to_bytes(3, "little")


def add_strings(data: bytes, new_strings: list[str]) -> tuple[bytes, list[int]]:
    """The ABC with strings appended to its string pool, and their indexes."""
    reader = abc_tools.Reader(data, 4)
    reader.many_u30(max(0, reader.u30() - 1))
    reader.many_u30(max(0, reader.u30() - 1))
    reader.skip(8 * max(0, reader.u30() - 1))
    count_position = reader.offset
    count = reader.u30()
    count_end = reader.offset
    for _ in range(max(0, count - 1)):
        reader.string()
    encoded = b"".join(u30(len(text.encode("utf-8"))) + text.encode("utf-8") for text in new_strings)
    patched = data[:count_position] + u30(count + len(new_strings)) + data[count_end:reader.offset] + encoded + data[reader.offset:]
    return patched, [count + offset for offset in range(len(new_strings))]


def index_in(abc: bag.Abc, methods, name: str, opcodes: tuple[int, ...]) -> int:
    """The multiname index code uses for a name: the one used most often by the given methods."""
    used = Counter()
    for method in methods:
        try:
            instructions = bag.decode(abc.code(method))
        except (ValueError, IndexError):          # the decoder only knows the instructions the earlier patches needed; other methods are skipped
            continue
        for instruction in instructions:
            if instruction.opcode in opcodes and instruction.operands and abc.name(instruction.operands[0]) == name:
                used[instruction.operands[0]] += 1
    if not used:
        raise ValueError(f"no {name} in the given methods")
    return used.most_common(1)[0][0]


def window_methods(abc: bag.Abc, class_name: str) -> list[int]:
    return [method for _, _, method in abc.instance_traits[class_name] if method in abc.bodies]


def no_exception_table(abc: bag.Abc, method: int) -> None:
    _, start, length = abc.bodies[method]
    if abc.data[start + length] != 0:
        raise ValueError("The method has an exception table, whose offsets would move")


def shorten_stage_labels(abc: bag.Abc, strings: list[str], short_index: dict[str, int], method: int) -> None:
    code = abc.code(method)
    patched = bytearray(code)
    wanted = {strings.index(old): short_index[new] for old, new in SHORT_LABELS.items()}
    replaced = 0
    for instruction in bag.decode(code):
        if instruction.opcode == PUSHSTRING and instruction.operands[0] in wanted:
            replacement = wanted[instruction.operands[0]]
            if len(u30(replacement)) != len(u30(instruction.operands[0])):
                raise ValueError("A shortened label needs an index of another size")
            patched[instruction.start + 1:instruction.end] = u30(replacement)
            replaced += 1
    if replaced != len(SHORT_LABELS):
        raise ValueError(f"Expected {len(SHORT_LABELS)} stage labels, found {replaced}")
    abc.set_code(method, bytes(patched))


def name_property_index(abc: bag.Abc) -> int:
    """The multiname of DisplayObject.name: the one the whole client uses most for the name `name`."""
    if not hasattr(abc, "name_property"):
        abc.name_property = index_in(abc, list(abc.bodies), "name", (SETPROPERTY, GETPROPERTY))
    return abc.name_property


def picker_button_code(abc: bag.Abc, label: int, name: int) -> bytes:
    methods = window_methods(abc, "TongshuWindow")
    button = index_in(abc, methods, "MButtonF", (FINDPROPSTRICT,))
    constructor = index_in(abc, methods, "MButtonF", (CONSTRUCTPROP,))
    text, width = (index_in(abc, methods, property_name, (SETPROPERTY,)) for property_name in ("text", "width"))
    x, y = (index_in(abc, methods, property_name, (SETPROPERTY,)) for property_name in ("x", "y"))
    mouse_event, click = index_in(abc, methods, "MouseEvent", (GETLEX,)), index_in(abc, methods, "CLICK", (GETPROPERTY,))
    on_click, add_listener = index_in(abc, methods, "onClickBtn", (GETPROPERTY,)), index_in(abc, methods, "addEventListener", (CALLPROPVOID,))
    add_child = index_in(abc, methods, "addChild", (CALLPROPVOID,))
    name_property = name_property_index(abc)

    def set_property(property_index: int, push: bytes) -> bytes:
        return bytes([DUP]) + push + bytes([SETPROPERTY]) + u30(property_index)

    return (bytes([FINDPROPSTRICT]) + u30(button) + bytes([CONSTRUCTPROP]) + u30(constructor) + u30(0)
            + set_property(text, bytes([PUSHSTRING]) + u30(label))
            + set_property(width, bytes([PUSHSHORT]) + u30(PICKER_BOX["width"]))
            + set_property(x, bytes([PUSHSHORT]) + u30(PICKER_BOX["x"]))
            + set_property(y, bytes([PUSHSHORT]) + u30(PICKER_BOX["y"]))
            + set_property(name_property, bytes([PUSHSTRING]) + u30(name))
            + bytes([DUP, GETLEX]) + u30(mouse_event) + bytes([GETPROPERTY]) + u30(click)
            + bytes([GETLOCAL0, GETPROPERTY]) + u30(on_click) + bytes([PUSHFALSE, PUSHBYTE, 0, PUSHTRUE, CALLPROPVOID]) + u30(add_listener) + u30(5)
            + bytes([GETLOCAL0, SWAP, CALLPROPVOID]) + u30(add_child) + u30(1))


def picker_click_code(abc: bag.Abc, name: int) -> bytes:
    methods = window_methods(abc, "TongshuWindow")
    target = index_in(abc, [abc.method_index("TongshuWindow", "onClickBtn")], "target", (GETPROPERTY,))
    name_property = name_property_index(abc)
    ui_config, api = index_in(abc, methods, "UIConfig", (GETLEX,)), index_in(abc, methods, "API", (GETLEX,))
    client, request = (index_in(abc, window_methods(abc, "CharactorInfoPane"), property_name, opcodes)
                       for property_name, opcodes in (("client", (GETPROPERTY,)), ("requestEffectSwitch", (CALLPROPVOID,))))
    pending = index_in(abc, window_methods(abc, "AllInOneProcessor"), "effectSwitchPendingPopup", (SETPROPERTY,))
    open_menu = (bytes([GETLEX]) + u30(ui_config) + bytes([PUSHBYTE, 1, SETPROPERTY]) + u30(pending)
                 + bytes([GETLEX]) + u30(api) + bytes([GETPROPERTY]) + u30(client)
                 + bytes([PUSHBYTE, 1, PUSHBYTE, QUERY_VALUE & 0xFF, CALLPROPVOID]) + u30(request) + u30(2) + bytes([RETURNVOID]))
    return (bytes([GETLOCAL1, GETPROPERTY]) + u30(target) + bytes([GETPROPERTY]) + u30(name_property)
            + bytes([PUSHSTRING]) + u30(name) + bytes([IFNE]) + s24(len(open_menu)) + open_menu)


def widen_effect_menu(abc: bag.Abc) -> None:
    """MPopupMenu(labels, 120) becomes MPopupMenu(labels, 0): the same two bytes, so nothing moves."""
    method = abc.method_index("CharactorInfoPane", "showEffectPickerWithOptions")
    code = abc.code(method)
    widths = [i for i in bag.decode(code) if i.opcode == PUSHBYTE and i.operands[0] == MENU_WIDTH_ARGUMENT]
    if len(widths) != 1:
        raise ValueError("CharactorInfoPane.showEffectPickerWithOptions does not build its menu as expected")
    patched = bytearray(code)
    patched[widths[0].start + 1] = AUTO_MENU_WIDTH
    abc.set_code(method, bytes(patched))


def patch_abc(data: bytes) -> bytes:
    added = [PICKER_LABEL, PICKER_NAME, *SHORT_LABELS.values()]
    data, indexes = add_strings(data, added)
    short_index = dict(zip(added, indexes))
    label, name = short_index[PICKER_LABEL], short_index[PICKER_NAME]
    abc = bag.Abc(data)
    strings, _ = abc_tools.read_constant_pool(abc_tools.Reader(bytes(abc.data), 4))

    create = abc.method_index("TongshuWindow", "createChildren")
    code = abc.code(create)
    if len(code) != 3367 or code[-1] != RETURNVOID or code.count(bytes([PUSHSTRING])) < 3:
        raise ValueError("TongshuWindow.createChildren is not the expected method")
    no_exception_table(abc, create)
    abc.set_code(create, code[:-1] + picker_button_code(abc, label, name) + bytes([RETURNVOID]))
    shorten_stage_labels(abc, strings, short_index, create)

    click = abc.method_index("TongshuWindow", "onClickBtn")
    code = abc.code(click)
    names = [abc.name(i.operands[0]) for i in bag.decode(code) if i.opcode == CALLPROPVOID]
    if names != ["setTab", "updateData", "setExaltBtnEnbled", "startMove"] or len(code) != 63 or code[9] != GETLOCAL0:
        raise ValueError("TongshuWindow.onClickBtn is not the expected method")
    no_exception_table(abc, click)
    abc.set_code(click, code[:9] + picker_click_code(abc, name) + code[9:])
    widen_effect_menu(abc)
    return bytes(abc.data)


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
        if tag in (72, 82) and b"onClickBtn" in payload and b"TongshuWindow" in payload:
            head = bag.abc_start(payload, tag)
            rebuilt = payload[:head] + patch_abc(payload[head:])
            tag_header = struct.pack("<HI", (tag << 6) | 63, len(rebuilt))
            raw = raw[:start] + tag_header + rebuilt + raw[pos + length:]
            pos = start + len(tag_header) + len(rebuilt)
            patched_tags += 1
            continue
        pos += length
    if patched_tags != 1:
        raise ValueError(f"Expected exactly one ABC with TongshuWindow, found {patched_tags}")
    return data[:4] + struct.pack("<I", len(raw) + 8) + (zlib.compress(raw) if data[:3] == b"CWS" else raw)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    for path in sorted(ASSET_DIR.glob("MainLib*.swf")):
        backup = path.with_name(path.stem + ".before-susanoo-picker.swf.bak")
        original = backup.read_bytes() if backup.exists() else path.read_bytes()
        try:
            result = patch_swf(original)
        except (ValueError, KeyError, IndexError) as error:
            print(f"{path.name}: skipped ({error})")
            continue
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            temporary = path.with_suffix(".swf.tmp")
            temporary.write_bytes(result)
            temporary.replace(path)
        print(f"{path.name}: {'patched' if apply else 'patch validated; use --apply to write'}")


if __name__ == "__main__":
    main()
