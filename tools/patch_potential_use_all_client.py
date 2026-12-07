"""Make 全部使用 on a 通灵潜力符 reach the server: the 潜力提升 window it opens used to ask for one charm at a time.

ItemWindow2 hands its use-all choice to PetQianLiTiShengWindow.useAllNext, and the window sends it as the fourth argument of
requestUseItem. Both classes are compiled again from tools/client_src/potential_use_all (the decompiled classes plus those lines)
and replaced in MainLib.swf with FFDec.

Run with --apply to write. The current MainLib.swf is kept once as MainLib.before-potential-use-all.swf.bak.
"""
from pathlib import Path
import argparse
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
JAVA = Path('C:/Program Files/JetBrains/WebStorm 2025.1.3/jbr/bin/java.exe')
FFDEC = ROOT / 'tools/ffdec/ffdec-cli.jar'
SWF = ROOT / 'www/act_web_nya_208_isolated/asset/MainLib.swf'
SOURCES = Path(__file__).resolve().parent / 'client_src/potential_use_all'
CLASSES = (('com.mxw.uifl.controls.equip.PetQianLiTiShengWindow', 'PetQianLiTiShengWindow.as'),
           ('com.mxw.uifl.controls.ItemWindow2', 'ItemWindow2.as'))


def compiled(source: Path, target: Path, work: Path) -> None:
    current = source
    for number, (name, script) in enumerate(CLASSES):
        following = work / f'step-{number}.swf'
        subprocess.run([str(JAVA), '-jar', str(FFDEC), '-replace', str(current), str(following), name, str(SOURCES / script)],
                       check=True, capture_output=True)
        current = following
    shutil.copyfile(current, target)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-potential-use-all.swf.bak')
    with tempfile.TemporaryDirectory() as temp:
        patched = Path(temp) / 'patched.swf'
        compiled(SWF, patched, Path(temp))
        if apply:
            if not backup.exists():
                shutil.copyfile(SWF, backup)
            shutil.copyfile(patched, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
