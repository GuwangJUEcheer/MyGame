"""The 忍术 window lists the ninjutsu this server added (shield, status and elemental jutsu), with the 学习 and 升级 buttons, and the client draws their effects.

The client's skill window lists only the skills its own code names, page by page (DataCenter.getSkillIdsForJob), so a jutsu the server added had no cell and no
button. This patch recompiles four client classes with FFDec's ActionScript importer, from the decompiled sources:

  DataCenter.getSkillIdsForJob   the 特别忍术 page (case 4) also asks for SkillPane5.EXTRA_IDS
  SkillEffectFactory             a skill the client does not know (the added jutsu) got no effect class at all, so its effect was never drawn: the shields
                                 get the buff effect, the rest the close attack effect (the picture at the caster, the damage on the targets)
  AbstractCloseAttackEffect      draws the elemental jutsu (9503 up) at half size
  SkillPane5                     holds as many cells as it is given: eight at a time, with 上一页 / 下一页 and "page/pages" underneath

EXTRA_IDS are the skills of GameData that have a skill book, an id from 9000 up, and no cell in the client (the five 特别忍术 of the original page keep their cells).
Run with --apply to update asset/MainLib.swf (the original is kept once as .before-new-jutsu-window.swf.bak and every run starts from it).
"""
from pathlib import Path
import argparse
import re
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fake_flash_server as server

ROOT = Path(__file__).resolve().parents[1]
JAVA = Path('C:/Program Files/JetBrains/WebStorm 2025.1.3/jbr/bin/java.exe')
FFDEC = ROOT / 'tools/ffdec/ffdec-cli.jar'
SOURCES = ROOT / 'client_decompiled/MainLib_scripts/scripts'
ASSET_DIR = ROOT / 'www/act_web_nya_208_isolated/asset'
SKILL_PANE = 'com/mxw/uifl/controls/skill/SkillPane5.as'
DATA_CENTER = 'com/mxw/game/client/DataCenter.as'
EFFECT_FACTORY = 'com/mxw/skills/effects/SkillEffectFactory.as'
CLOSE_ATTACK = 'com/mxw/skills/effects/AbstractCloseAttackEffect.as'
FIRST_ELEMENTAL = 9_503
ELEMENTAL_EFFECT_SCALE = 0.5               # the elemental jutsu art is up to 1300 pixels across, twenty times a character
LAST_SHIELD = 9_305                         # the shields (9301-9305) are buffs on the caster
ALREADY_LISTED = range(9029, 9034)         # the five 特别忍术 the page always had
AUTOMATIC = (9034,)                         # 解除分身之术 is learned by itself


def extra_skill_ids() -> list[int]:
    catalog = server.GAME_DATA_CATALOG
    ids = []
    for skill_id in sorted(catalog.skill_names):
        definition = catalog.get_skill_definition(skill_id)
        if definition is not None and definition.book_item_id > 0 and 9_000 <= skill_id < 10_000 and skill_id not in ALREADY_LISTED and skill_id not in AUTOMATIC:
            ids.append(skill_id)
    return ids


def replace_once(text: str, old: str, new: str) -> str:
    if text.count(old) != 1:
        raise ValueError(f'expected exactly one {old[:60]!r}, found {text.count(old)}')
    return text.replace(old, new)


PAGER_FIELDS = '''      private static const PAGE_SIZE:int = 8;
      
      public static const EXTRA_IDS:Array = [%s];
      
      private var allData:Array = [];
      
      private var page:int = 0;
      
      private var prevButton:MButton3;
      
      private var nextButton:MButton3;
      
      private var pageText:TextField;
      
'''

