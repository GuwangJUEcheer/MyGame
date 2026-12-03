package com.mxw.uifl.events
{
   import com.mxw.common.data.GuaJiSettingInfoData;
   import flash.events.Event;
   
   public class GuaJiEvent extends Event
   {
      
      public static const START_GUAJI:String = "startGuaji";
      
      public static const STOP_GUAJI:String = "stopGuaji";
      
      public var settingInfo:GuaJiSettingInfoData;
      
      public function GuaJiEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

