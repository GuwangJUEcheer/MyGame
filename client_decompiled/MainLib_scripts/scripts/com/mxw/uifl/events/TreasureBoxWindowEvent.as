package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class TreasureBoxWindowEvent extends Event
   {
      
      public static const XIANSHI_BAOBEI:String = "xianshiBaobei";
      
      public static const START:String = "kaishi";
      
      public static const LING_QU:String = "lingQu";
      
      public static const XUNBAO:String = "xunBao";
      
      public var _position:int;
      
      public var _type:int;
      
      public function TreasureBoxWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

