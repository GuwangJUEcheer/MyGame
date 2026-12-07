package com.mxw.uifl.events
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class UIMainEvent extends Event
   {
      
      public static const UI_CREATE_TRANSPARENT_SPRITE:String = "createTransparentSprite";
      
      public static const UI_REMOVE_TRANSPARENT_SPRITE:String = "removeTransparentSprite";
      
      public static const UI_REMOVE_ITEM_INFO_WINDOW:String = "removeItemInfoWindow";
      
      public static const ENTER_CASH_SHOP:String = "enterCashShop";
      
      public static const ADD_EVENT:String = "addEvent";
      
      public static const REMOVE_EVENT:String = "removeEvent";
      
      public static const dispatcher:EventDispatcher = new EventDispatcher();
      
      public var uiComponent:*;
      
      public var data:Object;
      
      public var win:String = "";
      
      public function UIMainEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

