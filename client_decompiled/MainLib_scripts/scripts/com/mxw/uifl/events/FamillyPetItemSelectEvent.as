package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class FamillyPetItemSelectEvent extends Event
   {
      
      public static const FamillyPetItemSelect:String = "FamillyPetItemSelect";
      
      public var index:int;
      
      public function FamillyPetItemSelectEvent(param1:String, param2:int, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.index = param2;
      }
      
      override public function clone() : Event
      {
         return new FamillyPetItemSelectEvent(type,this.index,bubbles,cancelable);
      }
   }
}

