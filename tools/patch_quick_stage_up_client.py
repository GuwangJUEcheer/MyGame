"""The right-click menu of a piece of equipment offers 快速进阶 (the 升阶灵石 window) up to 超影, not only up to 神.

ItemWindow2.filtrateItemMenu adds the entry when the piece's stage is JIESHU .. JIESHU + 2 (6 to 8: 100, 120 and 130 level pieces).
神 is stage 9 and 超影 stage 10, so the `+ 2` becomes `+ 4` (one P-code line; FFDec replaces just that method's body). The server
decides what a stone can do (QUICK_STAGE_UP_STAGES) and the data links the tiers (link_god_to_six_paths.py).
The original is kept once as MainLib.before-quick-stage-up.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body  # noqa: E402

SCRIPT = 'com.mxw.uifl.controls.ItemWindow2'
CLASS = 'ItemWindow2'
METHOD = 'filtrateItemMenu'
JIESHU = 'getproperty QName(PackageNamespace(""),"JIESHU")'
STEPS_BEFORE, STEPS_AFTER = 2, 4


def reach_further(block: list[str]) -> list[str]:
    anchors = [n for n, line in enumerate(block) if line == JIESHU and block[n + 1] == f'pushbyte {STEPS_BEFORE}' and block[n + 2] == 'add']
    if len(anchors) != 1:
        raise ValueError(f'expected one "JIESHU + {STEPS_BEFORE}", found {len(anchors)}')
    block = list(block)
    block[anchors[0] + 1] = f'pushbyte {STEPS_AFTER}'
    return block


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-quick-stage-up.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'source.swf'
        source.write_bytes(original)
        abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
        index = class_method_bodies(abc, CLASS)[METHOD]
        lines = export_class(source, SCRIPT, work / 'window')
        patched = work / 'patched.swf'
        replace_body(source, patched, SCRIPT, index, reach_further(method_block(lines, METHOD)), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
