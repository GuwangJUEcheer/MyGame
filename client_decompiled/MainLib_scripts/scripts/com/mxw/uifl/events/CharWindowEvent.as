package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class CharWindowEvent extends Event
   {
      
      public static const CONFIRM_DISTRIBUTE:String = "confirmDistribute";
      
      public static const UNEQUIP:String = "unequip";
      
      public static const STARTMOVE:String = "startmove";
      
      public var charName:String;
      
      public var src:int;
      
      public var dst:int;
      
      public var distributeData:Object;
      
      public var charId:int;
      
      public var stage:int;
      
      public function CharWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

