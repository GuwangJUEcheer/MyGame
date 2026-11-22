"""Let the client strengthen level-160 equipment to 20 stars and refine it with 精炼锤 up to 25.

The 强化 window (EquipStrengthWindow) stops at 10 stars and the 精炼 panel (EquipBaiLianPanel) offers only 10 -> 11. The two
classes are compiled again from tools/client_src/high_stars (the 120-level 20/21-star version staged in
output/equipment-high-stars, moved to level 160, 20 stars and 25 refined stars) and put into MainLib.swf with FFDec.

Run with --apply to write. The current MainLib.swf is kept once as MainLib.before-high-stars.swf.bak.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

from patch_byakugan_client import SWF, ffdec

SOURCES = Path(__file__).resolve().parent / 'client_src/high_stars'
CLASSES = ('EquipStrengthWindow', 'EquipBaiLianPanel')
PACKAGE = 'com.mxw.uifl.controls.equip'


def compiled(source: Path, target: Path, work: Path) -> None:
    current = source
    for number, name in enumerate(CLASSES):
        following = work / f'step-{number}.swf'
        ffdec('-replace', current, following, f'{PACKAGE}.{name}', SOURCES / f'{name}.as')
        current = following
    shutil.copyfile(current, target)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-high-stars.swf.bak')
    with tempfile.TemporaryDirectory() as temp:
        patched = Path(temp) / 'patched.swf'
        compiled(backup if backup.exists() else SWF, patched, Path(temp))
        if apply:
            if not backup.exists():
                shutil.copyfile(SWF, backup)
            shutil.copyfile(patched, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
