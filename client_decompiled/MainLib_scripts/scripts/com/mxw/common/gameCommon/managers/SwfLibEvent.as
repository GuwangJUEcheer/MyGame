package com.mxw.common.gameCommon.managers
{
   import flash.events.Event;
   
   public class SwfLibEvent extends Event
   {
      
      public static const SWF_COMPLETE:String = "swfComplete";
      
      public static const SWF_ERROR:String = "swfError";
      
      public static const SWF_PROGRESS:String = "swfProgress";
      
      private var _data:Object;
      
      private var _swfUrl:String;
      
      public function SwfLibEvent(param1:String, param2:String, param3:Boolean = false, param4:Boolean = false)
      {
         this._swfUrl = param2;
         super(param1,param3,param4);
      }
      
      public function set data(param1:Object) : void
      {
         this._data = param1;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function get swfUrl() : String
      {
         return this._swfUrl;
      }
   }
}

