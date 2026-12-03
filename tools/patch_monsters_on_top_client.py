"""Draw every monster on the client's topmost layer, so no map decoration (grass, bushes, ground tiles) can ever cover one.

The client puts an actor on the layer of the foothold under its feet (AbstractPhysicObject.tikcLayer), and a map piece of a
higher layer is drawn over it. Monster.tikcLayer is

    if (bianyiOrBossEffect) layerAura();
    super.tikcLayer(param1);

and this replaces the last line with ALayerManager.getInstance().getALayer(7).addChild(this), the call the base class itself
makes for an actor that has no foothold yet. Only the tail of a short method with one forward branch over the aura call
changes, so no jump offset moves. Fails closed unless the method is byte-for-byte what is expected.

Run with --apply to update asset/MainLib*.swf (the original is kept once beside each as .before-monsters-on-top.swf.bak).
"""
from pathlib import Path
import argparse
import struct
import sys
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import patch_bag_pages_client as bag

ASSET_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset"
TOP_LAYER = 7
SUPER_CALL = bytes.fromhex("d0d14ee92301")           # getlocal0 getlocal1 callsupervoid tikcLayer(1)


def put_on_top_layer(abc: bag.Abc) -> None:
    monster = abc.method_index("Monster", "tikcLayer")
    base = abc.code(abc.method_index("AbstractPhysicObject", "tikcLayer"))
    layer_call = bytes([0x60]) + base[18:20]                # getlex ALayerManager: the operand the base class uses at its first getlex
    get_instance = base[20:25]                              # callproperty getInstance(0)
    get_layer = base[base.index(bytes([0x24, TOP_LAYER])) + 2:][:5]    # callproperty getALayer(1) right after pushbyte 7
    add_child = base[base.index(bytes([0x24, TOP_LAYER])) + 2 + 5 + 1:][:5]    # getlocal0, then callpropvoid addChild(1)
    if layer_call != bytes.fromhex("60da03") or get_instance[0] != 0x46 or get_layer[0] != 0x46 or add_child[0] != 0x4F:
        raise ValueError("The base class does not place an actor the way this patch expects")
    code = abc.code(monster)
    if code.count(SUPER_CALL) != 1 or not code.endswith(SUPER_CALL + b"\x47"):
        raise ValueError("Monster.tikcLayer is not the expected method")
    on_top = layer_call + get_instance + bytes([0x24, TOP_LAYER]) + get_layer + b"\xd0" + add_child
    abc.set_code(monster, code[:-len(SUPER_CALL) - 1] + on_top + b"\x47")


def patch_abc(data: bytes) -> bytes:
    abc = bag.Abc(data)
    put_on_top_layer(abc)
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
        if tag in (72, 82) and b"tikcLayer" in payload and b"bianyiOrBossEffect" in payload:
            head = bag.abc_start(payload, tag)
            rebuilt = payload[:head] + patch_abc(payload[head:])
            tag_header = struct.pack("<HI", (tag << 6) | 63, len(rebuilt))
            raw = raw[:start] + tag_header + rebuilt + raw[pos + length:]
            pos = start + len(tag_header) + len(rebuilt)
            patched_tags += 1
            continue
        pos += length
    if patched_tags != 1:
        raise ValueError(f"Expected exactly one ABC with Monster, found {patched_tags}")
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
            backup = path.with_name(path.stem + ".before-monsters-on-top.swf.bak")
            if not backup.exists():
                backup.write_bytes(original)
            temporary = path.with_suffix(".swf.tmp")
            temporary.write_bytes(result)
            temporary.replace(path)
        print(f"{path.name}: {'patched' if apply else 'patch validated; use --apply to write'}")


if __name__ == "__main__":
    main()
