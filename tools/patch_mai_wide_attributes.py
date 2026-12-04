"""The 八门 totals (总览 and the level-up panel) were read as signed 16-bit numbers, so everything above 32,767 showed as 32,767.

SubAttribute.decode reads a count and then, per attribute, a byte id and a readShort value; only the 八门 classes use it. The value now
reads with readInt, and the server writes the totals as 32-bit (tools/fake_flash_server.py, _send_original_mai_text actions 3 and 5).
The state before this patch is kept once as MainLib.before-mai-wide-attributes.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
import patch_byakugan_client as base  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body  # noqa: E402

base.FFDEC = Path(__file__).resolve().parent / 'ffdec' / 'ffdec-cli.jar'    # the shared path points at a folder that has since moved

SCRIPT = 'com.mxw.data.attribute.SubAttribute'
CLASS = 'SubAttribute'
READ_SHORT = 'callproperty QName(PackageNamespace(""),"readShort"), 0'
READ_INT = 'callproperty QName(PackageNamespace(""),"readInt"), 0'


def wider_decode(block: list[str]) -> list[str]:
    """The attribute value (the second readShort, after the count) becomes readInt."""
    positions = [n for n, line in enumerate(block) if line == READ_SHORT]
    if len(positions) != 2:
        raise ValueError(f'expected the count and the value, found {len(positions)} readShort calls')
    return block[:positions[1]] + [READ_INT] + block[positions[1] + 1:]


def patch(original: bytes, work: Path) -> bytes:
    source = work / 'in.swf'
    source.write_bytes(original)
    abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
    index = class_method_bodies(abc, CLASS)['decode']
    lines = export_class(source, SCRIPT, work / 'before')
    block = wider_decode(method_block(lines, 'decode'))
    target = work / 'out.swf'
    replace_body(source, target, SCRIPT, index, block, work)
    after = method_block(export_class(target, SCRIPT, work / 'after'), 'decode')
    if after.count(READ_INT) != 1 or after.count(READ_SHORT) != 1:
        raise ValueError('the patched decode is not what was asked for')
    return target.read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name(f'{SWF.stem}.before-mai-wide-attributes.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        patched = patch(original, Path(temp))
    if apply:
        if not backup.exists():
            backup.write_bytes(original)
        SWF.write_bytes(patched)
    print(SWF.name, 'patched' if apply else 'validated')


if __name__ == '__main__':
    main()
