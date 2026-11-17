"""One-click 提交卡片: the card window's submit button always sends the request, and says so.

GuwanshoujiWindow.onClickBtn1 refused to send anything unless the *selected* node could take a card
and was unfinished. The server now fills every node of the level at once, so the button must not
look at the selected node: both checks are cut out of the method. GuwanshoujiWindow.init gives the
button the label 一键提交. (FFDec replaces each method body from edited P-code.)

Run with --apply to write. The original is kept once as MainLib.before-card-one-click.swf.bak and
every run starts from it.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body  # noqa: E402

SCRIPT = 'com.mxw.uifl.controls.guwan.GuwanshoujiWindow'
METHOD, INIT = 'onClickBtn1', 'init'
BUTTON_LABEL = '一键提交'
LABEL_LOOKUP = ('getlex QName(PackageNamespace("com.mxw.common.gameCommon.language"),"CN")',
                'getproperty QName(PackageNamespace(""),"GUWAN_SHOUJI_REFER_KAPIAN")')
SCOPE_SETUP = ('getlocal0', 'pushscope')
EVENT_START = 'findpropstrict QName(PackageNamespace("com.mxw.uifl.events"),"GuwanshoujiWindowEvent")'


def drop_checks(block: list[str]) -> list[str]:
    """Keep the method's header and the event dispatch; cut the two notice-and-return checks between them."""
    code = block.index('code') + 1
    if tuple(block[code:code + 2]) != SCOPE_SETUP:
        raise ValueError(f'{METHOD}: unexpected start of code')
    start = block.index(EVENT_START)
    return block[:code + 2] + block[start:]


def relabel_button(block: list[str]) -> list[str]:
    """Where btn1's text is set from the language table, put the fixed label instead."""
    starts = [n for n in range(len(block) - 1) if tuple(block[n:n + 2]) == LABEL_LOOKUP]
    if len(starts) != 1:
        raise ValueError(f'{INIT}: expected one label lookup, found {len(starts)}')
    return block[:starts[0]] + [f'pushstring "{BUTTON_LABEL}"'] + block[starts[0] + 2:]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-card-one-click.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'source.swf'
        source.write_bytes(original)
        abc = next(blob for blob in abc_blobs(original) if class_method_bodies(blob, 'GuwanshoujiWindow'))
        indexes = class_method_bodies(abc, 'GuwanshoujiWindow')
        lines = export_class(source, SCRIPT, work / 'window')
        first, patched = work / 'first.swf', work / 'patched.swf'
        replace_body(source, first, SCRIPT, indexes[METHOD], drop_checks(method_block(lines, METHOD)), work)
        replace_body(first, patched, SCRIPT, indexes[INIT], relabel_button(method_block(lines, INIT)), work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
