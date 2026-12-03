package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class CharactorEvent extends Event
   {
      
      public static const SIGN_IN:String = "signIn";
      
      public static const SHOW_AUTO_DISTRIBUTE_DIALOG:String = "showAutoDistributeDialog";
      
      public static const AUTO_DISTRIBUTE:String = "autoDistribute";
      
      public static const ADD_HP:String = "addhp";
      
      public static const ADD_MP:String = "addmp";
      
      public static const ADD_STRENGTH:String = "addStrength";
      
      public static const ADD_DEXTERITY:String = "addDexterity";
      
      public static const ADD_INTELLIGENCE:String = "addIntelligence";
      
      public static const ADD_LUCK:String = "addLuck";
      
      public function CharactorEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

