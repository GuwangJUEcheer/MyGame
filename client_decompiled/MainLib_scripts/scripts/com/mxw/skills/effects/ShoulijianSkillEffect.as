package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.common.sound.SoundConstants;
   import com.mxw.data.AnQiDamageInfo;
   import com.mxw.data.AnQiDamageSubInfo;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Flag;
   import com.mxw.roles.Monster;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.skills.effects.hit.SkillHit;
   import com.mxw.skills.effects.hit.SkillHitHandler;
   import flash.display.MovieClip;
   
   public class ShoulijianSkillEffect extends AbstractSkillEffect
   {
      
      private var isInit_:Boolean = false;
      
      protected var _ballList:Array;
      
      protected var disParam:int = 30;
      
      public function ShoulijianSkillEffect(param1:AnQiDamageInfo)
      {
         var _loc2_:Array = null;
         var _loc4_:AnQiDamageSubInfo = null;
         var _loc5_:AnQiDamageSubInfo = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:Character = null;
         var _loc9_:FlyBall = null;
         var _loc10_:Monster = null;
         var _loc11_:Flag = null;
         super();
         _movie = new MovieClip();
         _loc2_ = param1.players;
         var _loc3_:Array = param1.mobs;
         this._ballList = [];
         character = API.characterHandler.getCharacter(param1.attacker_id);
         if(!character)
         {
            return;
         }
         skillId = int(Job0.SLJ_EFFECT + (int(param1.anqi_stage >= 8)) * 2);
         for each(_loc4_ in _loc2_)
         {
            _loc7_ = _loc4_.objectId;
            _loc8_ = API.characterHandler.getCharacter(_loc7_);
            if(_loc8_ != null)
            {
               _loc9_ = new FlyBall();
               _loc9_.ball = this.createBall();
               _loc9_.target = _loc8_;
               _loc9_.damage = _loc4_.damage;
               _loc9_.direction = character.direction == Direction.RIGHT ? 1 : -1;
               _loc9_.calculate();
               this._ballList.push(_loc9_);
               _movie.addChild(_loc9_.ball);
            }
         }
         for each(_loc5_ in _loc3_)
         {
            _loc7_ = _loc5_.objectId;
            _loc10_ = API.monsterHandler.monsters[_loc7_];
            if(_loc10_ != null)
            {
               if(_loc10_.spawnInfo.attackedByMob && _loc10_.inControl)
               {
                  return;
               }
               _loc9_ = new FlyBall();
               _loc9_.ball = this.createBall();
               _loc9_.target = _loc10_;
               _loc9_.damage = _loc5_.damage;
               _loc9_.direction = character.direction == Direction.RIGHT ? 1 : -1;
               _loc9_.calculate();
               this._ballList.push(_loc9_);
               _movie.addChild(_loc9_.ball);
            }
            else
            {
               _loc11_ = API.flagHandler.getFlag(_loc7_);
               if(_loc11_ != null)
               {
                  _loc9_ = new FlyBall();
                  _loc9_.ball = this.createBall();
                  _loc9_.target = _loc11_;
                  _loc9_.damage = _loc5_.damage;
                  _loc9_.direction = character.direction == Direction.RIGHT ? 1 : -1;
                  _loc9_.calculate();
                  this._ballList.push(_loc9_);
                  _movie.addChild(_loc9_.ball);
               }
            }
         }
         _loc6_ = SkillDataTool.getSLJName(param1.anqi_stage);
         character.player_addAttriChangeTip(_loc6_,0,false);
         if(character.objectId == API.player.objectId)
         {
            API.soundPlayer.play(SoundConstants.SOUND_SHOULIJIAN);
         }
         this.isInit_ = true;
      }
      
      protected function applyDamage(param1:AbstractLifeObject, param2:int) : void
      {
         var _loc3_:ITick = createHit(int(this.skillId * (int(this.skillId > 9200))));
         var _loc4_:SkillHit = new SkillHit(_loc3_);
         _loc4_.x = param1.x;
         _loc4_.y = param1.y + SkillDataTool.getHitPosYOffset(0);
         SkillHitHandler.getInstance().add(_loc4_);
         if(param1 is Flag)
         {
            return;
         }
         if(param1 is Monster)
         {
            API.monsterHandler.placeAggroAtPlayer((param1 as Monster).objectId);
         }
         (param1 as Object).player_addAttriChangeTip("",param2,false);
      }
      
      override protected function createBall() : FrameQueueAnimation
      {
         var _loc1_:FrameQueueAnimation = super.createBall();
         _loc1_.x = character.x;
         _loc1_.y = character.y;
         return _loc1_;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc5_:FlyBall = null;
         var _loc6_:FrameQueueAnimation = null;
         var _loc7_:AbstractLifeObject = null;
         if(!this.isInit_)
         {
            EffectHandler.getInstance().remove(this);
            return;
         }
         var _loc2_:int = int(this._ballList.length);
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this._ballList[_loc4_];
            if(_loc5_ != null)
            {
               _loc3_++;
               _loc6_ = _loc5_.ball;
               _loc7_ = _loc5_.target;
               _loc6_.tick(param1);
               _loc5_.applyAcc();
               _loc6_.x += _loc5_.crtSpeedX;
               _loc6_.y += _loc5_.crtSpeedY;
               if(_loc7_.isHitAway || GeomUtil.getDistance(_loc6_.x,_loc6_.y,_loc7_.x,_loc7_.y) <= FlyBall.MAX_SPEED * 4)
               {
                  if(_loc7_ != null)
                  {
                     this.applyDamage(_loc7_,_loc5_.damage);
                  }
                  _movie.removeChild(_loc6_);
                  this._ballList[_loc4_] = null;
               }
            }
            _loc4_++;
         }
         if(_loc3_ < 1)
         {
            EffectHandler.getInstance().remove(this);
         }
      }
   }
}

import com.mxw.common.gameCommon.display.FrameQueueAnimation;
import com.mxw.roles.AbstractLifeObject;

class FlyBall
{
   
   public static var MAX_SPEED:int = 16;
   
   public static var ACC:int = 6;
   
   public var ball:FrameQueueAnimation;
   
   public var damage:int;
   
   public var target:AbstractLifeObject;
   
   public var crtSpeedX:int;
   
   public var crtSpeedY:int;
   
   public var accY:int;
   
   public var accX:int;
   
   public var direction:int = 1;
   
   public function FlyBall()
   {
      super();
   }
   
   public function calculate() : void
   {
      this.crtSpeedX = MAX_SPEED * this.direction;
      this.crtSpeedY = -MAX_SPEED;
   }
   
   public function applyAcc() : void
   {
      var _loc1_:Number = this.target.x - this.ball.x;
      var _loc2_:Number = this.target.y - this.ball.y;
      var _loc3_:Number = Math.sqrt(_loc1_ * _loc1_ + _loc2_ * _loc2_);
      this.accX = ACC * _loc1_ / _loc3_;
      this.accY = ACC * _loc2_ / _loc3_;
      this.crtSpeedX += this.accX;
      this.crtSpeedY += this.accY;
      if(this.crtSpeedX > MAX_SPEED)
      {
         this.crtSpeedX = MAX_SPEED;
      }
      if(this.crtSpeedX < -MAX_SPEED)
      {
         this.crtSpeedX = -MAX_SPEED;
      }
      if(this.crtSpeedY < -MAX_SPEED)
      {
         this.crtSpeedY = -MAX_SPEED;
      }
      if(this.crtSpeedY < -MAX_SPEED)
      {
         this.crtSpeedY = -MAX_SPEED;
      }
   }
}
