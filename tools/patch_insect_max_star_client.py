"""The insect tooltip writes (满星) from star 25, the last one, and no longer from star 17.

MToolTipKunChong is compiled again from tools/client_src/insect_max_star and replaced in MainLib.swf with FFDec.

Run with --apply to write. The current MainLib.swf is kept once as MainLib.before-insect-max-star.swf.bak.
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
SOURCE = Path(__file__).resolve().parent / 'client_src/insect_max_star/MToolTipKunChong.as'
CLASS = 'com.mxw.uifl.base.controls.tips.MToolTipKunChong'


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-insect-max-star.swf.bak')
    with tempfile.TemporaryDirectory() as temp:
        patched = Path(temp) / 'patched.swf'
        subprocess.run([str(JAVA), '-jar', str(FFDEC), '-replace', str(SWF), str(patched), CLASS, str(SOURCE)], check=True, capture_output=True)
        if apply:
            if not backup.exists():
                shutil.copyfile(SWF, backup)
            shutil.copyfile(patched, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
