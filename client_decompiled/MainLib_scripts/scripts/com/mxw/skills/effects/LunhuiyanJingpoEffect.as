package com.mxw.skills.effects
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public class LunhuiyanJingpoEffect implements IEffect
   {
      
      private var _movie:Sprite;
      
      protected var _ballList:Array;
      
      public function LunhuiyanJingpoEffect(param1:int, param2:int)
      {
         var _loc5_:int = 0;
         var _loc6_:FlyBall = null;
         super();
         this._movie = new MovieClip();
         this._ballList = [];
         var _loc3_:AbstractLifeObject = API.monsterHandler.monsters[param1];
         if(!_loc3_)
         {
            _loc3_ = API.characterHandler.getCharacter(param1);
         }
         var _loc4_:Character = API.characterHandler.getCharacter(param2);
         if(Boolean(_loc3_) && Boolean(_loc4_))
         {
            _loc5_ = 0;
            while(_loc5_ < 3)
            {
               _loc6_ = new FlyBall();
               _loc6_.ball = this.createBall(_loc3_);
               _loc6_.target = _loc4_;
               _loc6_.calculate();
               this._ballList.push(_loc6_);
               this._movie.addChild(_loc6_.ball);
               _loc5_++;
            }
            EffectHandler.getInstance().add(this);
         }
      }
      
      protected function createBall(param1:AbstractLifeObject) : FrameQueueAnimation
      {
         var _loc3_:FrameQueueAnimation = null;
         var _loc2_:Object = SkillDataTool.getBallObejct(Job0.SLJ_EFFECT2,1);
         _loc3_ = new FrameQueueAnimation(true);
         _loc3_.data = _loc2_;
         _loc3_.x = param1.x;
         _loc3_.y = param1.y;
         return _loc3_;
      }
      
      public function tick(param1:int) : void
      {
         var _loc5_:FlyBall = null;
         var _loc6_:FrameQueueAnimation = null;
         var _loc7_:AbstractLifeObject = null;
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
               if(GeomUtil.getDistance(_loc6_.x,_loc6_.y,_loc7_.x,_loc7_.y) <= FlyBall.MAX_SPEED * 4)
               {
                  this._movie.removeChild(_loc6_);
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
      
      public function get movieDO() : DisplayObjectContainer
      {
         return this._movie;
      }
   }
}

import com.mxw.common.gameCommon.display.FrameQueueAnimation;
import com.mxw.roles.AbstractLifeObject;

class FlyBall
{
   
   public static var MAX_SPEED:int = 8;
   
   public static var ACC:int = 4;
   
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
      this.crtSpeedX = MAX_SPEED * Math.random() * 2 - 1;
      this.crtSpeedY = -MAX_SPEED * Math.random() * 2 - 1;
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
