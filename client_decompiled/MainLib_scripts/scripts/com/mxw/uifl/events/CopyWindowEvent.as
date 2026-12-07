package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class CopyWindowEvent extends Event
   {
      
      public static const OPEN_COPY:String = "openCopy";
      
      public static const COMEIN_COPY:String = "comeinCopy";
      
      public static const COMEIN_COPY_BAILIAN:String = "comeinCopyBailian";
      
      public static const AGREE_COPY:String = "agreeCopy";
      
      public static var BGCOMPLETE:String = "bgComplete";
      
      public static var PRIZEBOX_ITEM:String = "prizeboxItem";
      
      public var copyId:int;
      
      public var item:Object;
      
      public var level:int;
      
      public var hard:int;
      
      public var agree:Boolean;
      
      public function CopyWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

