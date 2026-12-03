package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class RankWindowEvent extends Event
   {
      
      public static const PRAISE:String = "praise";
      
      public static const BI_SHI:String = "biShi";
      
      public static const REQUEST_LIST:String = "rankRequestList";
      
      public static const REQUEST_CHAR_SIMPLE_INFO:String = "requestCharSimpleInfo";
      
      public static const REQUEST_FOREIGN_PET_INFO:String = "requestForeignPetInfo";
      
      public var category:int;
      
      public var indexEnd:int;
      
      public var charId:int;
      
      public var indexBegin:int;
      
      public var petUid:Number;
      
      public var isJiangHu:Boolean;
      
      public function RankWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

