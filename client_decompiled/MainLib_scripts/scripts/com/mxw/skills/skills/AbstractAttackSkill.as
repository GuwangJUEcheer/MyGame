package com.mxw.skills.skills
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ImgType;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.MobDamage;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.TakePlayerDamageInfo;
   import com.mxw.data.enums.CocoBuffStatType;
   import com.mxw.data.utils.MobDamageItem;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.Monster;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.roles.numericalValue.FightValue;
   import flash.display.Graphics;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   
   public class AbstractAttackSkill extends AbstractSkill
   {
      
      private static var i:int = 0;
      
      public function AbstractAttackSkill(param1:int)
      {
         super(param1);
         this.setStances();
         if(param1 == Job0.autoBuff1 || param1 == Job0.autoBuff2)
         {
            exeMovementActions.push(MovementAction.SIT0);
            exeMovementActions.push(MovementAction.SIT1);
            stances = [0];
         }
      }
      
      public static function sendBeBuffMsg(param1:int, param2:int, param3:int) : void
      {
         if(param1 == Job0.deDarkSight)
         {
            if(API.dataCenter.isInTroop(param3))
            {
               return;
            }
         }
         if(param1 == Job0.Debuff2 || param1 == Job0.Debuff3 || param1 == Job0.Debuff4 || param1 == Job0.ProbAttack2 || param1 == Job0.ProbAttack3)
         {
            if(Boolean(API.skillHandler.hasBuff(CocoBuffStatType.LOSE_MP)) || Boolean(API.skillHandler.hasBuff(CocoBuffStatType.TIAN_ZHAO)) || Boolean(API.skillHandler.hasBuff(CocoBuffStatType.YUE_DU)) || Boolean(API.skillHandler.hasBuff(CocoBuffStatType.LOSE_EQ_ATK)) || Boolean(API.skillHandler.hasBuff(CocoBuffStatType.LOSE_EQ_DEF)) || Boolean(API.skillHandler.hasBuff(CocoBuffStatType.STUN)) || Boolean(API.skillHandler.hasBuff(CocoBuffStatType.POISON)))
            {
               return;
            }
            if(!API.skillHandler.canBeAttack(API.characterHandler.getCharacter(param3)))
            {
               return;
            }
         }
         var _loc4_:TakePlayerDamageInfo = new TakePlayerDamageInfo();
         _loc4_.attackerId = param3;
         _loc4_.direction = 0;
         _loc4_.skillid = param1;
         _loc4_.skilllevel = param2;
         API.client.requestTakePlayerDamage(_loc4_);
      }
      
      public static function checkAndTakePlayerDamage(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:AbstractLifeObject = null, param8:int = 0, param9:Object = null) : void
      {
         var _loc12_:Rectangle = null;
         var _loc13_:Rectangle = null;
         var _loc14_:TakePlayerDamageInfo = null;
         var _loc15_:int = 0;
         var _loc10_:Character = API.characterHandler.getCharacter(param1);
         var _loc11_:Boolean = false;
         if(Boolean(param7) && param7.objectId == API.player.objectId && Boolean(_loc10_))
         {
            _loc11_ = true;
         }
         else if(Boolean(_loc10_) && Boolean(API.skillHandler.canBeAttack(_loc10_)))
         {
            _loc12_ = getSkillHitRect(param4,param9,param6);
            _loc13_ = API.player.outerBodyRect;
            if(_loc12_.intersects(_loc13_))
            {
               _loc11_ = true;
            }
         }
         if(_loc11_)
         {
            _loc14_ = new TakePlayerDamageInfo();
            if(param7 == API.player)
            {
               _loc15_ = int(API.dataCenter.stats.level);
            }
            else
            {
               _loc15_ = _loc10_.charinfo.level;
            }
            _loc14_.attackerId = param1;
            _loc14_.direction = param6;
            _loc14_.skillid = param4;
            _loc14_.skilllevel = param5;
            API.client.requestTakePlayerDamage(_loc14_);
         }
      }
      
      public static function drawRect(param1:Rectangle, param2:uint, param3:int = 0) : void
      {
         var _loc6_:int = int(i + 1);
         i = _loc6_;
         var _loc4_:Graphics = API.map.effectsLayer.graphics;
         if(i > param3)
         {
            _loc4_.clear();
            i = 0;
         }
         _loc4_.beginFill(param2);
         _loc4_.drawRect(param1.x,param1.y,param1.width,param1.height);
      }
      
      public static function createDamageFlagMsg(param1:int, param2:int, param3:int, param4:Object, param5:int = 0, param6:AbstractLifeObject = null) : FlagDamageInfo
      {
         var _loc13_:Flag = null;
         var _loc7_:int = int(API.dataCenter.getSkillLevel(param1));
         var _loc8_:Rectangle = getSkillHitRect(param1,param4,param3);
         var _loc9_:Dictionary = API.flagHandler.flags;
         var _loc10_:Flag = null;
         if(param6 == null)
         {
            for each(_loc13_ in _loc9_)
            {
               if(_loc13_.info.map_id == API.map.data.id)
               {
                  _loc10_ = _loc13_;
                  break;
               }
            }
         }
         else
         {
            _loc10_ = param6 as Flag;
         }
         if(_loc10_ == null || !API.skillHandler.canAttack(_loc10_))
         {
            return null;
         }
         var _loc11_:Rectangle = _loc10_.outerBodyRect;
         if(_loc11_ == null || !_loc8_.intersects(_loc11_))
         {
            return null;
         }
         var _loc12_:FlagDamageInfo = new FlagDamageInfo();
         _loc12_.flagOid = _loc10_.objectId;
         _loc12_.skillId = param1;
         _loc12_.skillLevel = _loc7_;
         _loc12_.charId = param2;
         _loc12_.stance = param5;
         _loc12_.direction = param3;
         _loc12_.skillPos_x = param4.x;
         _loc12_.skillPos_y = param4.y;
         API.targetHandler.petTarget = _loc10_;
         return _loc12_;
      }
      
      public static function triggerLunhuiyan3() : void
      {
         var _loc1_:int = Job0.LunHuiYan3;
         if(API.dataCenter.getSkillLevel(_loc1_) < 1)
         {
            return;
         }
         var _loc2_:int = SkillDataTool.getSkillRate(_loc1_,1);
         if(_loc2_ < MathAD.rnd(0,100))
         {
            return;
         }
         var _loc3_:TakePlayerDamageInfo = new TakePlayerDamageInfo();
         _loc3_.attackerId = API.player.objectId;
         _loc3_.direction = 0;
         _loc3_.skillid = _loc1_;
         _loc3_.skilllevel = 1;
         API.client.requestTakePlayerDamage(_loc3_);
      }
      
      public static function createSkillMsg(param1:int, param2:int, param3:int, param4:Object, param5:int, param6:AbstractLifeObject = null, param7:Boolean = false) : PlayerAttackInfo
      {
         var _loc8_:Array = null;
         var _loc11_:* = undefined;
         var _loc12_:Boolean = false;
         var _loc15_:Rectangle = null;
         var _loc16_:Character = null;
         var _loc17_:Monster = null;
         var _loc18_:Flag = null;
         var _loc19_:int = 0;
         var _loc20_:int = 0;
         var _loc21_:int = 0;
         var _loc22_:Object = null;
         var _loc23_:Object = null;
         var _loc24_:int = 0;
         var _loc25_:int = 0;
         var _loc26_:int = 0;
         var _loc27_:int = 0;
         var _loc28_:Rectangle = null;
         var _loc29_:* = undefined;
         _loc8_ = [];
         var _loc9_:Array = [];
         var _loc10_:PlayerAttackInfo = new PlayerAttackInfo();
         _loc10_.charId = param2;
         _loc10_.direction = param3;
         _loc10_.skillId = param1;
         _loc10_.skillLevel = API.dataCenter.getSkillLevel(param1);
         _loc10_.stance = param5;
         _loc10_.skillPos_x = param4.x;
         _loc10_.skillPos_y = param4.y;
         _loc10_.mobs = _loc8_;
         _loc10_.players = _loc9_;
         _loc10_.tag = 0;
         if(param6 is Monster)
         {
            _loc8_.push(param6.objectId);
         }
         else if(param6 is Flag)
         {
            _loc10_.tag = param6.objectId;
            _loc8_.push(param6.objectId);
         }
         else if(param6 is Character)
         {
            _loc9_.push(param6.objectId);
         }
         else if(!param7)
         {
            _loc15_ = getSkillHitRect(param1,param4,param3);
            if(SkillDataTool.isSkillUseful(param1))
            {
               _loc9_.push(API.player.objectId);
            }
            else
            {
               for each(_loc17_ in API.monsterHandler.monsters)
               {
                  if(Boolean(_loc17_) && Boolean(_loc17_.outerBodyRect) && _loc17_.outerBodyRect.intersects(_loc15_))
                  {
                     if(API.skillHandler.canAttack(_loc17_))
                     {
                        _loc8_.push(_loc17_.objectId);
                     }
                  }
               }
               _loc18_ = API.flagHandler.getCrtFlag();
               if(_loc18_ != null && _loc18_.outerBodyRect.intersects(_loc15_) && Boolean(API.skillHandler.canAttack(_loc18_)))
               {
                  _loc8_.push(_loc18_.objectId);
               }
            }
            for each(_loc16_ in API.characterHandler.characters)
            {
               if(Boolean(_loc16_) && Boolean(_loc16_.outerBodyRect) && _loc16_.outerBodyRect.intersects(_loc15_))
               {
                  if(API.skillHandler.canAttack(_loc16_,false))
                  {
                     if(param1 == Job0.deDarkSight)
                     {
                        _loc9_.push(_loc16_.objectId);
                     }
                  }
                  else
                  {
                     switch(param1)
                     {
                        case Job0.HEAL2:
                        case Job0.AddAttack:
                        case Job0.AddDefence:
                           _loc9_.push(_loc16_.objectId);
                     }
                  }
               }
            }
         }
         _loc11_ = API.ui.content.getJingmaiSource();
         _loc12_ = Boolean(_loc11_.isOpenShouLiJian);
         if(_loc12_)
         {
            _loc19_ = SkillDataTool.getSkillDebuffType(param1);
            if(_loc19_ != SkillDataTool.DEBUFF_TYPE_DAMAGE && _loc19_ != SkillDataTool.DEBUFF_TYPE_DAMAGE_DEBUFF)
            {
               _loc12_ = false;
            }
         }
         if(_loc12_)
         {
            _loc20_ = int(_loc11_.shouLiJianStage);
            _loc21_ = int(_loc11_.shouLiJianLevel);
            if(_loc21_ != 0)
            {
               _loc22_ = ImgUtil.getImg(ImgType.Etc,"AnQi");
               _loc23_ = ObjectAccessor.getFromObject(_loc22_,["stage" + _loc20_,"levels"]);
               _loc24_ = ObjectAccessor.getFromObject(_loc23_,[_loc21_,"atk_rate"]);
               _loc24_ += API.skillHandler.addedSLJRate;
               if(_loc24_ < MathAD.rnd(0,100))
               {
                  _loc12_ = false;
               }
            }
         }
         var _loc13_:Array = [];
         var _loc14_:Array = [];
         if(_loc12_)
         {
            _loc25_ = 0;
            _loc26_ = ObjectAccessor.getFromObject(_loc22_,["stage" + _loc20_,"attack","target"]);
            _loc27_ = ObjectAccessor.getFromObject(_loc22_,["stage" + _loc20_,"attack","range"]);
            _loc28_ = new Rectangle(-_loc27_,-_loc27_,_loc27_ * 2,_loc27_);
            _loc29_ = API.player;
            _loc28_.offset(_loc29_.x,_loc29_.y);
            for each(_loc16_ in API.characterHandler.characters)
            {
               if(Boolean(_loc16_) && Boolean(_loc16_.outerBodyRect) && _loc16_.outerBodyRect.intersects(_loc28_))
               {
                  if(API.skillHandler.canAttack(_loc16_))
                  {
                     if(_loc25_ >= _loc26_)
                     {
                        break;
                     }
                     _loc25_++;
                     _loc14_.push(_loc16_.objectId);
                  }
               }
            }
            _loc18_ = API.flagHandler.getCrtFlag();
            if(_loc18_ != null && _loc18_.outerBodyRect.intersects(_loc28_) && Boolean(API.skillHandler.canAttack(_loc18_)))
            {
               if(_loc25_ < _loc26_)
               {
                  _loc25_++;
                  _loc13_.push(_loc18_.objectId);
               }
            }
            for each(_loc17_ in API.monsterHandler.monsters)
            {
               if(Boolean(_loc17_) && Boolean(_loc17_.outerBodyRect) && _loc17_.outerBodyRect.intersects(_loc28_))
               {
                  if(API.skillHandler.canAttack(_loc17_))
                  {
                     if(_loc25_ >= _loc26_)
                     {
                        break;
                     }
                     _loc25_++;
                     _loc13_.push(_loc17_.objectId);
                  }
               }
            }
         }
         if(_loc14_.length > 0 || _loc13_.length > 0)
         {
            _loc10_.players_anqi = _loc14_;
            _loc10_.mobs_anqi = _loc13_;
         }
         else
         {
            _loc10_.players_anqi = [];
            _loc10_.mobs_anqi = [];
         }
         return _loc10_;
      }
      
      public static function mobDamages2MobIds(param1:Array) : Array
      {
         var _loc3_:MobDamage = null;
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            _loc2_.push(_loc3_.mobId);
         }
         return _loc2_;
      }
      
      public static function canReachTarget(param1:int, param2:AbstractLifeObject) : Boolean
      {
         var _loc3_:Object = {
            "x":API.player.x,
            "y":API.player.y
         };
         var _loc4_:int = int(API.player.direction);
         var _loc5_:Rectangle = getSkillHitRect(param1,_loc3_,_loc4_);
         var _loc6_:Boolean = _loc5_.intersects(param2["outerBodyRect"]);
         if(!_loc6_)
         {
            _loc5_ = getSkillHitRect(param1,_loc3_,_loc4_ == Direction.LEFT ? Direction.RIGHT : Direction.LEFT);
            _loc6_ = _loc5_.intersects(param2["outerBodyRect"]);
         }
         Util.CE_Mark();
         return _loc6_;
      }
      
      public static function createDamageMsg(param1:int, param2:int, param3:int, param4:Object, param5:int = 0, param6:Array = null) : AttackInfo
      {
         var _loc13_:Monster = null;
         var _loc14_:MobDamage = null;
         var _loc15_:Graphics = null;
         var _loc7_:int = 1;
         var _loc8_:int = int(API.dataCenter.getSkillLevel(param1));
         var _loc9_:int = SkillDataTool.getSkillMobCount(param1);
         var _loc10_:Rectangle = getSkillHitRect(param1,param4,param3);
         if(Config.DEBUG_SKILL && !_loc10_.isEmpty())
         {
            _loc15_ = API.map.effectsLayer.graphics;
            _loc15_.beginFill(16711680,0.5);
            _loc15_.drawRect(_loc10_.x,_loc10_.y,_loc10_.width,_loc10_.height);
            _loc15_.endFill();
         }
         var _loc11_:AttackInfo = new AttackInfo();
         _loc11_.skill = param1;
         _loc11_.skillLevel = _loc8_;
         _loc11_.characterlevel = API.dataCenter.stats.level;
         _loc11_.characterId = param2;
         _loc11_.stance = param5;
         _loc11_.numDamage = _loc7_;
         _loc11_.numAttacked = 0;
         _loc11_.direction = param3;
         var _loc12_:Array = CommonAttack.toArray(API.monsterHandler.monsters);
         if(param6)
         {
            for each(_loc13_ in param6)
            {
               if(Boolean(_loc13_) && !_loc13_.isDie)
               {
                  _loc14_ = new MobDamage(param6.length);
                  _loc14_.mobId = _loc13_.objectId;
                  _loc14_.damages = [new MobDamageItem(0,0)];
                  _loc11_.allDamage.push(_loc14_);
                  _loc11_.numAttacked = _loc11_.allDamage.length;
                  API.targetHandler.petTarget = _loc13_;
               }
            }
         }
         else
         {
            while(true)
            {
               _loc13_ = CommonAttack.getNearestLifeObj(_loc12_) as Monster;
               if(!_loc13_)
               {
                  break;
               }
               if(!_loc13_.isDie && Boolean(_loc13_.outerBodyRect))
               {
                  if(_loc10_.intersects(_loc13_.outerBodyRect))
                  {
                     _loc14_ = new MobDamage(_loc7_);
                     _loc14_.mobId = _loc13_.objectId;
                     _loc14_.damages = [new MobDamageItem(0,0)];
                     _loc11_.allDamage.push(_loc14_);
                     _loc11_.numAttacked = _loc11_.allDamage.length;
                     API.targetHandler.petTarget = _loc13_;
                     if(_loc11_.numAttacked >= _loc9_)
                     {
                        break;
                     }
                  }
               }
            }
         }
         return _loc11_;
      }
      
      public static function triggerSkill(param1:int, param2:int, param3:Object, param4:int, param5:AbstractLifeObject = null, param6:Array = null) : void
      {
         var _loc8_:Array = null;
         var _loc9_:Array = null;
         var _loc10_:Rectangle = null;
         var _loc11_:Character = null;
         var _loc12_:Monster = null;
         var _loc13_:PlayerAttackInfo = null;
         var _loc7_:int = SkillDataTool.getTriggeredSkill(param1);
         if(Boolean(_loc7_) && _loc7_ != Job0.ProbAttack1)
         {
            if(API.dataCenter.getSkillLevel(_loc7_) < 1)
            {
               return;
            }
            _loc8_ = [];
            _loc9_ = [];
            if(param5 is Monster)
            {
               _loc8_.push(param5.objectId);
            }
            else if(param5 is Character)
            {
               _loc9_.push(param5.objectId);
            }
            else
            {
               _loc10_ = getSkillHitRect(param1,param3,param4);
               if(param6)
               {
                  _loc8_ = param6;
               }
               else
               {
                  for each(_loc12_ in API.monsterHandler.monsters)
                  {
                     if(Boolean(_loc12_) && Boolean(_loc12_.outerBodyRect) && _loc12_.outerBodyRect.intersects(_loc10_))
                     {
                        _loc8_.push(_loc12_.objectId);
                     }
                  }
               }
               for each(_loc11_ in API.characterHandler.characters)
               {
                  if(Boolean(_loc11_) && Boolean(_loc11_.outerBodyRect) && _loc11_.outerBodyRect.intersects(_loc10_))
                  {
                     _loc9_.push(_loc11_.objectId);
                  }
               }
            }
            if(_loc8_.length > 0 || _loc9_.length > 0)
            {
               _loc13_ = new PlayerAttackInfo();
               _loc13_.charId = API.player.objectId;
               _loc13_.direction = API.player.direction;
               _loc13_.skillId = _loc7_;
               _loc13_.skillLevel = API.dataCenter.getSkillLevel(_loc7_);
               _loc13_.skillPos_x = API.player.x;
               _loc13_.skillPos_y = API.player.y;
               _loc13_.mobs = _loc8_;
               _loc13_.players = _loc9_;
               _loc13_.mobs_anqi = [];
               _loc13_.players_anqi = [];
               API.client.requestPlayerAttackInfo(_loc13_);
               API.attackHandler.addAttack(_loc13_);
            }
         }
      }
      
      public static function canUseSkill(param1:int, param2:Object = null) : Boolean
      {
         if(param2 == null)
         {
            param2 = {"type":""};
         }
         var _loc3_:int = int(API.dataCenter.getSkillLevel(param1));
         var _loc4_:int = SkillDataTool.getSkillMp(param1,_loc3_);
         if(_loc3_ > 0 && API.dataCenter.stats.mp >= _loc4_)
         {
            var _loc5_:int = SkillDataTool.getSkillConsumeZQ(param1,_loc3_);
            if(API.dataCenter.stats.zq >= _loc5_)
            {
               return true;
            }
            param2.type = "zq";
            return false;
         }
         if(_loc3_ > 0)
         {
            param2.type = "mp";
         }
         else
         {
            param2.type = "level";
         }
         return false;
      }
      
      public static function getSkillHitRect(param1:int, param2:Object, param3:int) : Rectangle
      {
         var _loc4_:Rectangle = SkillDataTool.getSkillHitRect(param1);
         _loc4_.y += param2.y;
         if(param3 == Direction.LEFT)
         {
            _loc4_.x += param2.x;
         }
         else
         {
            _loc4_.x = -_loc4_.right + param2.x;
         }
         return _loc4_;
      }
      
      protected function setStances() : void
      {
         var _loc1_:Array = SkillDataTool.getSkillAction(skillId);
         if(Boolean(_loc1_) && _loc1_.length > 0)
         {
            this.stances = _loc1_;
         }
      }
      
      override protected function hitTest() : void
      {
         var _loc1_:PlayerAttackInfo = null;
         if(API.skillHandler.isCooling(skillId))
         {
            return;
         }
         if(character.movementAction != MovementAction.JUMP)
         {
            character.setVelocity({"x":0});
         }
         if(useStance)
         {
            character.setMovementAction(useStance,true,false);
            character.setStance(useStance);
         }
         API.skillHandler.setSkillCooltime(skillId,FightValue.getSkillCooltime(skillId,API.dataCenter.getSkillLevel(skillId)));
         API.dataCenter.applaySkillCooltime();
         switch(SkillDataTool.getSkillTarget(skillId))
         {
            case 3:
               _loc1_ = createSkillMsg(skillId,character.objectId,character.direction,character,useStance,API.player);
               break;
            case 1:
               _loc1_ = createSkillMsg(skillId,character.objectId,character.direction,character,useStance,API.targetHandler.curTarget);
               break;
            case 2:
               _loc1_ = createSkillMsg(skillId,character.objectId,character.direction,character,useStance);
         }
         API.attackHandler.addAttack(_loc1_);
         API.client.requestPlayerAttackInfo(_loc1_);
         if(SkillDataTool.getSkillDebuffType(skillId) != SkillDataTool.DEBUFF_TYPE_NONE)
         {
            API.attackHandler.lastAttackTime = getTimer();
         }
         if(SkillDataTool.getSkillCooltime(skillId,1) > 10000)
         {
            API.targetHandler.toAttackAnemy = false;
         }
      }
   }
}

