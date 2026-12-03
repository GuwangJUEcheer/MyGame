package com.mxw.roles.enums
{
   public class Action
   {
      
      public static const ActionName:Array = [null,"stand","jump","walk","ladder","rope","alert","sit0","sit1","hit","dead","attack","stab1","stab2","stab3"];
      
      public static const stand:int = 1;
      
      public static const jump:int = 2;
      
      public static const walk:int = 3;
      
      public static const ladder:int = 4;
      
      public static const rope:int = 5;
      
      public static const alert:int = 6;
      
      public static const sit0:int = 7;
      
      public static const sit1:int = 8;
      
      public static const hit:int = 9;
      
      public static const dead:int = 10;
      
      public static const attack:int = 11;
      
      public static const stab1:int = 12;
      
      public static const stab2:int = 13;
      
      public static const stab3:int = 14;
      
      private static const weaponAttackActions:Array = [[attack]];
      
      public function Action()
      {
         super();
      }
      
      public static function getActionsByWeaponAttack(param1:int, param2:String = "swing") : Array
      {
         return weaponAttackActions[0];
      }
      
      public static function isAttack(param1:int) : Boolean
      {
         return param1 == attack || param1 == stab1 || param1 == stab2 || param1 == stab3;
      }
      
      public static function isActionAttack(param1:int) : Boolean
      {
         return param1 == attack;
      }
   }
}

