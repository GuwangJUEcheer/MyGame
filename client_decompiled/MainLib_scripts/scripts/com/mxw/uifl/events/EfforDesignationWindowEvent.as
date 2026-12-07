package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class EfforDesignationWindowEvent extends Event
   {
      
      public static const USE_DESIGNATION:String = "useDesignation";
      
      public static const HIDE_DESIGNATION:String = "hideDesignation";
      
      public static const REFURBISH:String = "refurbish";
      
      public static const SEARCH_EFFOR:String = "searchEffor";
      
      public static const YIWANCHENG_EFFOR:String = "yiwanchengEffor";
      
      public var startIndex:int;
      
      public var _tyep:int;
      
      public var designation:String;
      
      public var endIndex:int;
      
      public var tabid:int;
      
      public function EfforDesignationWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

