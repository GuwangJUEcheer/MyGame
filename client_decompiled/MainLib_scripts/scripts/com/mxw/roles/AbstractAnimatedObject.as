package com.mxw.roles
{
   public class AbstractAnimatedObject extends AnimatedSprite
   {
      
      protected var invalidHash:Object = {};
      
      public var isDebug:Boolean = false;
      
      private var _objectId:Number;
      
      public function AbstractAnimatedObject()
      {
         super();
      }
      
      override public function tickAnimation(param1:int) : void
      {
         super.tickAnimation(param1);
      }
      
      public function isInvalid(param1:String, ... rest) : Boolean
      {
         if(Boolean(this.invalidHash[param1]) || Boolean(this.invalidHash[Invalidation.ALL]))
         {
            return true;
         }
         while(rest.length > 0)
         {
            if(this.invalidHash[rest.pop()])
            {
               return true;
            }
         }
         return false;
      }
      
      public function set objectId(param1:Number) : void
      {
         this._objectId = param1;
      }
      
      public function validate() : void
      {
         this.invalidHash = {};
      }
      
      override protected function setAction(param1:Number, param2:Boolean = true, param3:Boolean = true, param4:Boolean = false) : void
      {
         super.setAction(param1,param2,param3,param4);
      }
      
      public function get objectId() : Number
      {
         return this._objectId;
      }
      
      public function invalidate(param1:String = "all") : void
      {
         this.invalidHash[param1] = true;
      }
      
      public function noinvalidate(param1:String = "all") : void
      {
         this.invalidHash[param1] = false;
      }
      
      override public function set direction(param1:Number) : void
      {
         if(direction == param1)
         {
            return;
         }
         this.invalidate(Invalidation.DIRECTION);
         super.direction = param1;
      }
   }
}

