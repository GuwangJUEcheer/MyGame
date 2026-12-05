"""昼虎 and 夜凯 get their skill effect drawn again.

SkillEffectFactory.createSkillEffect gives a skill the client has no class for an effect class only when its id is in SkillPane5.EXTRA_IDS. Moving 昼虎 and 夜凯 to the 奥义禁术 page took
them out of that list (patch_secret_arts_page.py), so casting them created no effect at all. The test now also accepts SkillPane3.SECRET_IDS.
Works on the live MainLib.swf in place (keep a backup); run it once with --apply.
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
SCRIPT = 'com.mxw.skills.effects.SkillEffectFactory'
OLD = 'if(SkillPane5.EXTRA_IDS.indexOf(_loc2_) != -1)'
NEW = 'if(SkillPane5.EXTRA_IDS.indexOf(_loc2_) != -1 || SkillPane3.SECRET_IDS.indexOf(_loc2_) != -1)'
IMPORT_OLD = '   import com.mxw.uifl.controls.skill.SkillPane5;\n'
IMPORT_NEW = IMPORT_OLD + '   import com.mxw.uifl.controls.skill.SkillPane3;\n'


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
        if text.count(OLD) != 1 or text.count(IMPORT_OLD) != 1:
            raise ValueError('anchors not found exactly once (already patched?)')
        source.write_bytes(text.replace(OLD, NEW).replace(IMPORT_OLD, IMPORT_NEW).encode('utf-8'))
        result = work / 'out.swf'
        ffdec('-replace', SWF, result, SCRIPT, source)
        if apply:
            shutil.copyfile(result, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
