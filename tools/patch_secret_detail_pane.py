"""昼虎 (9533) and 夜凯 (9534) on the 奥义禁术 page show their 学习方法 instead of "尚未可知".

SkillDetailPane.setData treats every skill of the third tab as not yet knowable, except 朝孔雀's family (32xx) and 4009, which show the study / upgrade condition panes.
The two secret arts join that exception. Works on the live MainLib.swf in place (keep a backup); run it once with --apply.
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
SCRIPT = 'com.mxw.uifl.controls.skill.SkillDetailPane'
OLD = 'if(int(param1.id / 100) == 32 || param1.id == 4009)'
NEW = 'if(int(param1.id / 100) == 32 || param1.id == 4009 || param1.id == 9533 || param1.id == 9534)'


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    relative = SCRIPT.replace('.', '/') + '.as'
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        ffdec('-selectclass', SCRIPT, '-export', 'script', work / 'src', SWF)
        source = work / 'src' / 'scripts' / relative
        text = source.read_text(encoding='utf-8')
        if text.count(OLD) != 1:
            raise ValueError('the condition is not there exactly once (already patched?)')
        source.write_text(text.replace(OLD, NEW), encoding='utf-8')
        result = work / 'out.swf'
        ffdec('-replace', SWF, result, SCRIPT, source)
        if apply:
            shutil.copyfile(result, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
