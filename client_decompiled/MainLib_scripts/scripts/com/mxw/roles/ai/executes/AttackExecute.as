package com.mxw.roles.ai.executes
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.data.skill.MobForcedSkillInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.PlayerMonster;
   import com.mxw.roles.ai.utils.FrameManage;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.enums.MobAction;
   import com.mxw.roles.mobAttack.MobAttackTool;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.geom.Rectangle;
   
   public class AttackExecute
   {
      
      private static var _instance:AttackExecute;
      
      public function AttackExecute()
      {
         super();
      }
      
      public static function getInstance() : AttackExecute
      {
         if(_instance == null)
         {
            _instance = new AttackExecute();
         }
         return _instance;
      }
      
      public static function canAttack(param1:Character) : Boolean
      {
         var _loc2_:Boolean = true;
         return !param1.isDie && !param1.isDarkSight;
      }
      
      public function getTargetMobs(param1:Monster, param2:int, param3:int = -1) : Array
      {
         var _loc7_:Monster = null;
         var _loc4_:Rectangle = MobAttackTool.computeSkillHitRect(param1,param2,param3);
         var _loc5_:int = SkillDataTool.getSkillTarget(param2);
         var _loc6_:Array = [];
         if(_loc5_ == 2)
         {
            for each(_loc7_ in API.monsterHandler.monsters)
            {
               if(_loc7_.outerBodyRect.intersects(_loc4_))
               {
                  _loc6_.push(_loc7_.objectId);
               }
            }
         }
         else
         {
            _loc6_.push(param1.objectId);
         }
         return _loc6_;
      }
      
      public function resetSkill(param1:Monster) : void
      {
         var _loc5_:MobSkill = null;
         var _loc2_:Array = this.getAttacks(param1);
         var _loc3_:* = 1;
         while(_loc3_ < _loc2_.length)
         {
            if(param1.spawnInfo.attackedByMob && (_loc2_[_loc3_].skillInfo.id == Job0.summon || _loc2_[_loc3_].skillInfo.id == Job0.summonSelf))
            {
               _loc2_.splice(_loc3_,1);
               _loc3_--;
            }
            else
            {
               _loc2_[_loc3_]["skillRate"] += _loc2_[_loc3_ - 1]["skillRate"];
            }
            _loc3_++;
         }
         if(_loc2_.length < 1)
         {
            return;
         }
         var _loc4_:int = MathAD.rnd(0,_loc2_[_loc2_.length - 1]["skillRate"]);
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_]["skillRate"] >= _loc4_)
            {
               _loc5_ = _loc2_[_loc3_];
               break;
            }
            _loc3_++;
         }
         param1.curSkill = _loc5_;
         if(Job0.isSpeakSkill(_loc5_.skillInfo.id))
         {
            param1.speakWords(Job0.getSkillSpeak(_loc5_.skillInfo.id));
         }
      }
      
      public function applyForcedskillsPublicCD(param1:int, param2:Monster) : void
      {
         var _loc3_:MobForcedSkillInfo = null;
         var _loc4_:int = 0;
         for each(_loc3_ in param2.forcedSkills)
         {
            _loc4_ = _loc3_.id + -1 * 10000000;
            if(!param2.attackCDList[_loc4_] || param2.attackCDList[_loc4_]["totalTime"] - param2.attackCDList[_loc4_]["pastTime"] < param1)
            {
               param2.attackCDList[_loc4_] = {
                  "pastTime":0,
                  "totalTime":param1
               };
            }
         }
      }
      
      public function getZhaoHuanSkill(param1:Monster) : MobSkill
      {
         var _loc2_:Array = this.getAttacks(param1);
         var _loc3_:int = 1;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].skillInfo.id == Job0.summon || _loc2_[_loc3_].skillInfo.id == Job0.summonSelf)
            {
               return _loc2_[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
      
      public function getAttacks(param1:Monster) : Array
      {
         var _loc3_:String = null;
         var _loc4_:SkillInfo = null;
         var _loc6_:* = undefined;
         var _loc7_:MobForcedSkillInfo = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc2_:Array = new Array();
         if(param1.buff_loseMp)
         {
            _loc3_ = param1.mobInfo.commonAttack;
            if(!_loc3_)
            {
               _loc3_ = "attack1";
            }
            _loc4_ = new SkillInfo();
            _loc4_.skillLevel = 1;
            _loc4_.id = 0;
            _loc2_.push(new MobSkill(_loc3_,_loc4_,100,-1));
            return _loc2_;
         }
         if(param1.forcedSkills.length > 0)
         {
            _loc3_ = param1.mobInfo.commonAttack;
            if(!_loc3_)
            {
               _loc3_ = "attack1";
            }
            for each(_loc7_ in param1.forcedSkills)
            {
               _loc4_ = new SkillInfo();
               _loc4_.skillLevel = _loc7_.skillLevel;
               _loc4_.id = _loc7_.id;
               if(!(SkillDataTool.isSkillXinfa(_loc4_.id) && !Job0.isProbSkill(_loc4_.id)))
               {
                  if(!this.isCding(_loc4_.id,param1,-1))
                  {
                     _loc2_.push(new MobSkill(_loc3_,_loc4_,_loc7_.skillRate,-1));
                  }
               }
            }
         }
         var _loc5_:Object = MobAttackTool.getMobSkills(param1.mobId);
         for(_loc6_ in _loc5_)
         {
            _loc8_ = _loc5_[_loc6_];
            if(_loc8_)
            {
               _loc9_ = int(_loc8_["skill"]);
               if(_loc9_ != 0)
               {
                  _loc10_ = int(_loc8_["level"]);
                  _loc11_ = int(int(_loc8_["skillRate"]) || 50);
                  _loc3_ = _loc8_["stance"];
                  _loc4_ = new SkillInfo();
                  _loc4_.id = _loc9_;
                  _loc4_.skillLevel = _loc10_;
                  if(!(SkillDataTool.isSkillXinfa(_loc4_.id) && !Job0.isProbSkill(_loc4_.id)))
                  {
                     if(!(SkillDataTool.isLongCdSkill(_loc4_.id) && this.isCding(_loc4_.id,param1,_loc6_)))
                     {
                        _loc2_.push(new MobSkill(_loc3_,_loc4_,_loc11_,_loc6_));
                     }
                  }
               }
            }
         }
         return _loc2_;
      }
      
      public function canFireSkillTo(param1:Monster, param2:AbstractLifeObject) : Boolean
      {
         var _loc3_:MobSkill = param1.curSkill as MobSkill;
         Util.CE_Init();
         if(Boolean(_loc3_) && !this.isCding(_loc3_.skillInfo.id,param1,_loc3_.index))
         {
            Util.CE_Check();
            if(SkillDataTool.isSkillUseful(_loc3_.skillInfo.id))
            {
               return true;
            }
            Util.CE_Init();
            if(MobAttackTool.isInSkillRange(param1,param2,_loc3_.skillInfo.id,_loc3_.index))
            {
               return true;
            }
            Util.CE_Check();
         }
         Util.CE_Mark();
         return false;
      }
      
      private function isCding(param1:int, param2:Monster, param3:int) : Boolean
      {
         if(param2.attackCDList[param1 + param3 * 10000000])
         {
            Util.CE_Mark();
            return true;
         }
         Util.CE_Mark();
         return false;
      }
      
      public function ActionLogic(param1:Monster, param2:AbstractLifeObject) : Array
      {
         var _loc3_:Object = null;
         var _loc4_:int = param2.x <= param1.x ? Direction.LEFT : Direction.RIGHT;
         var _loc5_:MobSkill = param1.curSkill as MobSkill;
         var _loc6_:int = _loc5_.index;
         var _loc7_:int = param1 is PlayerMonster ? Action.stab1 : MobAction.ActionName.indexOf(_loc5_.actionName);
         _loc3_ = FrameManage.AddFrame_Attack(_loc7_,_loc5_.skillInfo,_loc4_,null,0,_loc6_);
         return [_loc3_];
      }
      
      public function updateAttackCD(param1:int, param2:Monster) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:Object = null;
         var _loc5_:Number = NaN;
         for(_loc3_ in param2.attackCDList)
         {
            _loc4_ = param2.attackCDList[_loc3_];
            _loc4_["pastTime"] = _loc4_["pastTime"] + param1;
            _loc5_ = Number(_loc4_["totalTime"]);
            _loc5_ = _loc5_ * (100 + param2.buff_reduceAtkSpeed) / 100;
            if(_loc4_["pastTime"] > _loc5_)
            {
               delete param2.attackCDList[_loc3_];
            }
         }
      }
      
      public function applyDATSkillsPublicCD(param1:int, param2:Monster) : void
      {
         var _loc4_:* = undefined;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc3_:Object = MobAttackTool.getMobSkills(param2.mobId);
         for(_loc4_ in _loc3_)
         {
            _loc5_ = _loc3_[_loc4_];
            if(_loc5_ != null)
            {
               _loc6_ = _loc5_["skill"] + _loc4_ * 10000000;
               if(!param2.attackCDList[_loc6_] || param2.attackCDList[_loc6_]["totalTime"] - param2.attackCDList[_loc6_]["pastTime"] < param1)
               {
                  param2.attackCDList[_loc6_] = {
                     "pastTime":0,
                     "totalTime":param1
                  };
               }
            }
         }
      }
      
      public function getTargetChars(param1:Monster, param2:int, param3:int = -1) : Array
      {
         var _loc7_:Character = null;
         var _loc4_:Rectangle = MobAttackTool.computeSkillHitRect(param1,param2,param3);
         var _loc5_:int = SkillDataTool.getSkillTarget(param2);
         var _loc6_:Array = [];
         if(_loc5_ == 2)
         {
            for each(_loc7_ in API.characterHandler.characters)
            {
               if(canAttack(_loc7_) && _loc7_.outerBodyRect.intersects(_loc4_))
               {
                  _loc6_.push(_loc7_.objectId);
               }
            }
         }
         _loc6_.push(API.dataCenter.playerId);
         return _loc6_;
      }
   }
}

import com.mxw.data.skill.SkillInfo;

class MobSkill
{
   
   public var actionName:String;
   
   public var index:int = 0;
   
   public var skillRate:int;
   
   public var skillInfo:SkillInfo;
   
   public function MobSkill(param1:String, param2:SkillInfo, param3:int, param4:int)
   {
      super();
      this.actionName = param1;
      this.skillInfo = param2;
      this.skillRate = param3;
      this.index = param4;
   }
}
