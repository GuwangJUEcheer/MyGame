"""Patch the current MainLib without replacing unrelated client modifications.

Requires JPEXS ffdec-cli.jar and Java. Export only the five affected scripts,
validate their original snippets, compile to a temporary SWF, then replace it.
"""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

from patch_money_drop_icons import patch_swf as validate_money_patch


HANDLER = 'com.mxw.game.world.handlers.'
EFFECT = 'com.mxw.skills.effects.'
CLASSES = (HANDLER + 'AttackHandler', HANDLER + 'MonsterHandler',
           EFFECT + 'MonsterAttackEffect', EFFECT + 'AbstractSkillEffect',
           EFFECT + 'CoupleSkillEffect')


def replace_once(source, old, new):
    if source.count(old) != 1:
        raise ValueError('Unexpected client source: ' + old[:100])
    return source.replace(old, new, 1)


def patch_source(name, source):
    if name == HANDLER + 'AttackHandler':
        if 'recordBossFight' in source:
            return source
        source = replace_once(source, '   import flash.utils.getTimer;',
                              '   import com.mxw.common.API;\n   import com.mxw.roles.Monster;\n   import flash.utils.getTimer;')
        source = replace_once(source, '      public var lastBossFightTime:int = 0;',
                              '      public var lastBossFightTime:int = 0;\n\n      private var fightingBosses:Object = {};')
        source = replace_once(source, '         this.lastBossFightTime = 0;',
                              '         this.lastBossFightTime = 0;\n         this.fightingBosses = {};')
        source = replace_once(source,
            '         var _loc1_:int = getTimer() - this.lastBossFightTime;\n         return int(30 - _loc1_ / 1000) || 1;',
            '         if(!this.isBossFighting())\n         {\n            return 0;\n         }\n         return Math.max(1,Math.ceil((30000 - getTimer() + this.lastBossFightTime) / 1000));')
        source = replace_once(source,
            '         var _loc1_:int = getTimer() - this.lastBossFightTime;\n         return _loc1_ < 30 * 1000 && this.lastBossFightTime != 0;',
            '''         var entry:Object = null;
         var key:String = null;
         var now:int = getTimer();
         this.lastBossFightTime = 0;
         for(key in this.fightingBosses)
         {
            entry = this.fightingBosses[key];
            if(entry.monster.isDie || API.monsterHandler.monsters[key] !== entry.monster || now - entry.time >= 30000)
            {
               delete this.fightingBosses[key];
            }
            else
            {
               this.lastBossFightTime = Math.max(this.lastBossFightTime,entry.time);
            }
         }
         return this.lastBossFightTime != 0;''')
        source = replace_once(source, '      public function addMobSkill(',
            '''      public function recordBossFight(monster:Monster) : void
      {
         if(monster == null || monster.isDie || API.monsterHandler.monsters[monster.objectId] !== monster)
         {
            return;
         }
         this.lastBossFightTime = getTimer();
         this.fightingBosses[monster.objectId] = {"monster":monster,"time":this.lastBossFightTime};
      }

      public function removeBossFight(monster:Monster) : void
      {
         var entry:Object = this.fightingBosses[monster.objectId];
         if(entry != null && entry.monster === monster)
         {
            delete this.fightingBosses[monster.objectId];
         }
      }

      public function addMobSkill(''')
    elif name == HANDLER + 'MonsterHandler':
        source = replace_once(source,
            'if(param2 != 0 && Boolean(_loc3_.mobInfo) && (_loc3_.mobInfo.boss == 1 || _loc3_.mobInfo.boss == 2))\n            {\n               API.attackHandler.clear();',
            'if(Boolean(_loc3_.mobInfo) && (_loc3_.mobInfo.boss == 1 || _loc3_.mobInfo.boss == 2))\n            {\n               API.attackHandler.removeBossFight(_loc3_);')
    else:
        monster = {EFFECT + 'MonsterAttackEffect': 'this.monster',
                   EFFECT + 'AbstractSkillEffect': 'monster',
                   EFFECT + 'CoupleSkillEffect': '_loc2_'}[name]
        source = replace_once(source, 'API.attackHandler.lastBossFightTime = getTimer();',
                              'API.attackHandler.recordBossFight(' + monster + ');')
        if name == EFFECT + 'MonsterAttackEffect':
            source = replace_once(source, '      public function applyDamage() : void\n      {',
                '''      public function applyDamage() : void
      {
         if(this.monster == null || this.monster.isDie || API.monsterHandler.monsters[this.monster.objectId] !== this.monster)
         {
            this.isAppliedDmg = true;
            return;
         }''')
    return source


def patch_client(path, java, ffdec, apply=False):
    with tempfile.TemporaryDirectory(prefix='boss-combat-client-') as temp:
        stage = Path(temp)
        command = [str(java), '-jar', str(ffdec)]
        subprocess.run(command + ['-selectclass', ','.join(CLASSES), '-export',
                                 'script', str(stage), str(path)], check=True)
        arguments = []
        patched = False
        for name in CLASSES:
            script = stage / 'scripts' / Path(*name.split('.')).with_suffix('.as')
            source = script.read_text(encoding='utf-8-sig')
            if name == CLASSES[0] and 'recordBossFight' in source:
                print('already patched')
                return
            result = patch_source(name, source)
            script.write_text(result, encoding='utf-8')
            arguments.extend((name, str(script)))
            patched |= result != source
        if not patched:
            raise ValueError('No client changes produced')
        output = stage / 'MainLib.swf'
        subprocess.run(command + ['-replace', str(path), str(output)] + arguments, check=True)
        if not output.exists() or output.stat().st_size < path.stat().st_size // 2:
            raise ValueError('Client compiler did not produce a complete SWF')
        verification = stage / 'verification'
        subprocess.run(command + ['-selectclass', ','.join(CLASSES), '-export',
                                 'script', str(verification), str(output)], check=True)
        for name in CLASSES:
            script = verification / 'scripts' / Path(*name.split('.')).with_suffix('.as')
            compiled = script.read_text(encoding='utf-8-sig')
            marker = 'removeBossFight' if name == HANDLER + 'MonsterHandler' else 'recordBossFight'
            if marker not in compiled:
                raise ValueError('Compiled client is missing ' + marker + ' in ' + name)
        if validate_money_patch(output.read_bytes()) != output.read_bytes():
            raise ValueError('The existing money icon patch was not preserved')
        if apply:
            backup = path.with_name('MainLib.before-boss-combat-lock.swf.bak')
            if not backup.exists():
                shutil.copy2(path, backup)
            temporary = path.with_suffix('.swf.tmp')
            shutil.copy2(output, temporary)
            temporary.replace(path)
        print('patched' if apply else 'patch compiled; use --apply to write')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--java', type=Path, required=True)
    parser.add_argument('--ffdec', type=Path, required=True)
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    client = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/asset/MainLib.swf'
    patch_client(client, args.java, args.ffdec, args.apply)
