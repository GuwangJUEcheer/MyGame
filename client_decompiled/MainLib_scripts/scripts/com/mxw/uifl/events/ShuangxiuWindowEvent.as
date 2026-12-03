package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class ShuangxiuWindowEvent extends Event
   {
      
      public static const DAKAI_SHUANGXIU_WINDOW:String = "dakaiShuangxiuMianban";
      
      public static const KAISHI_SHUANGXIU:String = "kaishi_shuangxiu";
      
      public static const TONGYI_SHUANGXIU:String = "tongyiShaungxiu";
      
      public static const QUXIAO_SHUANGXIU:String = "quxiaoShuangxiu";
      
      public var partnerId:int;
      
      public function ShuangxiuWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

