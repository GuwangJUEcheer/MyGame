package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class BiGuanWindowEvent extends Event
   {
      
      public static const BIGUAN_GAIN:String = "biguanGain";
      
      public static const BIGUAN_GAIN_LINGQU:String = "biguanGainLingqu";
      
      public var useDouble:Boolean;
      
      public function BiGuanWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

