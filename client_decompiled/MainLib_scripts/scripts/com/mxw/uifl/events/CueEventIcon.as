package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class CueEventIcon extends Event
   {
      
      public static var ZHAN_CAOZHIJIAN:String = "zhancaozhijian";
      
      public static var ZHAN_LINGDANG:String = "zhanlingdang";
      
      public static var ZHAN_RENSHUSHILIAN:String = "zhanrenshushilian";
      
      public static var ZHAN_FAMILYBOSS:String = "zhanfamilyboss";
      
      public static var ACTIVETY_OLDPLAYER:String = "activityoldplayer";
      
      public static var MUYE_BATTLE:String = "muyebattle";
      
      public static var HUSONG_ICON:String = "husongicon";
      
      public static var JUEDOU_ICON:String = "juedouicon";
      
      public static var CHUNJIEHUODONG_ICON:String = "chunjiehuodong";
      
      public static var TWEEN_ONCOMPLETE:String = "tweenoncomplete";
      
      public static var KUAFUCHARGE_ICON:String = "kuafucharge";
      
      public var data:Object;
      
      public function CueEventIcon(param1:String, param2:Object, param3:Boolean = true, param4:Boolean = false)
      {
         this.data = param2;
         super(param1,param3,param4);
      }
   }
}

