package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.language.CNCore;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.MobDamageMobInfo;
   import com.mxw.data.MonsterAttackInfo;
   import com.mxw.data.TakeDamageInfo;
   import com.mxw.data.enums.CocoStatType;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.mobAttack.MobAttackTool;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class MonsterAttackEffect extends AbstractSkillEffect
   {
      
      protected var isAppliedDmg:Boolean = false;
      
      protected var target:AbstractLifeObject;
      
      protected var index:int;
      
      protected var toMe:Boolean = false;
      
      protected var monster:Monster;
      
      protected var pastedTime:int = 0;
      
      protected var skillInfo:MonsterAttackInfo;
      
      protected var isFired:Boolean = false;
      
      protected var attackAfter:int;
      
      public function MonsterAttackEffect(param1:MonsterAttackInfo)
      {
         var _loc4_:Object = null;
         super();
         _movie = new MovieClip();
         this.skillInfo = param1;
         skillId = param1.skillId;
         skillLevel = param1.skillLevel;
         this.index = this.skillInfo.action;
         this.monster = API.monsterHandler.monsters[param1.objectId];
         if(!this.monster)
         {
            return;
         }
         var _loc2_:String = StringTool.getSkillString(skillId);
         if(_loc2_)
         {
            this.monster.player_addAttriChangeTip(_loc2_ + " " + skillLevel + CNCore.CHAR_NAME_CENG,0,true,CocoStatType.SKILL);
         }
         var _loc3_:Object = MobAttackTool.getMobSkills(this.monster.mobId);
         if(_loc3_)
         {
            _loc4_ = _loc3_[this.index];
            if(_loc4_ != null)
            {
               this.monster.player_addAttriChangeTip(_loc4_["name"],0,true,CocoStatType.SKILL);
            }
         }
         if(MobAttackTool.isQuake(this.monster.mobId,this.index))
         {
            API.world.earthquake();
         }
         direction = param1.direction;
         this.attackAfter = MobAttackTool.getSkillAttackAfter(this.monster.mobId,this.index);
         this.toMe = this.monster.inControl;
         effect = createEffect();
         if(Boolean(param1.mobs) && param1.mobs.length > 0)
         {
            this.target = API.monsterHandler.monsters[param1.mobs[0]];
         }
         else
         {
            this.target = API.characterHandler.getCharacter(param1.players[0]);
         }
         ballFrom = new Point(this.monster.x,this.monster.y - 30);
         ballFrom.x += 50 * (direction == Direction.RIGHT ? 1 : -1);
         if(effect)
         {
            effect.x = this.monster.x;
            effect.y = this.monster.y;
            effect.scaleX = this.monster.direction == Direction.LEFT ? 1 : -1;
            _movie.addChild(effect);
         }
         ball = createBall();
         ball.scaleX = direction == Direction.LEFT ? 1 : -1;
         ball.x = ballFrom.x;
         ball.y = ballFrom.y;
         if(!effect && Boolean(ball.data))
         {
            _movie.addChild(ball);
         }
         MobAttackTool.drawTestRect(this.monster,skillId,this.index);
         if(this.skillInfo.skillId == Job0.summon || this.skillInfo.skillId == Job0.summonSelf)
         {
            API.soundPlayer.play(SoundConstants.SOUND_POUF);
            if(this.skillInfo.skillId == Job0.summonSelf)
            {
               if(API.targetHandler.curTarget == this.monster)
               {
                  API.targetHandler.curTarget = null;
               }
               if(API.targetHandler.viewTarget == this.monster)
               {
                  API.targetHandler.viewTarget = null;
               }
            }
         }
      }
      
      private function applyMobDamage() : void
      {
         var _loc3_:MobDamageMobInfo = null;
         var _loc1_:Rectangle = MobAttackTool.computeSkillHitRect(this.monster,skillId,this.index);
         var _loc2_:int = SkillDataTool.getSkillTarget(skillId);
         if(Boolean(API.skillHandler.canBeAttack(this.monster)) && (_loc2_ == 1 || _loc1_.intersects(this.target.outerBodyRect) || Job0.isProbSkill(skillId)))
         {
            _loc3_ = new MobDamageMobInfo();
            _loc3_.attackerOid = this.monster.objectId;
            _loc3_.monsterOid = this.target.objectId;
            _loc3_.skillid = this.skillInfo.skillId;
            _loc3_.skilllevel = this.skillInfo.skillLevel;
            _loc3_.direction = this.target.direction;
            API.client.requestMobDamageMob(_loc3_);
            (this.target as Monster).addAttackMonster(this.monster.objectId);
         }
      }
      
      private function applyPlayerDamage() : void
      {
         var _loc3_:TakeDamageInfo = null;
         var _loc1_:Rectangle = MobAttackTool.computeSkillHitRect(this.monster,skillId,this.index);
         var _loc2_:int = SkillDataTool.getSkillTarget(skillId);
         if(this.skillInfo.players.indexOf(API.player.objectId) != -1 && Boolean(API.skillHandler.canBeAttack(this.monster)) && (_loc2_ == 1 || _loc1_.intersects(API.player.outerBodyRect) || Job0.isProbSkill(skillId)))
         {
            _loc3_ = new TakeDamageInfo();
            _loc3_.oid = this.monster.objectId;
            _loc3_.monsterId = this.index;
            _loc3_.skillid = this.skillInfo.skillId;
            _loc3_.skilllevel = this.skillInfo.skillLevel;
            _loc3_.jump = API.player.movementAction == MovementAction.JUMP;
            API.client.requestTakeDamage(_loc3_);
            if(this.monster.mobInfo != null && this.monster.mobInfo.boss == 1 && !API.map.nowInCopy && !API.map.nowInZhanChang)
            {
               API.attackHandler.recordBossFight(this.monster);
            }
         }
      }
      
      protected function getTargetPos() : Point
      {
         return new Point(this.target.x,this.target.y - 30);
      }
      
      protected function tickEffect(param1:int) : void
      {
         if(Boolean(effect) && _movie.contains(effect))
         {
            effect.tick(param1);
            if(effect.actionEnd())
            {
               _movie.removeChild(effect);
            }
         }
      }
      
      protected function canBallAppear() : Boolean
      {
         var _loc1_:int = SkillDataTool.getBallAfter(skillId);
         if(_loc1_ == 0)
         {
            return effect.actionEnd();
         }
         return this.pastedTime > _loc1_;
      }
      
      override public function tick(param1:int) : void
      {
         if(!this.monster)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
         this.pastedTime += param1;
         this.tickEffect(param1);
         if(effect)
         {
            if(Boolean(this.target) && !this.isFired && this.canBallAppear())
            {
               this.isFired = true;
               _movie.addChild(ball);
            }
         }
         if((!ball || !ball.data) && this.attackAfter < this.pastedTime && !this.isAppliedDmg)
         {
            this.isAppliedDmg = true;
            this.applyDamage();
         }
         if(Boolean(this.target) && Boolean(ball) && _movie.contains(ball))
         {
            ball.tick(param1);
            this.ballMoveHandler(param1);
         }
         if(_movie.numChildren < 1 && this.isAppliedDmg)
         {
            EffectHandler.getInstance().remove(this);
         }
      }
      
      protected function ballMoveHandler(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc2_:int = speed * param1 / 1000 * (direction == Direction.LEFT ? -1 : 1);
         if(_loc2_ > 0 && ball.x >= this.target.x || _loc2_ < 0 && ball.x <= this.target.x)
         {
            this.applyDamage();
            _movie.removeChild(ball);
         }
         else
         {
            ball.x += _loc2_;
            _loc3_ = this.getTargetPos().y - ball.y;
            ball.y += _loc3_ / 10;
         }
      }
      
      public function applyDamage() : void
      {
         if(this.monster == null || this.monster.isDie || API.monsterHandler.monsters[this.monster.objectId] !== this.monster)
         {
            this.isAppliedDmg = true;
            return;
         }
         if(SkillDataTool.isSkillUseful(skillId))
         {
            return;
         }
         if(Boolean(this.skillInfo.mobs) && this.skillInfo.mobs.length > 0)
         {
            this.applyMobDamage();
         }
         if(this.skillInfo.players)
         {
            this.applyPlayerDamage();
         }
         this.isAppliedDmg = true;
      }
   }
}

