package com.mxw.roles.enums
{
   public class ActionPet
   {
      
      public static const stand0:int = 20;
      
      public static const stand1:int = 21;
      
      public static const jump:int = Action.jump;
      
      public static const move:int = 23;
      
      public static const hang:int = 24;
      
      public static const attack:int = 25;
      
      public static const fly:int = 26;
      
      private static const ActionName:Array = ["stand0","stand0","jump","move","hang","attack","fly"];
      
      public function ActionPet()
      {
         super();
      }
      
      public static function getActClass(param1:int) : String
      {
         if(param1 > 10)
         {
            return ActionName[param1 - 20];
         }
         return ActionName[param1];
      }
      
      public static function isSkillAct(param1:int) : Boolean
      {
         if(param1 == 25)
         {
            return true;
         }
         return false;
      }
   }
}

