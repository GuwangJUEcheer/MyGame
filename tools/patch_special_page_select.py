"""The 特别忍术 page (SkillPane5) pages its skills eight at a time, but picking a skill from a tip ("可学习" or "可升级") only looked at the cells of the page on show.

A skill on page 2 or later was therefore never selected: the window opened on the first page and nothing was highlighted. SkillPane5 now turns to the page that holds the
skill before selecting it (for a learnable skill the book id says which one), and marks a skill of any page as learnable when its book arrives.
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
SCRIPT = 'com.mxw.uifl.controls.skill.SkillPane5'
ANCHOR = '''      override public function updateSingleData(param1:Object) : void'''
ADDED = '''      override public function selectCanStudySkill(param1:int) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.allData.length)
         {
            if(!this.allData[_loc2_].isStudied && Boolean(this.allData[_loc2_].isCanStudy) && (param1 == -1 || this.allData[_loc2_].studyReqSkillId == param1))
            {
               this.turnToPage(int(_loc2_ / PAGE_SIZE));
               break;
            }
            _loc2_++;
         }
         return super.selectCanStudySkill(param1);
      }
      
      override public function selectCanUpgradeSkill(param1:int) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.allData.length)
         {
            if(this.allData[_loc2_].id == param1)
            {
               this.turnToPage(int(_loc2_ / PAGE_SIZE));
               break;
            }
            _loc2_++;
         }
         return super.selectCanUpgradeSkill(param1);
      }
      
      override public function setStudyState(param1:int) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.allData.length)
         {
            if(this.allData[_loc2_].id == param1)
            {
               this.allData[_loc2_].isCanStudy = true;
               break;
            }
            _loc2_++;
         }
         super.setStudyState(param1);
      }
      
      private function turnToPage(param1:int) : void
      {
         if(param1 != this.page)
         {
            this.page = param1;
            this.showPage(false);
         }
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
        if text.count(ANCHOR) != 1 or 'turnToPage' in text:
            raise ValueError('anchor not found exactly once (already patched?)')
        source.write_bytes(text.replace(ANCHOR, ADDED + ANCHOR).encode('utf-8'))
        result = work / 'out.swf'
        ffdec('-replace', SWF, result, SCRIPT, source)
        if apply:
            shutil.copyfile(result, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
