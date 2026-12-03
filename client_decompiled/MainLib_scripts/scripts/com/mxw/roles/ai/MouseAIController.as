package com.mxw.roles.ai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Monster;
   import com.mxw.roles.controllers.AbstractController;
   import com.mxw.roles.enums.MobAction;
   
   public class MouseAIController extends AbstractController
   {
      
      public const INTERVAL:int = 3000;
      
      protected var _monster:Monster;
      
      public var stopTime:int;
      
      public function MouseAIController()
      {
         super();
      }
      
      override public function tickEnd(param1:int) : void
      {
         if(!this._monster.pathHandler.isPathing && this._monster.movementAction == MobAction.jump && Boolean(this._monster.currFoothold))
         {
            this._monster.movementAction = MobAction.stand;
            this._monster.setVelocity({
               "x":0,
               "y":0
            });
         }
      }
      
      public function stopAI() : void
      {
         this._monster.AIStop = true;
         if(this._monster.pathHandler != null)
         {
            this._monster.pathHandler.isPathing = false;
         }
      }
      
      override public function set target(param1:AbstractLifeObject) : void
      {
         super.target = param1;
         this._monster = param1 as Monster;
      }
      
      public function pathToRandomPoint() : void
      {
         var _loc1_:int = MathAD.rnd(API.map.leftUsefulX,API.map.rightUsefulX);
         var _loc2_:int = MathAD.rnd(-2000,2000);
         this._monster.pathHandler.pathFind({
            "x":_loc1_,
            "y":_loc2_
         });
      }
      
      override public function tick(param1:int) : void
      {
         if(this._monster.AIStop)
         {
            return;
         }
         if(this._monster.buff_stun)
         {
            this._monster.setVelocity({"x":0});
            this._monster.pathHandler.isPathing = false;
            this._monster.movementAction = MobAction.stand;
            return;
         }
         if(!this._monster.pathHandler.isPathing)
         {
            this.stopTime += param1;
            if(this._monster.movementAction != MobAction.stand)
            {
               this._monster.movementAction = MobAction.stand;
            }
            if(this.stopTime > this.INTERVAL)
            {
               this.stopTime = 0;
               this.pathToRandomPoint();
            }
         }
      }
   }
}

