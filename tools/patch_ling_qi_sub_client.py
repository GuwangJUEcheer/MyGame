"""A second 灵器 place with its own tab: 副灵器 under 仙人 in the 人物 window's first tab (角色).

Two classes are compiled again from tools/client_src/ling_qi_sub and replaced in MainLib.swf with FFDec:
LingEquipProcessor (reads the 副灵器 data trailing the server's 灵器 page packet, sends actions 7 and 8, hands the data to the tab)
CharWindow2 (the tab: a second character page, because FFDec cannot add a new class to the SWF)
and EquipPane (the 灵器's menu loses 改变外观: the 灵器外观 window is gone, and the face list now only feeds the tab).

Every run starts from MainLib.before-ling-qi-sub.swf.bak (the SWF before any of this), so it can be run again after an edit.
Run with --apply to write.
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
    'CharWindow2': 'com.mxw.uifl.controls.char.CharWindow2',
    'EquipPane': 'com.mxw.uifl.controls.char.EquipPane',
}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-ling-qi-sub.swf.bak')
    with tempfile.TemporaryDirectory() as temp:
        current = backup if backup.exists() else SWF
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
