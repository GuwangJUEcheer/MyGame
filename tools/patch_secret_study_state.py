"""The 奥义禁术 page (SkillPane3) learns when a book arrives and when the level changes.

SkillWindow.setStudyState (a book arrives) and refreshUpgradeState (a level-up) refresh panes 1, 2, 4 and 5 but never pane 3, because no skill of that page was ever learned
from a book. A cell of 昼虎 / 夜凯 therefore kept isCanStudy = false: the 学习 button stayed grey and the window did not jump to the skill. Pane 3 joins both loops.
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
SCRIPT = 'com.mxw.uifl.controls.skill.SkillWindow'
STUDY_ANCHOR = '''         if(this.skillPane4)
         {
            for each(_loc3_ in _loc2_.groups4)'''
STUDY_PANE3 = '''         if(this.skillPane3)
         {
            for each(_loc3_ in _loc2_.groups3)
            {
               if(!_loc3_.isStudied && Boolean(_loc3_.isCanStudy))
               {
                  this.skillPane3.setStudyState(_loc3_.id);
               }
            }
         }
'''
UPGRADE_ANCHOR = '''         if(this.skillPane4)
         {
            this.skillPane4.refreshUpgradeState();'''
UPGRADE_PANE3 = '''         if(this.skillPane3)
         {
            this.skillPane3.refreshUpgradeState();
         }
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
        for anchor in (STUDY_ANCHOR, UPGRADE_ANCHOR):
            if text.count(anchor) != 1:
                raise ValueError('anchor not found exactly once (already patched?)')
        text = text.replace(STUDY_ANCHOR, STUDY_PANE3 + STUDY_ANCHOR).replace(UPGRADE_ANCHOR, UPGRADE_PANE3 + UPGRADE_ANCHOR)
        source.write_bytes(text.encode('utf-8'))
        result = work / 'out.swf'
        ffdec('-replace', SWF, result, SCRIPT, source)
        if apply:
            shutil.copyfile(result, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
