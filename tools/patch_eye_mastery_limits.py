"""The 三大瞳术掌握 tab showed 闪避 and 暴击 against a limit of 100,000; the game caps both at 500 (per mille), so the bars now run to 500.

Only EyeMasteryPanel.show is edited (the three reads of FULL_BAR become the number 500), in the MainLib.swf as it is now, so the patches made after
patch_eye_mastery_client.py stay. client_src/.../EyeMasteryPanel.as carries the same change for a rebuild of that patch.
The state before this patch is kept once as MainLib.before-eye-limits.swf.bak and every run starts from it.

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

SCRIPT = 'com.mxw.uifl.controls.jingMai.EyeMasteryPanel'
CLASS = 'EyeMasteryPanel'
FULL_BAR = 'getlex QName(PrivateNamespace(null),"FULL_BAR")'
LIMIT = 'pushshort 500'


def patch_show(block: list[str]) -> list[str]:
    reads = block.count(FULL_BAR)
    if reads != 3:
        raise ValueError(f'expected three reads of FULL_BAR in show, found {reads}')
    return [LIMIT if line == FULL_BAR else line for line in block]


def patch(original: bytes, work: Path) -> bytes:
    source = work / 'in.swf'
    source.write_bytes(original)
    abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
    index = class_method_bodies(abc, CLASS)['show']
    block = patch_show(method_block(export_class(source, SCRIPT, work / 'before'), 'show'))
    target = work / 'out.swf'
    replace_body(source, target, SCRIPT, index, block, work)
    after = method_block(export_class(target, SCRIPT, work / 'after'), 'show')
    if after.count(LIMIT) != 3 or FULL_BAR in after:
        raise ValueError('the patched show is not what was asked for')
    return target.read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name(f'{SWF.stem}.before-eye-limits.swf.bak')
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
