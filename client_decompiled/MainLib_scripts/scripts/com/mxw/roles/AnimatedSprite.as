package com.mxw.roles
{
   import com.mxw.common.gameCommon.display.Animation;
   import flash.display.MovieClip;
   
   public class AnimatedSprite extends MovieClip
   {
      
      protected var animation:Animation;
      
      public var pause:Boolean = false;
      
      public function AnimatedSprite()
      {
         super();
         this.createAnimation();
      }
      
      public function stopAnimation() : void
      {
         this.animation.stop();
      }
      
      public function get flipable() : Boolean
      {
         return this.animation.flipable;
      }
      
      public function tickAnimation(param1:int) : void
      {
         if(this.pause)
         {
            return;
         }
         if(visible)
         {
            this.animation.tick(param1);
         }
      }
      
      public function get frame() : int
      {
         return this.animation.frame;
      }
      
      public function set flipable(param1:Boolean) : void
      {
         this.animation.flipable = param1;
      }
      
      protected function createAnimation() : void
      {
      }
      
      public function hasReachedAnimationEnd() : Boolean
      {
         return this.animation.actionEnd();
      }
      
      public function resumeAnimation() : void
      {
         this.animation.resume();
      }
      
      protected function setAction(param1:Number, param2:Boolean = true, param3:Boolean = true, param4:Boolean = false) : void
      {
         this.animation.setAction(param1,param3,param4);
      }
      
      public function set frame(param1:int) : void
      {
         this.animation.frame = param1;
      }
      
      public function get action() : Number
      {
         return this.animation.action;
      }
      
      public function set direction(param1:Number) : void
      {
         this.animation.direction = param1;
      }
      
      public function get direction() : Number
      {
         return this.animation.direction;
      }
   }
}

