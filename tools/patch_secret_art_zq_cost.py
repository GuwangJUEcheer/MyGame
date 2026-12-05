"""The 查克拉精华 cost of 昼虎 (1000) and 夜凯 (10000) does not grow with the level.

SkillDataTool.getSkillConsumeZQ takes consumeZqLevel x level for an ordinary skill and a fixed number for a few forbidden arts; the two secret arts join the fixed ones (the server's
SECRET_ART_ZQ_COST says the same). Works on the live MainLib.swf in place (keep a backup); run it once with --apply.
"""
from pathlib import Path
import argparse
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import patch_byakugan_client as byakugan  # noqa: E402
from patch_byakugan_client import SWF, ffdec  # noqa: E402

byakugan.FFDEC = Path(__file__).resolve().parent / 'ffdec' / 'ffdec-cli.jar'
SCRIPT = 'com.mxw.roles.mobAttack.SkillDataTool'
ANCHOR = '''            case 4005:
               return 500;
'''
ADDED = '''            case 9533:
               return 1000;
            case 9534:
               return 10000;
'''


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    relative = SCRIPT.replace('.', '/') + '.as'
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        ffdec('-selectclass', SCRIPT, '-export', 'script', work / 'src', SWF)
        source = work / 'src' / 'scripts' / relative
        text = source.read_bytes().decode('utf-8').replace('\r\n', '\n')
        if text.count(ANCHOR) != 1 or 'return 10000;' in text:
            raise ValueError('anchor not found exactly once (already patched?)')
        source.write_bytes(text.replace(ANCHOR, ADDED + ANCHOR).encode('utf-8'))
        result = work / 'out.swf'
        ffdec('-replace', SWF, result, SCRIPT, source)
        if apply:
            shutil.copyfile(result, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
