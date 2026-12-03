package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class ShopWindowEvent extends Event
   {
      
      public static const BUY_ITEM:String = "buyItem";
      
      public static const SELL_ITEM:String = "sellItem";
      
      public static const ETC_XIULI:String = "etc_xiuli";
      
      public var repairType:int;
      
      public var data:Object;
      
      public var category:int;
      
      public var count:int = 1;
      
      public var id:int;
      
      public var slot:int = 0;
      
      public function ShopWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

