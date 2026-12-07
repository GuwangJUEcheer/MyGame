package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.data.skills.Job100;
   import com.mxw.common.data.skills.Job200;
   import com.mxw.common.data.skills.Job300;
   import com.mxw.common.data.skills.Job400;
   import com.mxw.common.data.skills.PetSkillConst;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.AttackInfo;
   import com.mxw.data.MobDamage;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.TakePetDamageInfo;
   import com.mxw.data.TakePlayerDamageInfo;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.data.utils.MobDamageItem;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import com.mxw.roles.Pet;
   import com.mxw.roles.enums.Action;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.effects.hit.SkillHit;
   import com.mxw.skills.effects.hit.SkillHitHandler;
   import com.mxw.skills.effects.petEffects.PetBeatBackEffect;
   import com.mxw.skills.skills.AbstractAttackSkill;
   import flash.display.DisplayObjectContainer;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class AbstractSkillEffect implements IEffect
   {
      
      protected var eNumChildren:int = 0;
      
      protected var boundRect:Rectangle;
      
      protected var effectPos:Point;
      
      protected var effect:FrameQueueAnimation;
      
      protected var petAttackInfo:PetAttackInfo;
      
      protected var prepare:FrameQueueAnimation;
      
      protected var ball:FrameQueueAnimation;
      
      protected var attackInfo:PlayerAttackInfo;
      
      protected var character:Character;
      
      protected var _movie:MovieClip;
      
      protected var skillLevel:int;
      
      protected var effect0:FrameQueueAnimation;
      
      protected var hits:Array = [];
      
      protected var speed:int = 500;
      
      protected var ballFrom:Point;
      
      protected var skillId:int;
      
      protected var preparePos:Point;
      
      protected var ballTo:Point;
      
      protected var specialNode:SpecialNode;
      
      protected var direction:int;
      
      public function AbstractSkillEffect()
      {
         super();
      }
      
      public static function applySkillHitMob(param1:AttackInfo) : void
      {
         var isEarthquake:Boolean;
         var i:int;
         var skillType:int;
         var applyDamage:Function;
         var damage1:MobDamage = null;
         var mobId1:int = 0;
         var xx:int = 0;
         var mobDamage:MobDamage = null;
         var monsterForTip:Monster = null;
         var petAttackInfo:PetAttackInfo = null;
         var effect:* = undefined;
         var pet:Pet = null;
         var damage:MobDamage = null;
         var mobId:int = 0;
         var monster:Monster = null;
         var kk:int = 0;
         var dmg:MobDamageItem = null;
         var type:int = 0;
         var tip:String = null;
         var attackInfo:AttackInfo = param1;
         if(attackInfo.characterId == API.player.objectId && Boolean(attackInfo.isPlayer))
         {
            if(attackInfo.skill == Job100.Attack2 || attackInfo.skill == Job200.Attack2 || attackInfo.skill == Job300.Attack2 || attackInfo.skill == Job400.Attack2)
            {
               if(Job0.startTimer != 0)
               {
                  ++Job0.damageCount;
               }
            }
         }
         if(attackInfo.characterId == API.dataCenter.spouseId)
         {
            for each(damage1 in attackInfo.allDamage)
            {
               mobId1 = damage1.mobId;
               API.targetHandler.addSpouseTarget(mobId1);
            }
         }
         if(Job0.isShenQiSkill(attackInfo.skill))
         {
            xx = 0;
            while(xx < attackInfo.allDamage.length)
            {
               mobDamage = attackInfo.allDamage[xx];
               monsterForTip = API.monsterHandler.getMonsterById(mobDamage.mobId);
               if(monsterForTip)
               {
                  monsterForTip.player_addAttriChangeTip(StringTool.getSkillString(attackInfo.skill),0,false,CocoStatType.SKILL);
               }
               xx++;
            }
         }
         skillType = SkillDataTool.getSkillDebuffType(attackInfo.skill,attackInfo.isPlayer == 0);
         if(skillType == SkillDataTool.DEBUFF_TYPE_DEBUFF)
         {
            if(!attackInfo.skillTrigger)
            {
               return;
            }
            if(attackInfo.skill == PetSkillConst.BeatBack)
            {
               petAttackInfo = new PetAttackInfo();
               petAttackInfo.charId = attackInfo.characterId;
               petAttackInfo.direction = attackInfo.direction;
               petAttackInfo.mobs = [attackInfo.allDamage[0].mobId];
               petAttackInfo.petUid = attackInfo.petUid;
               petAttackInfo.skillId = attackInfo.skill;
               effect = InstanceManager.createInstance(PetBeatBackEffect,[petAttackInfo]);
               if(effect)
               {
                  EffectHandler.getInstance().add(effect);
               }
               return;
            }
            return;
         }
         if(attackInfo.isPlayer == 0)
         {
            pet = API.petHandler.getPet(attackInfo.petUid);
            if(pet)
            {
               pet.player_addAttriChangeTip(StringTool.getPetSkillString(attackInfo.skill),0,false,CocoStatType.SKILL);
            }
         }
         isEarthquake = false;
         i = 0;
         while(i < attackInfo.allDamage.length)
         {
            applyDamage = function(param1:MobDamageItem):void
            {
               var _loc2_:Boolean = false;
               var _loc3_:int = 0;
               var _loc4_:int = 0;
               var _loc7_:Character = null;
               var _loc8_:Pet = null;
               if(Boolean(param1) && param1.damage > 0)
               {
                  _loc2_ = false;
                  API.monsterHandler.placeAggroAtPlayer(mobId);
                  if(attackInfo.characterId == API.player.objectId && monster.mobInfo.boss == 1 && !API.map.nowInCopy && !API.map.nowInZhanChang)
                  {
                     API.attackHandler.recordBossFight(monster);
                  }
                  if(param1.bsk)
                  {
                     isEarthquake = true;
                     monster.player_addAttriChangeTip(CNCore.FIGHT_BSK,param1.damage,false,CocoStatType.MOB_HP_BSK);
                  }
                  else if(param1.damage == 999999)
                  {
                     _loc2_ = true;
                     monster.player_addAttriChangeTip(CNCore.FIGHT_LIANZHAN,0,false);
                  }
                  else
                  {
                     monster.player_addAttriChangeTip("",param1.damage,false,CocoStatType.MOB_HP_COMMON);
                  }
                  if(Boolean(API.targetHandler.viewTarget) && API.targetHandler.viewTarget.objectId == mobId)
                  {
                     API.ui.setTargetWindowHp(-param1.damage);
                  }
                  queueMobSkillHit(attackInfo.skill,attackInfo.isPlayer == 1,monster.x,monster.y,true);
                  if(!monster.isDie && damage.alive)
                  {
                     if(monster.mobInfo.boss != 0)
                     {
                        _loc3_ = MathAD.rnd(1,100);
                        if(_loc3_ < 40)
                        {
                           monster.hit();
                        }
                     }
                     else
                     {
                        _loc3_ = MathAD.rnd(1,100);
                        if(_loc3_ < 11)
                        {
                           monster.hit();
                        }
                     }
                     monster.setVelocity({"x":0});
                  }
                  else if(_loc2_)
                  {
                     monster.currFoothold = null;
                     monster.grounded = false;
                     monster.isHitAway = true;
                     monster.setVelocity({"y":-2000},false);
                  }
                  else if(!damage.alive && param1.bsk && !monster.mobInfo.boss)
                  {
                     if(attackInfo.isPlayer)
                     {
                        _loc7_ = API.characterHandler.getCharacter(attackInfo.characterId);
                        if(_loc7_)
                        {
                           _loc4_ = _loc7_.x > monster.x ? -3000 : 3000;
                        }
                        else
                        {
                           _loc4_ = attackInfo.direction == Direction.LEFT ? -3000 : 3000;
                        }
                     }
                     else
                     {
                        _loc8_ = API.petHandler.getPet(attackInfo.petUid);
                        if(_loc8_)
                        {
                           _loc4_ = _loc8_.x > monster.x ? -3000 : 3000;
                        }
                        else
                        {
                           _loc4_ = attackInfo.direction == Direction.LEFT ? -3000 : 3000;
                        }
                     }
                     monster.currFoothold = null;
                     monster.grounded = false;
                     monster.isHitAway = true;
                     monster.setVelocity({
                        "x":_loc4_,
                        "y":-2300
                     },false);
                  }
               }
               else if(Boolean(param1) && param1.damage == 0)
               {
                  monster.player_addAttriChangeTip("",0,false,CocoStatType.MOB_HP_COMMON);
                  if(monster.spawnInfo.invincible)
                  {
                     API.monsterHandler.placeAggroAtPlayer(mobId);
                  }
               }
            };
            damage = attackInfo.allDamage[i];
            mobId = damage.mobId;
            monster = API.monsterHandler.monsters[mobId];
            if(!(!monster || !monster.mobInfo))
            {
               kk = 0;
               for each(dmg in damage.damages)
               {
                  if(kk < 1)
                  {
                     applyDamage(dmg);
                  }
                  else
                  {
                     setTimeout(function():void
                     {
                        applyDamage(dmg);
                     },30 * kk);
                  }
                  kk++;
               }
               type = SkillDataTool.getSkillDebuffType(attackInfo.skill,attackInfo.isPlayer != 1);
               if((type == SkillDataTool.DEBUFF_TYPE_DAMAGE_DEBUFF || type == SkillDataTool.DEBUFF_TYPE_DEBUFF) && !attackInfo.skillTrigger)
               {
                  tip = getMonsterSkillFlowText(attackInfo.skill,monster);
                  if(tip)
                  {
                     monster.player_addAttriChangeTip(tip,0,false,CocoStatType.SKILL);
                  }
               }
               monster.isUsedBySkillEffect = false;
            }
            i++;
         }
         if(isEarthquake && attackInfo.isPlayer && attackInfo.characterId == API.dataCenter.playerId)
         {
            API.world.earthquake();
            if(!API.dataCenter.nowEquipShiZhuang)
            {
               API.soundPlayer.play(SoundConstants.GetBaoJiSound(API.dataCenter.playerJob));
            }
         }
      }
      
      public static function applyPlayerSkillHit(param1:int, param2:TakePlayerDamageInfo) : void
      {
         var _loc4_:Character = null;
         var _loc9_:Character = null;
         var _loc10_:SkillHit = null;
         var _loc11_:ITick = null;
         if(param2.skillTrigger)
         {
            API.attackHandler.addTriggeredSkillEffect(param2.skillid,param2.attackerId);
         }
         if(param1 == API.dataCenter.spouseId)
         {
            API.targetHandler.addSpouseTarget(param2.attackerId,true);
         }
         else if(param2.attackerId == API.dataCenter.spouseId)
         {
            API.targetHandler.addSpouseTarget(param1,true);
         }
         var _loc3_:Boolean = true;
         _loc4_ = API.characterHandler.getCharacter(param1);
         if(!_loc4_)
         {
            return;
         }
         var _loc5_:String = AbstractSkillEffect.getPlayerSkillFlowText(param2.skillid,param1);
         if(Boolean(_loc5_) && !param2.skillTrigger)
         {
            _loc4_.player_addAttriChangeTip(_loc5_,0,true,CocoStatType.SKILL);
         }
         if(Job0.isShenQiSkill(param2.skillid))
         {
            _loc9_ = API.characterHandler.getCharacter(param1);
            if(_loc9_)
            {
               _loc9_.player_addAttriChangeTip(StringTool.getSkillString(param2.skillid),0,false,CocoStatType.SKILL);
            }
         }
         var _loc6_:int = SkillDataTool.getSkillDebuffType(param2.skillid);
         if(_loc6_ == SkillDataTool.DEBUFF_TYPE_DEBUFF && param2.damage == 0)
         {
            if(!param2.skillTrigger)
            {
               return;
            }
            _loc3_ = false;
         }
         else if(_loc6_ == SkillDataTool.DEBUFF_TYPE_NONE)
         {
            return;
         }
         var _loc7_:Boolean = false;
         if(param1 == API.player.objectId)
         {
            _loc7_ = true;
            API.attackHandler.lastAttackTime = getTimer();
         }
         if(API.player.objectId == param2.attackerId && API.targetHandler.curTarget && API.targetHandler.curTarget.objectId == param1)
         {
            API.client.requestTargetCharacterInfo(param1);
         }
         var _loc8_:int = param2.damage;
         if(_loc3_)
         {
            if(Boolean(param2.bsk) && _loc8_ > 0)
            {
               if(_loc4_ == API.player)
               {
                  _loc4_.player_addAttriChangeTip(CNCore.FIGHT_ZHIMING,_loc8_,false,CocoStatType.CHAR_HP_BSK);
               }
               else
               {
                  _loc4_.player_addAttriChangeTip(CNCore.FIGHT_BSK,_loc8_,false,CocoStatType.CHAR_HP_BSK);
               }
            }
            else
            {
               _loc4_.player_addAttriChangeTip("",_loc8_,false,CocoStatType.CHAR_HP_COMMON);
            }
         }
         if(param2.damage > 0)
         {
            _loc4_.isHit = true;
            _loc11_ = createHit1(param2.skillid);
            if(_loc11_)
            {
               _loc10_ = new SkillHit(_loc11_);
               _loc10_.x = _loc4_.x;
               _loc10_.y = _loc4_.y + SkillDataTool.getHitPosYOffset(param2.skillid);
               if(param2.attackerId == API.player.objectId ? !SysCfg.getInstance().hideSelfSkillEffect : !SysCfg.getInstance().hideOthersSkillEffect)
               {
                  SkillHitHandler.getInstance().add(_loc10_);
               }
            }
            else
            {
               _loc10_ = new SkillHit(createHit1(0));
               _loc10_.x = _loc4_.x;
               _loc10_.y = _loc4_.y + SkillDataTool.getHitPosYOffset(0);
               if(param2.attackerId == API.player.objectId ? !SysCfg.getInstance().hideSelfSkillEffect : !SysCfg.getInstance().hideOthersSkillEffect)
               {
                  SkillHitHandler.getInstance().add(_loc10_);
               }
            }
         }
      }
      
      public static function applyPetSkillHit(param1:int, param2:TakePetDamageInfo) : void
      {
         var _loc3_:Boolean = true;
         var _loc4_:int = SkillDataTool.getSkillDebuffType(param2.skillid,true);
         if(_loc4_ == SkillDataTool.DEBUFF_TYPE_DEBUFF)
         {
            if(!param2.skillTrigger)
            {
               return;
            }
            _loc3_ = false;
         }
         else if(_loc4_ == SkillDataTool.DEBUFF_TYPE_NONE)
         {
            return;
         }
         if(param1 == API.player.objectId)
         {
            API.pvpHandler.signEnemy(param2.attackCharacterId);
         }
         else if(param2.attackCharacterId == API.player.objectId)
         {
            API.pvpHandler.signEnemy(param1);
         }
         var _loc5_:Character = API.characterHandler.getCharacter(param1);
         if(!_loc5_)
         {
            return;
         }
         var _loc6_:Boolean = false;
         if(param1 == API.player.objectId)
         {
            _loc6_ = true;
            API.attackHandler.lastAttackTime = getTimer();
         }
         if(API.player.objectId == param2.attackCharacterId && API.targetHandler.curTarget && API.targetHandler.curTarget.objectId == param1)
         {
            API.client.requestTargetCharacterInfo(param1);
         }
         var _loc7_:int = param2.damage;
         if(_loc3_)
         {
            if(param2.bsk)
            {
               if(_loc5_ == API.player)
               {
                  _loc5_.player_addAttriChangeTip(CNCore.FIGHT_ZHIMING,_loc7_,false,CocoStatType.CHAR_HP_BSK);
               }
               else
               {
                  _loc5_.player_addAttriChangeTip(CNCore.FIGHT_BSK,_loc7_,false,CocoStatType.CHAR_HP_BSK);
               }
            }
            else
            {
               _loc5_.player_addAttriChangeTip("",_loc7_,false,CocoStatType.CHAR_HP_COMMON);
            }
         }
         if(param2.damage > 0)
         {
            _loc5_.isHit = true;
         }
      }
      
      public static function getPlayerSkillFlowText(param1:int, param2:int) : String
      {
         var _loc4_:String = null;
         var _loc3_:int = SkillDataTool.getDefSkill(param1);
         if(_loc3_ != 0)
         {
            _loc4_ = StringTool.getSkillString(_loc3_);
         }
         return _loc4_;
      }
      
      private static function createPetHit(param1:int) : ITick
      {
         var _loc2_:Object = null;
         _loc2_ = SkillDataTool.getPetHitObject(param1);
         if(!_loc2_)
         {
            return null;
         }
         var _loc3_:FrameQueueAnimation = new FrameQueueAnimation(true);
         _loc3_.data = _loc2_;
         return _loc3_;
      }
      
      private static function queueMobSkillHit(param1:int, param2:Boolean, param3:Number, param4:Number, param5:Boolean) : void
      {
         if(!param5)
         {
            return;
         }
         SkillHitHandler.getInstance().addLazy(function():SkillHit
         {
            var _loc1_:ITick = param2 ? createHit1(param1) : createPetHit(param1);
            var _loc2_:int = param1;
            if(!_loc1_)
            {
               _loc1_ = createHit1(0);
               _loc2_ = 0;
            }
            if(!_loc1_)
            {
               return null;
            }
            var _loc3_:SkillHit = new SkillHit(_loc1_);
            _loc3_.x = param3;
            _loc3_.y = param4 + SkillDataTool.getHitPosYOffset(_loc2_);
            return _loc3_;
         });
      }
      
      public static function getMonsterSkillFlowText(param1:int, param2:Monster) : String
      {
         var _loc4_:String = null;
         var _loc3_:int = SkillDataTool.getDefSkill(param1);
         if(_loc3_ != 0)
         {
            return StringTool.getSkillString(_loc3_);
         }
         return null;
      }
      
      public static function createHit1(param1:int) : ITick
      {
         var _loc2_:Object = null;
         _loc2_ = SkillDataTool.getHitObject(param1);
         if(!_loc2_)
         {
            return null;
         }
         var _loc3_:FrameQueueAnimation = new FrameQueueAnimation(true);
         _loc3_.data = _loc2_;
         return _loc3_;
      }
      
      public static function drawRect(param1:Rectangle, param2:Boolean = false) : void
      {
         var _loc3_:Graphics = API.map.effectsLayer.graphics;
         if(param2)
         {
            _loc3_.clear();
         }
         _loc3_.beginFill(16711680,0.5);
         _loc3_.drawRect(param1.x,param1.y,param1.width,param1.height);
         _loc3_.endFill();
      }
      
      protected function createPetAffectedEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getPetAffectedObejct(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = null;
         if(_loc1_)
         {
            _loc2_ = new FrameQueueAnimation(true);
            _loc2_.data = _loc1_;
         }
         return _loc2_;
      }
      
      protected function createQueueBall(param1:int) : FrameQueueAnimation
      {
         var _loc3_:FrameQueueAnimation = null;
         var _loc2_:Array = SkillDataTool.getBallsObejct(this.skillId,this.skillLevel);
         if(param1 < _loc2_.length)
         {
            _loc3_ = new FrameQueueAnimation(true);
            _loc3_.data = _loc2_[param1];
         }
         return _loc3_;
      }
      
      protected function getHitAfter() : int
      {
         return SkillDataTool.getHitAfter(this.skillId);
      }
      
      protected function createBall() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getBallObejct(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = new FrameQueueAnimation(true);
         _loc2_.data = _loc1_;
         return _loc2_;
      }
      
      protected function createEffect0() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getEffect0Obejct(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = null;
         if(_loc1_)
         {
            _loc2_ = new FrameQueueAnimation(true);
            _loc2_.data = _loc1_;
         }
         return _loc2_;
      }
      
      public function tick(param1:int) : void
      {
      }
      
      protected function createSpecialEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getSpecialData(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = null;
         if(_loc1_)
         {
            _loc2_ = new FrameQueueAnimation(true);
            _loc2_.data = _loc1_;
         }
         return _loc2_;
      }
      
      public function getAction() : int
      {
         var _loc1_:int = 0;
         if(this.attackInfo != null)
         {
            _loc1_ = this.attackInfo.stance;
         }
         else
         {
            _loc1_ = Action.alert;
         }
         return _loc1_;
      }
      
      protected function createEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getEffectObejct(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = null;
         if(_loc1_)
         {
            _loc2_ = new FrameQueueAnimation(true);
            _loc2_.data = _loc1_;
         }
         return _loc2_;
      }
      
      protected function getQueueBallLength() : int
      {
         var _loc1_:Array = SkillDataTool.getBallsObejct(this.skillId,this.skillLevel);
         return _loc1_.length;
      }
      
      protected function get isHideEffect() : Boolean
      {
         if(Boolean(this.character) && this.character.objectId == API.player.objectId)
         {
            return SysCfg.getInstance().hideSelfSkillEffect;
         }
         if(SysCfg.getInstance().hideOthersSkillEffect)
         {
            return true;
         }
         return false;
      }
      
      protected function createAffectedEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getAffectedObejct(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = new FrameQueueAnimation(true);
         if(_loc1_)
         {
            _loc2_.data = _loc1_;
         }
         return _loc2_;
      }
      
      public function get movieDO() : DisplayObjectContainer
      {
         return this._movie;
      }
      
      protected function createPetBall() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getPetBallObejct(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = new FrameQueueAnimation(true);
         _loc2_.data = _loc1_;
         return _loc2_;
      }
      
      protected function hitTestBomMob(param1:int, param2:int) : Array
      {
         var _loc6_:Monster = null;
         var _loc8_:Array = null;
         var _loc3_:Rectangle = AbstractAttackSkill.getSkillHitRect(this.skillId,this.effectPos,this.direction);
         var _loc4_:int = _loc3_.height;
         var _loc5_:Rectangle = new Rectangle(param1 - _loc4_ / 2,_loc3_.y,_loc4_,_loc3_.height);
         var _loc7_:Boolean = false;
         for each(_loc6_ in API.monsterHandler.monsters)
         {
            if(_loc6_ && _loc6_.outerBodyRect && _loc5_.intersects(_loc6_.outerBodyRect))
            {
               _loc7_ = true;
               break;
            }
         }
         if(_loc7_)
         {
            _loc8_ = [];
            _loc5_.width = _loc5_.height;
            _loc5_.x -= _loc5_.width / 2 - _loc4_ / 2;
            for each(_loc6_ in API.monsterHandler.monsters)
            {
               if(_loc6_ && _loc6_.outerBodyRect && _loc5_.intersects(_loc6_.outerBodyRect) && _loc8_.length < param2)
               {
                  _loc8_.push(_loc6_);
               }
            }
            return _loc8_;
         }
         return null;
      }
      
      protected function createSpecialNode() : SpecialNode
      {
         var _loc1_:Object = SkillDataTool.getSpecialData(this.skillId,this.skillLevel);
         var _loc2_:SpecialNode = null;
         if(_loc1_)
         {
            _loc2_ = new SpecialNode();
            _loc2_.setData(_loc1_);
         }
         return _loc2_;
      }
      
      protected function markMonsters(param1:AttackInfo) : void
      {
         var _loc3_:MobDamage = null;
         var _loc4_:int = 0;
         var _loc5_:Monster = null;
         var _loc2_:int = 0;
         while(_loc2_ < param1.allDamage.length)
         {
            _loc3_ = param1.allDamage[_loc2_];
            _loc4_ = _loc3_.mobId;
            _loc5_ = API.monsterHandler.monsters[_loc4_];
            if(!_loc5_)
            {
               return;
            }
            _loc5_.isUsedBySkillEffect = true;
            _loc2_++;
         }
      }
      
      protected function getCreateBallFrame() : int
      {
         return 13;
      }
      
      protected function createPrepare() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getPrepareObject(this.skillId,this.skillLevel);
         if(!_loc1_)
         {
            return null;
         }
         var _loc2_:FrameQueueAnimation = new FrameQueueAnimation(true);
         _loc2_.data = _loc1_;
         return _loc2_;
      }
      
      protected function createPetEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getPetEffectObejct(this.skillId);
         var _loc2_:FrameQueueAnimation = null;
         if(_loc1_)
         {
            _loc2_ = new FrameQueueAnimation(true);
            _loc2_.data = _loc1_;
         }
         return _loc2_;
      }
      
      protected function createKeyDownEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = SkillDataTool.getKeyDownObejct(this.skillId,this.skillLevel);
         var _loc2_:FrameQueueAnimation = null;
         if(_loc1_)
         {
            _loc2_ = new FrameQueueAnimation(true);
            _loc2_.data = _loc1_;
         }
         return _loc2_;
      }
      
      protected function createHit(param1:int) : ITick
      {
         var _loc2_:Object = SkillDataTool.getHitObject(param1);
         var _loc3_:FrameQueueAnimation = new FrameQueueAnimation(true);
         _loc3_.data = _loc2_;
         return _loc3_;
      }
      
      protected function hitTestMob(param1:int, param2:int) : Monster
      {
         var _loc5_:Monster = null;
         var _loc3_:Rectangle = AbstractAttackSkill.getSkillHitRect(this.skillId,this.effectPos,this.direction);
         var _loc4_:Rectangle = new Rectangle(param1 - param2 / 2,_loc3_.y,param2,_loc3_.height);
         for each(_loc5_ in API.monsterHandler.monsters)
         {
            if(_loc5_ && _loc5_.outerBodyRect && _loc4_.intersects(_loc5_.outerBodyRect))
            {
               return _loc5_;
            }
         }
         return null;
      }
   }
}

