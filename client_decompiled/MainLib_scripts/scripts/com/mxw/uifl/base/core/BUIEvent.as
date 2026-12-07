package com.mxw.uifl.base.core
{
   import flash.events.Event;
   
   public class BUIEvent extends Event
   {
      
      public static const SIZE_CHANGE:String = "sizeChange";
      
      public static const POSITION_CHANGE:String = "positionChange";
      
      public var data:Object;
      
      public function BUIEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override public function clone() : Event
      {
         var _loc1_:BUIEvent = new BUIEvent(type,bubbles,cancelable);
         _loc1_.data = this.data;
         return _loc1_;
      }
      
      override public function toString() : String
      {
         return formatToString("BUIEvent","type","bubbles","cancelable");
      }
   }
}

