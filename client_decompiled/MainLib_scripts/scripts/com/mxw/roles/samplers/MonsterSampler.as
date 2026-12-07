package com.mxw.roles.samplers
{
   import com.mxw.common.API;
   import com.mxw.data.MoveMonsterInfo;
   import com.mxw.data.movement.AbsoluteLifeMovement;
   import com.mxw.data.movement.MovementType;
   import com.mxw.roles.Invalidation;
   import com.mxw.roles.enums.Flags;
   import com.mxw.roles.enums.MobAction;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class MonsterSampler extends Sampler
   {
      
      private static var MoveId:int = 0;
      
      private var _prevSampleX:int;
      
      private var _prevSampleY:int;
      
      public function MonsterSampler()
      {
         super();
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Boolean = false;
         if(character.isInvalid(Invalidation.DIRECTION,Invalidation.ACTION,Invalidation.MOVEMENT_ACTION,Invalidation.POSITION,Invalidation.VELOCITY))
         {
            _loc2_ = true;
         }
         if(character.movementAction == MobAction.jump && !character.isInvalid(Invalidation.MOVEMENT_ACTION,Invalidation.ACTION,Invalidation.MOVEMENT_ACTION,Invalidation.POSITION) && character.isInvalid(Invalidation.VELOCITY))
         {
            _loc2_ = false;
         }
         if(_loc2_)
         {
            this.sampleMovement(true);
            character.validate();
         }
      }
      
      override public function sampleMovement(param1:Boolean = false) : void
      {
         var _loc2_:AbsoluteLifeMovement = null;
         var _loc5_:MoveMonsterInfo = null;
         var _loc3_:int = getTimer();
         var _loc4_:int = _lastTimer == 0 ? 0 : int(_loc3_ - _lastTimer);
         if(_lastTimer == 0 || _loc4_ >= 100 || param1)
         {
            if(_lifeObject.status != -1)
            {
               _loc2_ = new AbsoluteLifeMovement(MovementType.NORMAL,new Point(_lifeObject.x,_lifeObject.y),_loc4_,_lifeObject.status);
               this._prevSampleX = _lifeObject.x;
               this._prevSampleY = _lifeObject.y;
               _loc2_.pixelsPerSecond = _lifeObject.velocity.clone();
               _loc2_.flag = Flags.flags2int(_lifeObject.climbing,_lifeObject.grounded,false);
               _loc2_.foothold = _lifeObject.currFootholdId;
               _movementList.push(_loc2_);
               _lastTimer = _loc3_;
               if(param1 || _movementList.length >= 1)
               {
                  _loc5_ = new MoveMonsterInfo();
                  _loc5_.objectId = _lifeObject.objectId;
                  _loc5_.moveId = MoveId;
                  var _loc7_:int = int(MoveId + 1);
                  MoveId = _loc7_;
                  _loc5_.action = _loc5_.extraData = 0;
                  _loc5_.startPosition = new Point();
                  _loc5_.movements = _movementList;
                  if(API.client)
                  {
                     API.client.requestMoveMonster(_loc5_);
                  }
                  _movementList.splice(0,_movementList.length);
                  _lastTimer = 0;
               }
            }
         }
      }
   }
}

