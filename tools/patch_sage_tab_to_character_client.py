"""Move the 仙人 tab from the 血继限界 page of the character window to its 人物 page (after 属性, 手里剑 and 结印).

patch_sage_client.py put the tab after 白眼. 仙人模式 is no bloodline, so it now sits beside the other tabs of the 人物 page:

  CharWindow2.createButtons      the 仙人 tab and its flag `sage` are taken from the 血继限界 page's list and added to the 人物 page's
  CharWindow2.createCharPanel    shows SageManager's panel for that flag (slot 3, after 结印's slot 2)

The panel's case that createBingQiPanel still holds can no longer be reached. This patch edits the MainLib.swf the earlier patches
left, so it starts from the copy it keeps once as MainLib.before-sage-in-character.swf.bak.

Run with --apply to write.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import patch_byakugan_client as base  # noqa: E402
import patch_sage_client as sage  # noqa: E402
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from patch_byakugan_client import BUILTIN_PUSH, CHAR_WINDOW, PANEL_FLAGS, SWF, method_block, replace_body, single_index  # noqa: E402

KEY = 'sage'
PREVIOUS_PAGE_KEY = 'jieYin'            # the last tab of the 人物 page
NEW_SLOT = 3
PANEL_LABEL, MISS_LABEL = 'ofs0920', 'ofs0921'
SAGE_TAB = ['getlocal1', 'pushstring "仙人"', BUILTIN_PUSH, 'getlocal0', PANEL_FLAGS, f'pushstring "{KEY}"', BUILTIN_PUSH]


def move_tab(block: list[str]) -> list[str]:
    """createButtons: the two pushes of the 仙人 tab leave the 血继限界 list and follow the 结印 tab's in the 人物 list."""
    start = single_index(block, 'pushstring "仙人"') - 1
    if block[start:start + len(SAGE_TAB)] != SAGE_TAB:
        raise ValueError('createButtons: the 仙人 tab is not where expected')
    without = block[:start] + block[start + len(SAGE_TAB):]
    anchor = single_index(without, f'pushstring "{PREVIOUS_PAGE_KEY}"')
    if without[anchor + 1] != BUILTIN_PUSH or not without[anchor + 2].endswith(':'):
        raise ValueError('createButtons: the 结印 tab is not where expected')
    return without[:anchor + 3] + SAGE_TAB + without[anchor + 3:]


def show_panel(block: list[str]) -> list[str]:
    """createCharPanel: the `sage` flag shows SageManager's panel."""
    return sage.add_panel_case(block, PREVIOUS_PAGE_KEY, KEY, NEW_SLOT, PANEL_LABEL, MISS_LABEL)


def add_hooks(source: Path, target: Path, work: Path) -> None:
    swf = source.read_bytes()
    abc = next(blob for blob in abc_blobs(swf) if class_method_bodies(blob, 'CharWindow2'))
    bodies = class_method_bodies(abc, 'CharWindow2')
    lines = base.export_class(source, CHAR_WINDOW, work / 'window')
    current = source
    for number, (method, edit) in enumerate((('createButtons', move_tab), ('createCharPanel', show_panel))):
        following = work / f'moved-{number}.swf'
        replace_body(current, following, CHAR_WINDOW, bodies[method], edit(method_block(lines, method)), work)
        current = following
    shutil.copyfile(current, target)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-sage-in-character.swf.bak')
    original = backup.read_bytes() if backup.exists() else SWF.read_bytes()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'source.swf'
        source.write_bytes(original)
        patched = work / 'patched.swf'
        add_hooks(source, patched, work)
        if apply:
            if not backup.exists():
                backup.write_bytes(original)
            shutil.copyfile(patched, SWF)
        print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
