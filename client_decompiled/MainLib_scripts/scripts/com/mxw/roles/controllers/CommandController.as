package com.mxw.roles.controllers
{
   import com.mxw.data.movement.AbsoluteLifeMovement;
   import com.mxw.data.movement.AbstractLifeMovement;
   import com.mxw.data.movement.MovementType;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.Flags;
   import flash.utils.getTimer;
   
   public class CommandController extends AbstractController
   {
      
      protected var _lastTime:int = 0;
      
      protected var _remainingTime:int = 0;
      
      protected var _movements:Array = [];
      
      public function CommandController()
      {
         super();
      }
      
      public function addMovements(param1:Array) : void
      {
         this._movements = this._movements.concat(param1);
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:AbstractLifeMovement = null;
         var _loc4_:AbsoluteLifeMovement = null;
         var _loc5_:Object = null;
         while(this._movements.length > 0)
         {
            _loc2_ = getTimer();
            _loc3_ = this._movements[0] as AbstractLifeMovement;
            if(!(this._lastTime == 0 || _loc3_.duration == 0 || _loc2_ - this._lastTime + this._remainingTime >= _loc3_.duration))
            {
               this._lastTime = 0;
               break;
            }
            this._remainingTime = _loc2_ - this._lastTime + this._remainingTime - _loc3_.duration;
            _loc3_ = this._movements[0];
            _target.x = _loc3_.position.x;
            if(_target is Character)
            {
               if((_target as Character).healPartnerId == 0)
               {
                  _target.y = _loc3_.position.y;
               }
            }
            else
            {
               _target.y = _loc3_.position.y;
            }
            if(_loc3_.type == MovementType.NORMAL)
            {
               _loc4_ = _loc3_ as AbsoluteLifeMovement;
               _target.setVelocity(_loc4_.pixelsPerSecond);
               _target.status = _loc4_.newState;
               _loc5_ = Flags.int2flags(_loc4_.flag);
               _target.climbing = _loc5_.climbing;
               _target.grounded = _loc5_.grounded;
               _target.currFootholdId = _loc4_.foothold;
            }
            this._movements.shift();
            this._lastTime = _loc2_;
         }
      }
   }
}