PAGER_METHODS = '''      private function pageCount() : int
      {
         return Math.max(1,Math.ceil(this.allData.length / PAGE_SIZE));
      }
      
      private function createPager() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:TextFormat = null;
         for each(var _loc4_:SkillCell in cells)
         {
            _loc1_ = Math.max(_loc1_,_loc4_.y + _loc4_.height);
         }
         _loc2_ = _loc1_ + 14;
         this.prevButton = new MButtonF();
         this.prevButton.text = "上一页";
         this.prevButton.width = 64;
         this.prevButton.x = 19;
         this.prevButton.y = _loc2_;
         this.prevButton.addEventListener(MouseEvent.CLICK,this.onPrevPage);
         addChild(this.prevButton);
         this.nextButton = new MButtonF();
         this.nextButton.text = "下一页";
         this.nextButton.width = 64;
         this.nextButton.x = 147;
         this.nextButton.y = _loc2_;
         this.nextButton.addEventListener(MouseEvent.CLICK,this.onNextPage);
         addChild(this.nextButton);
         this.pageText = new TextField();
         this.pageText.selectable = false;
         this.pageText.mouseEnabled = false;
         this.pageText.width = 56;
         this.pageText.height = 20;
         this.pageText.x = 88;
         this.pageText.y = _loc2_ + 3;
         _loc3_ = new TextFormat();
         _loc3_.size = 12;
         _loc3_.color = 16777215;
         _loc3_.align = TextFormatAlign.CENTER;
         this.pageText.defaultTextFormat = _loc3_;
         addChild(this.pageText);
      }
      
      private function updatePager() : void
      {
         var _loc1_:Boolean = this.pageCount() > 1;
         this.prevButton.visible = this.nextButton.visible = this.pageText.visible = _loc1_;
         this.prevButton.enabled = this.page > 0;
         this.nextButton.enabled = this.page < this.pageCount() - 1;
         this.pageText.text = this.page + 1 + "/" + this.pageCount();
      }
      
      private function onPrevPage(param1:MouseEvent) : void
      {
         if(this.page > 0)
         {
            --this.page;
            this.showPage(true);
         }
      }
      
      private function onNextPage(param1:MouseEvent) : void
      {
         if(this.page < this.pageCount() - 1)
         {
            ++this.page;
            this.showPage(true);
         }
      }
      
      private function showPage(param1:Boolean) : void
      {
         var _loc2_:Array = this.allData.slice(this.page * PAGE_SIZE,(this.page + 1) * PAGE_SIZE);
         var _loc3_:int = 0;
         cellDic = new Dictionary();
         arrowDic = new Dictionary();
         while(_loc3_ < cells.length)
         {
            cells[_loc3_].visible = _loc3_ < _loc2_.length;
            _loc3_++;
         }
         super.setData(_loc2_,param1);
         this.arrow2.visible = this.arrow4.visible = this.page == 0;
         this.updatePager();
         setIcon();
         refreshUpgradeState();
      }
      
      override public function setData(param1:Array, param2:Boolean) : void
      {
         this.allData = param1;
         this.page = Math.max(0,Math.min(this.page,this.pageCount() - 1));
         this.showPage(param2);
      }
      
      override public function updateSingleData(param1:Object) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.allData.length)
         {
            if(this.allData[_loc2_].id == param1.id)
            {
               this.allData[_loc2_] = param1;
               break;
            }
            _loc2_++;
         }
         super.updateSingleData(param1);
      }
      
'''


def modified_skill_pane() -> str:
    text = (SOURCES / SKILL_PANE).read_text(encoding='utf-8')
    text = replace_once(text, '   import flash.display.Sprite;\n', '''   import com.mxw.uifl.base.controls.MButton3;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Dictionary;
''')
    text = replace_once(text, '      private static const CELL_START_X:int = 19;\n', PAGER_FIELDS % ','.join(str(i) for i in extra_skill_ids()) + '      private static const CELL_START_X:int = 19;\n')
    text = replace_once(text, '''         this.arrow4.filters = Style.getDisableFilter();
''', '''         this.arrow4.filters = Style.getDisableFilter();
         this.createPager();
''')
    return replace_once(text, '      private function createBackground() : void\n', PAGER_METHODS + '      private function createBackground() : void\n')


