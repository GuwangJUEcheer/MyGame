"""Let the client show a 连斩 buff for any tier, not only the eight it was built with.

LianzhanHandler.applyBuff looked the buff's skill id up by name (`LianzhanHandler["STAGE" + stage]`, constants STAGE1-STAGE8),
so tier 9 got id 0 and no icon. The lookup becomes the arithmetic the constants spell out, `9000000 + stage`:

    getglobalscope / getslot 1 / pushstring "STAGE" / getlocal1 / add / getproperty MultinameL(...)
        ->  pushint 9000000 / getlocal1 / add

Run with --apply to write. The current MainLib.swf is kept once as MainLib.before-lianzhan-9.swf.bak.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body, single_index  # noqa: E402

HANDLER = 'com.mxw.game.world.handlers.LianzhanHandler'
BUFF_ID_BASE = 9_000_000


def compute_buff_id(block: list[str]) -> list[str]:
    anchor = single_index(block, 'pushstring "STAGE"')
    lookup = block[anchor - 2:anchor + 5]
    if not (lookup[0] == 'getglobalscope' and lookup[1] == 'getslot 1' and lookup[3] == 'getlocal1' and lookup[4] == 'add'
            and lookup[5].startswith('getproperty MultinameL(') and lookup[6] == 'convert_i'):
        raise ValueError('applyBuff: the stage lookup is not where expected')
    return block[:anchor - 2] + [f'pushint {BUFF_ID_BASE}', 'getlocal1', 'add'] + block[anchor + 4:]


def patched_swf(source: Path, target: Path, work: Path) -> None:
    abc = next(blob for blob in abc_blobs(source.read_bytes()) if class_method_bodies(blob, 'LianzhanHandler'))
    index = class_method_bodies(abc, 'LianzhanHandler')['applyBuff']
    lines = export_class(source, HANDLER, work / 'handler')
    replace_body(source, target, HANDLER, index, compute_buff_id(method_block(lines, 'applyBuff')), work)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-lianzhan-9.swf.bak')
    with tempfile.TemporaryDirectory() as temp:
        patched = Path(temp) / 'patched.swf'
        patched_swf(backup if backup.exists() else SWF, patched, Path(temp))
        if apply:
            if not backup.exists():
                shutil.copyfile(SWF, backup)
            shutil.copyfile(patched, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
