"""Open the 须佐 form picker (the effect switch menu) when a player clicks 须佐之男一阶段, 须佐之男二阶段 or 完全体须佐能乎 in the 写轮眼 window.

The client can already show the menu (CharactorInfoPane.showEffectPickerWithOptions) once the server answers a state request while
UIConfig.effectSwitchPendingPopup is set, but nothing ever sets it, so players had no way to reach it. TongshuWindow.onClickBtn is

    setTab(target); updateData(_index); setExaltBtnEnbled(); if (TongshuSource.getInstance()._isStartMove) startMove();

and this appends, before its final returnvoid (the branch over startMove lands on the first appended instruction):

    if (curBtn == btn6 || curBtn == btn7 || curBtn == btn8) {
        UIConfig.effectSwitchPendingPopup = 1;
        API.client.requestEffectSwitch(1, -100);          // a negative value only asks for the state; the menu opens when it arrives
    }

No existing instruction moves, so no jump offset changes. Fails closed unless the method is exactly what is expected.
Run with --apply to update asset/MainLib*.swf (the original is kept once beside each as .before-susanoo-picker.swf.bak).
"""
from pathlib import Path
import argparse
import struct
import sys
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import patch_bag_pages_client as bag

ASSET_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset"
EFFECT_SLOT_QUERY = -100
GETLOCAL0, RETURNVOID, GETLEX, GETPROPERTY, SETPROPERTY, CALLPROPVOID, PUSHBYTE, IFEQ, IFNE = 0xD0, 0x47, 0x60, 0x66, 0x61, 0x4F, 0x24, 0x13, 0x14
SUSANOO_BUTTONS = ("btn6", "btn7", "btn8")          # 须佐之男一阶段, 须佐之男二阶段, 完全体须佐能乎


def u30(value: int) -> bytes:
    return bag.encode_u30(value)


def s24(value: int) -> bytes:
    return (value & 0xFFFFFF).to_bytes(3, "little")


def used_name_indexes(abc: bag.Abc, class_name: str, wanted: set[str]) -> dict[str, int]:
    """For each wanted property name, the multiname index the class's own methods use for it."""
    found: dict[str, set[int]] = {}
    for _, _, method in abc.instance_traits[class_name]:
        if method < 0 or method not in abc.bodies:
            continue
        for instruction in bag.decode(abc.code(method)):
            if instruction.opcode in (GETPROPERTY, SETPROPERTY, GETLEX, CALLPROPVOID, 0x46) and abc.name(instruction.operands[0]) in wanted:
                found.setdefault(abc.name(instruction.operands[0]), set()).add(instruction.operands[0])
    ambiguous = {name: indexes for name, indexes in found.items() if len(indexes) != 1}
    if ambiguous or set(found) != wanted:
        raise ValueError(f"{class_name}: expected one multiname each for {sorted(wanted)}, found {found}")
    return {name: next(iter(indexes)) for name, indexes in found.items()}


def picker_code(abc: bag.Abc) -> bytes:
    window = used_name_indexes(abc, "TongshuWindow", {"curBtn", *SUSANOO_BUTTONS, "UIConfig", "API"})
    pane = used_name_indexes(abc, "CharactorInfoPane", {"client", "requestEffectSwitch"})
    processor = used_name_indexes(abc, "AllInOneProcessor", {"effectSwitchPendingPopup"})

    def compare(button: str, branch_opcode: int, offset: int) -> bytes:
        return (bytes([GETLOCAL0, GETPROPERTY]) + u30(window["curBtn"]) + bytes([GETLOCAL0, GETPROPERTY]) + u30(window[button])
                + bytes([branch_opcode]) + s24(offset))

    open_menu = (bytes([GETLEX]) + u30(window["UIConfig"]) + bytes([PUSHBYTE, 1, SETPROPERTY]) + u30(processor["effectSwitchPendingPopup"])
                 + bytes([GETLEX]) + u30(window["API"]) + bytes([GETPROPERTY]) + u30(pane["client"])
                 + bytes([PUSHBYTE, 1, PUSHBYTE, EFFECT_SLOT_QUERY & 0xFF, CALLPROPVOID]) + u30(pane["requestEffectSwitch"]) + u30(2))
    checks = len(compare("btn6", IFEQ, 0))                    # every comparison has the same length
    to_menu_from_first = 2 * checks                           # skips the second and third comparisons
    to_menu_from_second = checks
    to_end_from_third = len(open_menu)
    return (compare("btn6", IFEQ, to_menu_from_first) + compare("btn7", IFEQ, to_menu_from_second)
            + compare("btn8", IFNE, to_end_from_third) + open_menu + bytes([RETURNVOID]))


def add_picker(abc: bag.Abc) -> None:
    method = abc.method_index("TongshuWindow", "onClickBtn")
    code = abc.code(method)
    instructions = bag.decode(code)
    names = [abc.name(i.operands[0]) for i in instructions if i.opcode == 0x4F]
    if names != ["setTab", "updateData", "setExaltBtnEnbled", "startMove"] or code[-1] != RETURNVOID or len(code) != 63:
        raise ValueError("TongshuWindow.onClickBtn is not the expected method")
    length_position, start, _ = abc.bodies[method]
    max_stack = abc.data[length_position - 4]
    if max_stack < 3:
        raise ValueError("The method's stack is too small for the added code")
    abc.set_code(method, code[:-1] + picker_code(abc))


def patch_abc(data: bytes) -> bytes:
    abc = bag.Abc(data)
    add_picker(abc)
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
        original = path.read_bytes()
        try:
            result = patch_swf(original)
        except (ValueError, KeyError, IndexError) as error:
            print(f"{path.name}: skipped ({error})")
            continue
        if apply:
            backup = path.with_name(path.stem + ".before-susanoo-picker.swf.bak")
            if not backup.exists():
                backup.write_bytes(original)
            temporary = path.with_suffix(".swf.tmp")
            temporary.write_bytes(result)
            temporary.replace(path)
        print(f"{path.name}: {'patched' if apply else 'patch validated; use --apply to write'}")


if __name__ == "__main__":
    main()
