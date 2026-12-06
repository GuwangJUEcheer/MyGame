"""A second 灵器 place with its own page: the 灵器 cell's right-click menu gets 副灵器, which opens the (until now unreachable) 灵器 window.

Four classes are compiled again from tools/client_src/ling_qi_sub and replaced in MainLib.swf with FFDec:
LingEquipProcessor (reads the 副灵器 data trailing the face list, sends actions 7 and 8), LingQiFaceSelectWindow (the page) and
EquipPane (the menu entry on every worn 灵器, named 副灵器) and ItemWindow2 (the same entry in a bag 灵器's menu; built on the 全部使用 version).

Run with --apply to write. The current MainLib.swf is kept once as MainLib.before-ling-qi-sub.swf.bak.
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
SOURCES = Path(__file__).resolve().parent / 'client_src/ling_qi_sub'
CLASSES = {
    'LingEquipProcessor': 'com.mxw.net.client.handlers.channel.LingEquipProcessor',
    'LingQiFaceSelectWindow': 'com.mxw.uifl.controls.lingQi.LingQiFaceSelectWindow',
    'EquipPane': 'com.mxw.uifl.controls.char.EquipPane',
    'ItemWindow2': 'com.mxw.uifl.controls.ItemWindow2',
}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-ling-qi-sub.swf.bak')
    with tempfile.TemporaryDirectory() as temp:
        current = SWF
        for name, class_name in CLASSES.items():
            patched = Path(temp) / f'{name}.swf'
            subprocess.run([str(JAVA), '-jar', str(FFDEC), '-replace', str(current), str(patched), class_name, str(SOURCES / f'{name}.as')], check=True, capture_output=True)
            current = patched
        if apply:
            if not backup.exists():
                shutil.copyfile(SWF, backup)
            shutil.copyfile(current, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
