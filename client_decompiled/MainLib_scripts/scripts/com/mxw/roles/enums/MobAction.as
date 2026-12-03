package com.mxw.roles.enums
{
   public class MobAction
   {
      
      public static var ActionName:Array = [null,"stand","jump","move","fly","chase","hit1","miss","die1","die2","dieF","moveBack",null,null,null,null,null,null,null,null,"regen","regen1","regen2",null,null,null,null,null,null,null,"attack1","attack2","attack3","attack4","attack5","attack6","attack7","attack8","attack9","attack10",null,null,null,null,null,null,null,null,null,null,"skill1","skill2","skill3","skill4","skill5","skill6","skill7","skill8","skill9","skill10","skill16"];
      
      public static const stand:int = 1;
      
      public static const jump:int = Action.jump;
      
      public static const move:int = 3;
      
      public static const fly:int = 4;
      
      public static const chase:int = 5;
      
      public static const hit1:int = 6;
      
      public static const miss:int = 7;
      
      public static const die1:int = 8;
      
      public static const die2:int = 9;
      
      public static const dieF:int = 10;
      
      public static const regen:int = 20;
      
      public static const regen1:int = 21;
      
      public static const regen2:int = 22;
      
      public static const attack1:int = 30;
      
      public static const attack2:int = 31;
      
      public static const attack3:int = 32;
      
      public static const attack4:int = 33;
      
      public static const attack5:int = 34;
      
      public static const attack6:int = 35;
      
      public static const attack7:int = 36;
      
      public static const attack8:int = 37;
      
      public static const attack9:int = 38;
      
      public static const attack10:int = 39;
      
      public static const skill1:int = 50;
      
      public static const skill2:int = 51;
      
      public static const skill3:int = 52;
      
      public static const skill4:int = 53;
      
      public static const skill5:int = 54;
      
      public static const skill6:int = 55;
      
      public static const skill7:int = 56;
      
      public static const skill8:int = 57;
      
      public static const skill9:int = 58;
      
      public static const skill10:int = 59;
      
      public static const skill16:int = 60;
      
      public function MobAction()
      {
         super();
      }
      
      public static function isAttack(param1:*) : Boolean
      {
         var _loc2_:String = null;
         if(param1 is int)
         {
            _loc2_ = MobAction.ActionName[param1];
         }
         else
         {
            if(!(param1 is String))
            {
               throw new Error("不能传递int和string以外的类型");
            }
            _loc2_ = param1;
         }
         return _loc2_.slice(0,6) == "attack";
      }
   }
}

