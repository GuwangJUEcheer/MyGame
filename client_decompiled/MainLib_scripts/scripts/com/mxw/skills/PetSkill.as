package com.mxw.skills
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.PetSkillConst;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.FlagDamageInfo;
   import com.mxw.data.MobDamage;
   import com.mxw.data.TakePetDamageInfo;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.data.utils.MobDamageItem;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.Monster;
   import com.mxw.roles.Pet;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.effects.AbstractSkillEffect;
   import com.mxw.skills.skills.AbstractSkill;
   import com.mxw.skills.skills.CommonAttack;
   import flash.display.Graphics;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   
   public class PetSkill extends AbstractSkill
   {
      
      private var curPet:Pet;
      
      public function PetSkill(param1:int)
      {
         super(param1);
         this.setStances();
      }
      
      public static function createDamageInfo(param1:PetAttackInfo, param2:int, param3:int, param4:Number, param5:int, param6:Object, param7:int = 0, param8:Array = null) : AttackInfo
      {
         var _loc15_:Monster = null;
         var _loc16_:MobDamage = null;
         var _loc17_:Graphics = null;
         var _loc9_:int = 1;
         var _loc10_:int = int(API.dataCenter.getPetSkillLevel(param2));
         var _loc11_:int = SkillDataTool.getPetSkillMobCount(param2);
         var _loc12_:Rectangle = getPetSkillHitRect(param2,param6,param5);
         if(Config.DEBUG_SKILL)
         {
            _loc17_ = API.map.effectsLayer.graphics;
            _loc17_.clear();
            _loc17_.beginFill(16777215,0.5);
            _loc17_.drawRect(_loc12_.x,_loc12_.y,_loc12_.width,_loc12_.height);
            _loc17_.endFill();
         }
         var _loc13_:AttackInfo = new AttackInfo();
         _loc13_.skill = param2;
         _loc13_.skillLevel = _loc10_;
         _loc13_.characterlevel = API.dataCenter.stats.level;
         _loc13_.characterId = param3;
         _loc13_.stance = param7;
         _loc13_.numDamage = _loc9_;
         _loc13_.numAttacked = 0;
         _loc13_.direction = param5;
         _loc13_.isPlayer = 0;
         _loc13_.petUid = param4;
         var _loc14_:Array = CommonAttack.toArray(API.monsterHandler.monsters);
         if(param8)
         {
            for each(_loc15_ in param8)
            {
               if(Boolean(_loc15_) && !_loc15_.isDie)
               {
                  _loc16_ = new MobDamage(param8.length);
                  _loc16_.mobId = _loc15_.objectId;
                  _loc16_.damages = [new MobDamageItem(0,0)];
                  _loc13_.allDamage.push(_loc16_);
                  _loc13_.numAttacked = _loc13_.allDamage.length;
               }
            }
         }
         else
         {
            while(true)
            {
               _loc15_ = CommonAttack.getNearestLifeObj(_loc14_) as Monster;
               if(!_loc15_)
               {
                  break;
               }
               if(!_loc15_.isDie && Boolean(_loc15_.outerBodyRect))
               {
                  if(_loc12_.intersects(_loc15_.outerBodyRect))
                  {
                     _loc16_ = new MobDamage(_loc9_);
                     _loc16_.mobId = _loc15_.objectId;
                     _loc16_.damages = [new MobDamageItem(0,0)];
                     _loc13_.allDamage.push(_loc16_);
                     _loc13_.numAttacked = _loc13_.allDamage.length;
                     if(_loc13_.numAttacked >= _loc11_)
                     {
                        break;
                     }
                  }
               }
            }
         }
         return _loc13_;
      }
      
      public static function sendBeBuffMsg(param1:int, param2:int, param3:Number, param4:int) : void
      {
         var _loc5_:TakePetDamageInfo = null;
         var _loc6_:Pet = null;
         _loc5_ = new TakePetDamageInfo();
         _loc5_.attackCharacterId = param4;
         _loc5_.attackPetUid = param3;
         _loc5_.damage = 0;
         _loc5_.bsk = 0;
         _loc5_.direction = 0;
         _loc5_.skillid = param1;
         _loc5_.skilllevel = param2;
         API.client.requestTakePetDamage(_loc5_);
         if(param1 == PetSkillConst.cureHp || param1 == PetSkillConst.cureMp)
         {
            _loc6_ = API.petHandler.getPet(param3);
            if(_loc6_)
            {
               _loc6_.player_addAttriChangeTip(StringTool.getPetSkillString(param1),0,false,CocoStatType.SKILL);
            }
         }
      }
      
      public static function canReachTarget(param1:int, param2:Pet, param3:AbstractLifeObject) : Boolean
      {
         var _loc4_:Object = {
            "x":param2.x,
            "y":param2.y
         };
         var _loc5_:int = param2.direction;
         var _loc6_:Rectangle = getPetSkillHitRect(param1,_loc4_,_loc5_);
         return _loc6_.intersects(param3["outerBodyRect"]);
      }
      
      public static function checkAndTakePlayerDamage(param1:PetAttackInfo, param2:int, param3:Number, param4:int, param5:int, param6:AbstractLifeObject = null) : void
      {
         var _loc8_:Character = null;
         var _loc9_:Rectangle = null;
         var _loc10_:Rectangle = null;
         var _loc11_:TakePetDamageInfo = null;
         var _loc7_:Boolean = false;
         if(param6 is Character)
         {
            if(param6 == API.player)
            {
               _loc7_ = true;
            }
         }
         else
         {
            _loc8_ = API.characterHandler.getCharacter(param2);
            if(_loc8_)
            {
               if(!API.skillHandler.canBeAttack(_loc8_))
               {
                  return;
               }
               _loc9_ = getPetSkillHitRect(param4,_loc8_,param5);
               _loc10_ = _loc8_.outerBodyRect;
               if(_loc9_.intersects(_loc10_))
               {
                  _loc7_ = true;
               }
            }
         }
         if(_loc7_)
         {
            _loc11_ = new TakePetDamageInfo();
            _loc11_.attackCharacterId = param2;
            _loc11_.attackPetUid = param3;
            _loc11_.direction = param5;
            _loc11_.skillid = param4;
            _loc11_.skilllevel = API.dataCenter.getPetSkillLevel(param4);
            AbstractSkillEffect.applyPetSkillHit(API.player.objectId,_loc11_);
            API.client.requestTakePetDamage(_loc11_);
         }
      }
      
      public static function triggerSkill(param1:int, param2:Number, param3:Object, param4:int, param5:AbstractLifeObject = null, param6:Array = null) : void
      {
         var _loc8_:SkillInfo = null;
         var _loc9_:int = 0;
         var _loc10_:Array = null;
         var _loc11_:Array = null;
         var _loc12_:PetAttackInfo = null;
         var _loc7_:Array = [];
         for each(_loc8_ in API.petManage.getPetSkills(param2))
         {
            if(PetSkillConst.isTriggeredSkill(_loc8_.id))
            {
               _loc7_.push(_loc8_.id);
            }
         }
         for each(_loc9_ in _loc7_)
         {
            if(_loc9_)
            {
               _loc10_ = [];
               _loc11_ = [];
               if(SkillDataTool.isPetSkillForPlayer(_loc9_))
               {
                  _loc11_.push(API.player.objectId);
               }
               else if(param6)
               {
                  _loc10_ = param6;
               }
               else
               {
                  _loc10_.push(param5.objectId);
               }
               _loc12_ = new PetAttackInfo();
               _loc12_.charId = API.player.objectId;
               _loc12_.petUid = param2;
               _loc12_.direction = param4;
               _loc12_.skillId = _loc9_;
               _loc12_.skillLevel = 1;
               _loc12_.skillPos_x = param3.x;
               _loc12_.skillPos_y = param3.y;
               _loc12_.mobs = _loc10_;
               _loc12_.players = _loc11_;
               API.client.requestPetAttack(_loc12_);
               API.attackHandler.addPetAttack(_loc12_);
            }
         }
      }
      
      public static function createDamageFlagMsg(param1:int, param2:Pet, param3:AbstractLifeObject = null) : FlagDamageInfo
      {
         var _loc9_:Flag = null;
         var _loc4_:Rectangle = getPetSkillHitRect(param1,param2,param2.direction);
         var _loc5_:Dictionary = API.flagHandler.flags;
         var _loc6_:Flag = null;
         if(param3 == null)
         {
            for each(_loc9_ in _loc5_)
            {
               if(_loc9_.info.map_id == API.map.data.id)
               {
                  _loc6_ = _loc9_;
                  break;
               }
            }
         }
         else
         {
            _loc6_ = param3 as Flag;
         }
         if(_loc6_ == null)
         {
            return null;
         }
         var _loc7_:Rectangle = _loc6_.outerBodyRect;
         if(_loc7_ == null || !_loc4_.intersects(_loc7_))
         {
            return null;
         }
         var _loc8_:FlagDamageInfo = new FlagDamageInfo();
         _loc8_.flagOid = _loc6_.objectId;
         _loc8_.skillId = param1;
         _loc8_.skillLevel = 1;
         _loc8_.charId = API.player.objectId;
         _loc8_.stance = 1;
         _loc8_.direction = param2.direction;
         _loc8_.skillPos_x = 0;
         _loc8_.skillPos_y = 0;
         return _loc8_;
      }
      
      public static function sendBuffMonstersMsg(param1:int, param2:int, param3:int, param4:Number, param5:Array) : void
      {
         var _loc7_:Monster = null;
         var _loc8_:MobDamage = null;
         var _loc6_:AttackInfo = new AttackInfo();
         _loc6_.skill = param1;
         _loc6_.skillLevel = param2;
         _loc6_.characterlevel = API.dataCenter.stats.level;
         _loc6_.characterId = param3;
         _loc6_.numDamage = 1;
         _loc6_.isPlayer = 0;
         _loc6_.petUid = param4;
         _loc6_.allDamage = [];
         for each(_loc7_ in param5)
         {
            if(Boolean(_loc7_) && !_loc7_.isDie)
            {
               _loc8_ = new MobDamage(1);
               _loc8_.mobId = _loc7_.objectId;
               _loc8_.damages = [new MobDamageItem(0,0)];
               _loc6_.allDamage.push(_loc8_);
            }
         }
         _loc6_.numAttacked = _loc6_.allDamage.length;
         API.client.requestMobAttack(_loc6_);
      }
      
      public static function getPetSkillHitRect(param1:int, param2:Object, param3:int) : Rectangle
      {
         var _loc4_:Rectangle = SkillDataTool.getPetSkillHitRect(param1);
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
         var _loc1_:Array = SkillDataTool.getPetSkillAction(skillId);
         if(Boolean(_loc1_) && _loc1_.length > 0)
         {
            this.stances = _loc1_;
         }
      }
      
      public function createAttackInfo(param1:int, param2:Number, param3:int, param4:Object, param5:int = 0, param6:AbstractLifeObject = null) : PetAttackInfo
      {
         var _loc10_:Rectangle = null;
         var _loc11_:Monster = null;
         var _loc12_:Character = null;
         var _loc13_:Flag = null;
         var _loc7_:Array = [];
         var _loc8_:Array = [];
         var _loc9_:PetAttackInfo = new PetAttackInfo();
         _loc9_.charId = API.player.objectId;
         _loc9_.petUid = param2;
         _loc9_.direction = param3;
         _loc9_.skillId = param1;
         _loc9_.skillLevel = API.dataCenter.getPetSkillLevel(param1);
         _loc9_.stance = param5;
         _loc9_.skillPos_x = param4.x;
         _loc9_.skillPos_y = param4.y;
         _loc9_.mobs = _loc7_;
         _loc9_.players = _loc8_;
         if(SkillDataTool.isPetSkillForPlayer(param1))
         {
            param6 = API.player;
         }
         if(param6 is Monster)
         {
            _loc7_.push(param6.objectId);
         }
         else if(param6 is Character)
         {
            _loc8_.push(param6.objectId);
         }
         else if(param6 is Flag)
         {
            _loc9_.tag = param6.objectId;
         }
         else
         {
            _loc10_ = getPetSkillHitRect(param1,param4,param3);
            for each(_loc11_ in API.monsterHandler.monsters)
            {
               if(Boolean(_loc11_) && Boolean(_loc11_.outerBodyRect) && _loc11_.outerBodyRect.intersects(_loc10_))
               {
                  _loc7_.push(_loc11_.objectId);
               }
            }
            for each(_loc12_ in API.characterHandler.characters)
            {
               if(Boolean(_loc12_) && Boolean(_loc12_.outerBodyRect) && _loc12_.outerBodyRect.intersects(_loc10_))
               {
                  _loc8_.push(_loc12_.objectId);
               }
            }
            for each(_loc13_ in API.flagHandler.flags)
            {
               if(Boolean(_loc13_.outerBodyRect) && _loc13_.outerBodyRect.intersects(_loc10_))
               {
                  _loc9_.tag = _loc13_.objectId;
               }
            }
         }
         return _loc9_;
      }
      
      override protected function hitTest() : void
      {
         if(API.skillHandler.isCooling(skillId))
         {
            return;
         }
         if(this.curPet.movementAction != MovementAction.JUMP)
         {
            this.curPet.setVelocity({"x":0});
         }
         var _loc1_:int = SkillDataTool.getPetSkillMobCount(skillId);
         var _loc2_:PetAttackInfo = this.createAttackInfo(skillId,this.curPet.objectId,this.curPet.direction,this.curPet,useStance,_loc1_ == 1 ? API.targetHandler.petTarget : null);
         API.skillHandler.setSkillCooltime(skillId,SkillDataTool.getPetSkillCooltime(skillId,API.dataCenter.getPetSkillLevel(skillId)));
         this.curPet.movementAction = useStance;
         API.attackHandler.addPetAttack(_loc2_);
         API.client.requestPetAttack(_loc2_);
      }
      
      override public function fire() : Boolean
      {
         this.curPet = API.petHandler.myPet;
         useStance = getSkillStance();
         this.hitTest();
         return true;
      }
   }
}

