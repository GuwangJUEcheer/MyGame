package com.mxw.uifl.base.events
{
   import flash.events.Event;
   
   public class MSpriteEvent extends Event
   {
      
      public static const MSPRITE_DOWN:String = "mSpriteDown";
      
      public static const MSPRITE_UP:String = "mSpriteUp";
      
      public static const MSPRITE_MOVE:String = "mSpriteMove";
      
      public static const MSPRITE_OUT:String = "mSpriteOut";
      
      public static const MSPRITE_CLICK:String = "mSpriteClick";
      
      public static const MSPRITE_DOUBLE_CLICK:String = "mSpriteDoubleClick";
      
      public var onClickSkillAddBtn:Boolean;
      
      public var onClickfullBtn:Boolean;
      
      public var onClickSkillCellIcon:Boolean;
      
      public function MSpriteEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

