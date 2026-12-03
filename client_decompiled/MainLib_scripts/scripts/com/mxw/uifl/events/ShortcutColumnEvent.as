package com.mxw.uifl.events
{
   import flash.events.Event;
   import flash.utils.Dictionary;
   
   public class ShortcutColumnEvent extends Event
   {
      
      public static const DRAG_SHORTCUT_KEY:String = "dragShortcutKey";
      
      public static const SET_DEFAULT_SKILL:String = "setDefaultSkill";
      
      public static const SET_PET_DEFAULT_SKILL:String = "setPetDefaultSkill";
      
      public var data:Dictionary;
      
      public var skillId:int;
      
      public function ShortcutColumnEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

