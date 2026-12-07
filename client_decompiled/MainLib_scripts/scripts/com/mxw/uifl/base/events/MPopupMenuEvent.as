package com.mxw.uifl.base.events
{
   import flash.events.Event;
   
   public class MPopupMenuEvent extends Event
   {
      
      public static const UI_MENU_ITEM_CLICK:String = "menuItemClick";
      
      public var itemText:String;
      
      public var index:int;
      
      public var object:Object;
      
      public function MPopupMenuEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

