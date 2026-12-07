package com.mxw.common.gameCommon.managers
{
   import flash.events.Event;
   
   public class ResourceManagerEvent extends Event
   {
      
      public static const ONE_BYTES_COMPLETE:String = "bytesComplete";
      
      public static const ONE_COMPLETE:String = "partComplete";
      
      public static const ONE_ERROR:String = "partError";
      
      public static const ONE_PROGRESS:String = "partProgress";
      
      public var data:*;
      
      public var resource:Resource;
      
      public function ResourceManagerEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override public function toString() : String
      {
         return formatToString("ResourceManagerEvent","type","bubbles","cancelable");
      }
      
      override public function clone() : Event
      {
         var _loc1_:ResourceManagerEvent = new ResourceManagerEvent(type,bubbles,cancelable);
         _loc1_.resource = this.resource;
         _loc1_.data = this.data;
         return _loc1_;
      }
   }
}