def modified_data_center() -> str:
    text = (SOURCES / DATA_CENTER).read_text(encoding='utf-8')
    text = replace_once(text, '   import com.mxw.common.data.skills.Job0;\n', '   import com.mxw.common.data.skills.Job0;\n   import com.mxw.uifl.controls.skill.SkillPane5;\n')
    return replace_once(text, '               _loc3_.push(Job0.SpecialSkill5);\n', '               _loc3_.push(Job0.SpecialSkill5);\n               _loc3_ = _loc3_.concat(SkillPane5.EXTRA_IDS);\n')


EFFECT_DEFAULT = '''               break;
            default:
               if(SkillPane5.EXTRA_IDS.indexOf(_loc2_) != -1)
               {
                  _loc3_ = InstanceManager.createInstance(_loc2_ <= %d ? BuffSkillEffect : AbstractCloseAttackEffect,[param1]);
               }
'''


def modified_effect_factory() -> str:
    text = (SOURCES / EFFECT_FACTORY).read_text(encoding='utf-8')
    text = replace_once(text, '   import com.mxw.common.data.skills.Job0;\n', '   import com.mxw.common.data.skills.Job0;\n   import com.mxw.uifl.controls.skill.SkillPane5;\n')
    last_case = '''            case Job0.feint13:
               _loc3_ = InstanceManager.createInstance(BuffSkillEffect,[param1]);
'''
    return replace_once(text, last_case, last_case + EFFECT_DEFAULT % LAST_SHIELD)


SHRINK_ELEMENTAL = """            if(skillId >= %d && SkillPane5.EXTRA_IDS.indexOf(skillId) != -1)
            {
               effect.scaleX *= %s;
               effect.scaleY = %s;
            }
"""


def modified_close_attack() -> str:
    text = (SOURCES / CLOSE_ATTACK).read_text(encoding='utf-8')
    text = replace_once(text, '   import com.mxw.common.data.skills.Job0;\n', '   import com.mxw.common.data.skills.Job0;\n   import com.mxw.uifl.controls.skill.SkillPane5;\n')
    show = '            if(!isHideEffect)\n            {\n               _movie.addChild(effect);\n'
    shrink = SHRINK_ELEMENTAL % (FIRST_ELEMENTAL, ELEMENTAL_EFFECT_SCALE, ELEMENTAL_EFFECT_SCALE)
    return replace_once(text, show, shrink + show)


def import_scripts(original: bytes) -> bytes:
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        for relative, text in ((SKILL_PANE, modified_skill_pane()), (DATA_CENTER, modified_data_center()), (EFFECT_FACTORY, modified_effect_factory()), (CLOSE_ATTACK, modified_close_attack())):
            target = work / 'scripts' / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(text, encoding='utf-8')
        source, result = work / 'in.swf', work / 'out.swf'
        source.write_bytes(original)
        done = subprocess.run([str(JAVA), '-jar', str(FFDEC), '-importScript', str(source), str(result), str(work / 'scripts')], capture_output=True, text=True)
        if not result.exists() or re.search(r'(?i)error|exception', done.stdout + done.stderr):
            raise ValueError('FFDec could not compile the classes:\n' + (done.stdout + done.stderr)[-1500:])
        return result.read_bytes()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    path = ASSET_DIR / 'MainLib.swf'
    backup = path.with_name(path.stem + '.before-new-jutsu-window.swf.bak')
    original = backup.read_bytes() if backup.exists() else path.read_bytes()
    result = import_scripts(original)
    print('extra skills', len(extra_skill_ids()), 'swf bytes', len(result))
    if not apply:
        print('compiled; use --apply to write')
        return
    if not backup.exists():
        backup.write_bytes(original)
    path.write_bytes(result)
    print('applied')


if __name__ == '__main__':
    main()
