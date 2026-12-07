package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class GuwanshoujiWindowEvent extends Event
   {
      
      public static const LEVELINFO:String = "levelInfo";
      
      public static const NODEINFO:String = "nodeInfo";
      
      public static const COMMITITEM:String = "commitItem";
      
      public static const GAIN:String = "gain";
      
      public var node:int;
      
      public var level:int;
      
      public function GuwanshoujiWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

