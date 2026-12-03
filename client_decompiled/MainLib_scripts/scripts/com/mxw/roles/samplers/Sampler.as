package com.mxw.roles.samplers
{
   import com.mxw.common.API;
   import com.mxw.data.movement.AbsoluteLifeMovement;
   import com.mxw.data.movement.MovementList;
   import com.mxw.data.movement.MovementType;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Invalidation;
   import com.mxw.roles.enums.Flags;
   import com.mxw.roles.enums.MovementAction;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class Sampler
   {
      
      protected static const SAMPLE_TIME:int = 5000;
      
      protected var _lifeObject:AbstractLifeObject;
      
      protected var _pastSampleTime:int = 0;
      
      protected var _movementList:MovementList = new MovementList();
      
      protected var _lastTimer:int = 0;
      
      protected var _lastSampleX:int;
      
      protected var _lastSampleY:int;
      
      public function Sampler()
      {
         super();
      }
      
      public function sampleJumpUpMovement() : void
      {
      }
      
      public function get character() : AbstractLifeObject
      {
         return this._lifeObject;
      }
      
      public function set character(param1:AbstractLifeObject) : void
      {
         this._lifeObject = param1;
      }
      
      public function sampleMovement(param1:Boolean = false) : void
      {
         var _loc2_:AbsoluteLifeMovement = null;
         var _loc3_:int = getTimer();
         var _loc4_:int = this._lastTimer == 0 ? 0 : int(_loc3_ - this._lastTimer);
         if(this._lastTimer == 0 || _loc4_ >= 100 || param1)
         {
            if(this._lifeObject.status != -1)
            {
               _loc2_ = new AbsoluteLifeMovement(MovementType.NORMAL,new Point(this._lifeObject.x,this._lifeObject.y),_loc4_,this._lifeObject.status);
               this._lastSampleX = this._lifeObject.x;
               this._lastSampleY = this._lifeObject.y;
               _loc2_.pixelsPerSecond = this._lifeObject.velocity.clone();
               _loc2_.flag = Flags.flags2int(this._lifeObject.climbing,this._lifeObject.grounded,false);
               _loc2_.foothold = this._lifeObject.currFootholdId;
               this._movementList.push(_loc2_);
               this._lastTimer = _loc3_;
               if(param1 || this._movementList.length >= 1)
               {
                  if(API.client)
                  {
                     this.sendMovement(this._movementList);
                  }
                  this._movementList.splice(0,this._movementList.length);
                  this._lastTimer = 0;
               }
            }
         }
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:Boolean = false;
         if(this.character.isInvalid(Invalidation.DIRECTION,Invalidation.ACTION,Invalidation.MOVEMENT_ACTION,Invalidation.POSITION,Invalidation.VELOCITY))
         {
            _loc2_ = true;
         }
         if(this.character.movementAction == MovementAction.JUMP && !this.character.isInvalid(Invalidation.MOVEMENT_ACTION,Invalidation.ACTION,Invalidation.MOVEMENT_ACTION,Invalidation.POSITION) && this.character.isInvalid(Invalidation.VELOCITY))
         {
            _loc2_ = false;
         }
         if(_loc2_)
         {
            this.sampleMovement(true);
            this.character.validate();
         }
      }
      
      protected function sendMovement(param1:MovementList) : void
      {
         API.client.requestMovePlayer(0,API.map.data.id,this._movementList);
      }
   }
}

