package com.mxw.skills.effects
{
   import flash.display.DisplayObject;
   
   public class EffectInfo
   {
      
      public var onStart:Function;
      
      public var target:DisplayObject;
      
      public var startX:Number;
      
      public var startY:Number;
      
      public var hasClassDefine:Boolean;
      
      public var type:String;
      
      public var onEnd:Function;
      
      public function EffectInfo(param1:String, param2:Number, param3:Number, param4:Function = null, param5:Function = null, param6:Boolean = true)
      {
         super();
         this.type = param1;
         this.startX = param2;
         this.startY = param3;
         this.hasClassDefine = param6;
      }
   }
}

