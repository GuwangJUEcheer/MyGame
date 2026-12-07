"""The 忍术 window's 特别忍术 page lists 昼虎 (9533) and 夜凯 (9534) (they have no book, which the earlier listing of the added jutsu asked for).

SkillPane5.EXTRA_IDS is the list of the added jutsu the page shows; the two ids are appended to the live class (decompiled, edited, imported again with FFDec).
The state before this patch is kept once as MainLib.before-secret-arts.swf.bak and every run starts from it. Run with --apply to write.
"""
from pathlib import Path
import argparse
import re
import shutil
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import patch_byakugan_client as byakugan  # noqa: E402
from patch_byakugan_client import SWF, ffdec  # noqa: E402

byakugan.FFDEC = Path(__file__).resolve().parent / 'ffdec' / 'ffdec-cli.jar'
SCRIPT = 'com.mxw.uifl.controls.skill.SkillPane5'
NEW_IDS = (9533, 9534)


def with_new_ids(source: str) -> str:
    match = re.search(r'(EXTRA_IDS:Array = \[)([\d,]+)(\];)', source)
    if match is None:
        raise ValueError('EXTRA_IDS not found')
    ids = [int(value) for value in match.group(2).split(',')]
    wanted = ids + [value for value in NEW_IDS if value not in ids]
    return source[:match.start(2)] + ','.join(map(str, wanted)) + source[match.end(2):]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-secret-arts.swf.bak')
    if apply and not backup.exists():
        shutil.copyfile(SWF, backup)
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        source = work / 'in.swf'
        shutil.copyfile(backup if backup.exists() else SWF, source)
        ffdec('-selectclass', SCRIPT, '-export', 'script', work / 'out', source)
        exported = work / 'out' / 'scripts' / (SCRIPT.replace('.', '/') + '.as')
        edited = work / 'SkillPane5.as'
        edited.write_text(with_new_ids(exported.read_text(encoding='utf-8')), encoding='utf-8')
        result = work / 'result.swf'
        ffdec('-replace', source, result, SCRIPT, edited)
        ffdec('-selectclass', SCRIPT, '-export', 'script', work / 'check', result)
        checked = (work / 'check' / 'scripts' / (SCRIPT.replace('.', '/') + '.as')).read_text(encoding='utf-8')
        if '9533,9534' not in checked:
            raise ValueError('the new ids are not in the result')
        if apply:
            shutil.copyfile(result, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
