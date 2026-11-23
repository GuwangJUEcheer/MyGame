"""The 手里剑 page has eight stage buttons instead of seven (the eighth is 仙法螺旋手里剑, see add_sage_rasen_shuriken.py).

ShouLiJianPanel.initView resets its page buttons with `reset(7, 1)`; the 7 becomes 8 (one P-code line, FFDec replaces just that
method's body). The original is kept once as MainLib.before-shuriken-stage8.swf.bak and every run starts from it.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import patch_byakugan_client as base  # noqa: E402
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body, single_index  # noqa: E402

SCRIPT = 'com.mxw.uifl.controls.jingMai.ShouLiJianPanel'
CLASS = 'ShouLiJianPanel'
PAGES_BEFORE, PAGES_AFTER = 7, 8


def eight_pages(block: list[str]) -> list[str]:
    anchor = single_index(block, f'pushbyte {PAGES_BEFORE}')
    block = list(block)
    block[anchor] = f'pushbyte {PAGES_AFTER}'
    return block


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-shuriken-stage8.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'source.swf'
        source.write_bytes(original)
        abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, CLASS))
        index = class_method_bodies(abc, CLASS)['initView']
        lines = export_class(source, SCRIPT, work / 'panel')
        patched = work / 'patched.swf'
        replace_body(source, patched, SCRIPT, index, eight_pages(method_block(lines, 'initView')), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
