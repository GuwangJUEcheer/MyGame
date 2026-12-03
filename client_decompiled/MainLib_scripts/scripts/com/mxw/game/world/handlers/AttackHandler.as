package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.AnQiDamageInfo;
   import com.mxw.data.MobSkillInfo;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.data.PlayerAttackInfo;
   import com.mxw.data.pet.PetAttackInfo;
   import com.mxw.roles.Monster;
   import com.mxw.skills.MonsterTianGangSkillEffect;
   import com.mxw.skills.MonsterTianYinSkillEffect;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.MonsterAttackEffect;
   import com.mxw.skills.effects.SkillEffectFactory;
   import flash.utils.getTimer;
   
   public class AttackHandler extends AbstractHandler
   {
      
      public var tempArg:*;
      
      public var lastAttackTime:int;
      
      public var lastBossFightTime:int = 0;
      
      private var fightingBosses:Object = {};
      
      public function AttackHandler()
      {
         super();
      }
      
      public static function getInstance() : AttackHandler
      {
         return InstanceManager.createSingletonInstance(AttackHandler);
      }
      
      public function addMonsterAttack(param1:MonsterAttackInfo) : void
      {
         var _loc2_:MonsterAttackEffect = null;
         switch(param1.skillId)
         {
            case Job0.Mob8014:
               _loc2_ = new MonsterTianGangSkillEffect(param1);
               break;
            case Job0.Mob8015:
               _loc2_ = new MonsterTianYinSkillEffect(param1);
               break;
            default:
               _loc2_ = new MonsterAttackEffect(param1);
         }
         if(_loc2_)
         {
            EffectHandler.getInstance().add(_loc2_);
         }
      }
      
      public function addPetAttack(param1:PetAttackInfo) : void
      {
         var _loc2_:* = SkillEffectFactory.getInstance().createPetSkillEffect(param1);
         if(_loc2_)
         {
            EffectHandler.getInstance().add(_loc2_);
         }
      }
      
      public function addAttack(param1:*) : void
      {
         var _loc2_:* = SkillEffectFactory.getInstance().createSkillEffect(param1);
         if(_loc2_)
         {
            EffectHandler.getInstance().add(_loc2_);
         }
      }
      
      public function addTriggeredSkillEffect(param1:int, param2:int) : void
      {
         var _loc3_:PlayerAttackInfo = new PlayerAttackInfo();
         switch(param1)
         {
            case Job0.LunHuiYan3:
               _loc3_.charId = param2;
               _loc3_.players = [];
               _loc3_.mobs = [];
               _loc3_.skillId = param1;
               _loc3_.skillLevel = 1;
               this.addAttack(_loc3_);
               return;
            default:
               return;
         }
      }
      
      public function clear() : void
      {
         this.lastBossFightTime = 0;
         this.fightingBosses = {};
      }
      
      public function getBossFightingTimeRemain() : int
      {
         if(!this.isBossFighting())
         {
            return 0;
         }
         return Math.max(1,Math.ceil((30000 - getTimer() + this.lastBossFightTime) / 1000));
      }
      
      public function isBossFighting() : Boolean
      {
         var entry:Object = null;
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
         return this.lastBossFightTime != 0;
      }
      
      public function recordBossFight(monster:Monster) : void
      {
         if(monster == null || monster.isDie || API.monsterHandler.monsters[monster.objectId] !== monster)
         {
            return;
         }
         this.lastBossFightTime = getTimer();
         this.fightingBosses[monster.objectId] = {
            "monster":monster,
            "time":this.lastBossFightTime
         };
      }
      
      public function removeBossFight(monster:Monster) : void
      {
         var entry:Object = this.fightingBosses[monster.objectId];
         if(entry != null && entry.monster === monster)
         {
            delete this.fightingBosses[monster.objectId];
         }
      }
      
      public function addMobSkill(param1:MobSkillInfo) : void
      {
         var _loc2_:MonsterAttackInfo = new MonsterAttackInfo();
         _loc2_.objectId = param1.mobOid;
         _loc2_.action = param1.stance;
         _loc2_.direction = param1.direction;
         _loc2_.skillPos_x = param1.skillPos_x;
         _loc2_.skillPos_y = param1.skillPos_y;
         _loc2_.skillId = param1.skillId;
         _loc2_.skillLevel = param1.skillLevel;
         _loc2_.players = [];
         this.addMonsterAttack(_loc2_);
      }
      
      public function addSLJAttack(param1:AnQiDamageInfo) : void
      {
         var _loc2_:* = SkillEffectFactory.getInstance().createShoulijianEffect(param1);
         if(_loc2_)
         {
            EffectHandler.getInstance().add(_loc2_);
         }
      }
   }
}

