"""昼虎 (9533) and 夜凯 (9534) move from the 特别忍术 page to the 奥义禁术 page of the 忍术 window, under 朝孔雀 and chained to it by arrows.

The page (SkillPane3) is a Flash symbol with thirteen cells placed on its timeline, its first column (3201 3202 朝孔雀) ending 72 px above the bottom edge. The patch

  SkillPane3   lifts that column up by one cell step so two more fit under it, creates cell13 / cell14 and arrow13 / arrow14 in the same style (the arrow is made from the
               class of arrow2), appends them to `cells` / `arrows`, and declares SECRET_IDS = [9533, 9534]
  DataCenter   getSkillIdsForJob page 2 appends SkillPane3.SECRET_IDS (so the page's data holds them)
  SkillPane5   EXTRA_IDS loses 9533 and 9534

The current MainLib.swf is kept once as MainLib.before-secret-page.swf.bak. Run with --apply to write (it works on the live file; run it only once).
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
PACKAGE = 'com.mxw.uifl.controls.skill.'
PANE3, PANE5, DATA = PACKAGE + 'SkillPane3', PACKAGE + 'SkillPane5', 'com.mxw.game.client.DataCenter'
STEP = 72                                   # one row of the page: a cell (46) and the arrow gap

NEW_MEMBERS = '''      public static const SECRET_IDS:Array = [9533,9534];
      
      public var cell13:SkillCell;
      
      public var cell14:SkillCell;
      
      public var arrow13:Sprite;
      
      public var arrow14:Sprite;
'''
LIFT_AND_ADD = '''         this.cell0.y -= %(step)d;
         this.cell1.y -= %(step)d;
         this.cell2.y -= %(step)d;
         this.arrow1.y -= %(step)d;
         this.arrow2.y -= %(step)d;
         this.cell13 = this.makeCell(this.cell2,1);
         this.cell14 = this.makeCell(this.cell2,2);
         this.arrow13 = this.makeArrow(this.cell13,1);
         this.arrow14 = this.makeArrow(this.cell14,2);
''' % {'step': STEP}
HELPERS = '''      private function makeCell(param1:SkillCell, param2:int) : SkillCell
      {
         var _loc3_:SkillCell = new SkillCellF();
         _loc3_.x = param1.x;
         _loc3_.y = param1.y + %(step)d * param2;
         addChild(_loc3_);
         return _loc3_;
      }
      
      private function makeArrow(param1:SkillCell, param2:int) : Sprite
      {
         var _loc3_:Class = getDefinitionByName(getQualifiedClassName(this.arrow2)) as Class;
         var _loc4_:Sprite = new _loc3_();
         _loc4_.x = this.arrow2.x;
         _loc4_.y = this.arrow2.y + (param1.y - this.cell2.y);
         _loc4_.mouseEnabled = false;
         addChild(_loc4_);
         return _loc4_;
      }
      
''' % {'step': STEP}


def replace_once(source: str, old: str, new: str) -> str:
    if source.count(old) != 1:
        raise ValueError(f'expected one occurrence of {old!r}, found {source.count(old)}')
    return source.replace(old, new)


def pane3(source: str) -> str:
    source = replace_once(source, '   import flash.display.Sprite;\n', '   import flash.display.Sprite;\n   import flash.utils.getDefinitionByName;\n   import flash.utils.getQualifiedClassName;\n')
    source = replace_once(source, '      public var cell12:SkillCell;\n', '      public var cell12:SkillCell;\n      \n' + NEW_MEMBERS)
    source = replace_once(source, '         cells = [this.cell0,', LIFT_AND_ADD + '         cells = [this.cell0,')
    source = replace_once(source, 'this.cell11,this.cell12];', 'this.cell11,this.cell12,this.cell13,this.cell14];')
    source = replace_once(source, 'this.arrow11,this.arrow12];', 'this.arrow11,this.arrow12,this.arrow13,this.arrow14];')
    return replace_once(source, '      private function onItemMove(', HELPERS + '      private function onItemMove(')


def data_center(source: str) -> str:
    source = replace_once(source, '               _loc3_.push(Job0.feint13);\n', '               _loc3_.push(Job0.feint13);\n               _loc3_ = _loc3_.concat(SkillPane3.SECRET_IDS);\n')
    if 'import com.mxw.uifl.controls.skill.SkillPane3;' not in source:
        source = replace_once(source, 'import com.mxw.uifl.controls.skill.SkillPane5;', 'import com.mxw.uifl.controls.skill.SkillPane3;\n   import com.mxw.uifl.controls.skill.SkillPane5;')
    return source


def pane5(source: str) -> str:
    return replace_once(source, ',9533,9534];', '];')


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-secret-page.swf.bak')
    if apply and not backup.exists():
        shutil.copyfile(SWF, backup)
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        current = work / 'in.swf'
        shutil.copyfile(SWF, current)
        for number, (script, edit) in enumerate(((PANE3, pane3), (DATA, data_center), (PANE5, pane5))):
            exported = work / f'export{number}'
            ffdec('-selectclass', script, '-export', 'script', exported, current)
            path = exported / 'scripts' / (script.replace('.', '/') + '.as')
            edited = work / f'edit{number}.as'
            edited.write_text(edit(path.read_text(encoding='utf-8')), encoding='utf-8')
            result = work / f'step{number}.swf'
            ffdec('-replace', current, result, script, edited)
            current = result
        for script, needle in ((PANE3, 'arrow14'), (DATA, 'SkillPane3.SECRET_IDS'), (PANE5, 'EXTRA_IDS')):
            ffdec('-selectclass', script, '-export', 'script', work / 'check', current)
            checked = (work / 'check' / 'scripts' / (script.replace('.', '/') + '.as')).read_text(encoding='utf-8')
            if needle not in checked:
                raise ValueError(f'{needle} is missing from {script}')
        if '9533' in checked:
            raise ValueError('SkillPane5 still lists 9533')
        if apply:
            shutil.copyfile(current, SWF)
    print('patched' if apply else 'validated')


if __name__ == '__main__':
    main()
