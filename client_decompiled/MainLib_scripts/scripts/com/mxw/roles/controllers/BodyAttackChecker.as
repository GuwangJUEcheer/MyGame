package com.mxw.roles.controllers
{
   import com.mxw.common.API;
   import com.mxw.roles.Character;
   import com.mxw.roles.Monster;
   import flash.utils.Dictionary;
   
   public class BodyAttackChecker extends AbstractController
   {
      
      private var tickBodyAttackInterval:int = 1000;
      
      private var attactedInterval:int = 3000;
      
      private var tickBodyAttackPastTime:int = 0;
      
      private var attactedPastTime:int = 0;
      
      public function BodyAttackChecker()
      {
         super();
      }
      
      private function checkBodyAttack() : Boolean
      {
         var _loc2_:Monster = null;
         var _loc1_:Dictionary = API.monsterHandler.monsters;
         return false;
      }
      
      override public function tick(param1:int) : void
      {
         this.tickBodyAttackPastTime += param1;
         if(this.tickBodyAttackPastTime > this.tickBodyAttackInterval)
         {
            this.attactedPastTime += this.tickBodyAttackPastTime;
            if(this.attactedPastTime > this.attactedInterval)
            {
               if(this.checkBodyAttack())
               {
                  this.attactedPastTime = 0;
               }
            }
            if(!(target as Character).isHit)
            {
               this.checkBodyAttack();
            }
            this.tickBodyAttackPastTime = 0;
         }
      }
   }
}

