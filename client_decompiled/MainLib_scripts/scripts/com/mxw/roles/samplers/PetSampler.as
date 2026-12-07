package com.mxw.roles.samplers
{
   import com.mxw.common.API;
   import com.mxw.data.movement.AbsoluteLifeMovement;
   import com.mxw.data.movement.MovementList;
   import com.mxw.data.movement.MovementType;
   import com.mxw.data.pet.MovePetInfo;
   import com.mxw.roles.Invalidation;
   import com.mxw.roles.Pet;
   import com.mxw.roles.enums.Flags;
   import com.mxw.roles.enums.MovementAction;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class PetSampler extends Sampler
   {
      
      public function PetSampler()
      {
         super();
      }
      
      override public function sampleMovement(param1:Boolean = false) : void
      {
         var _loc2_:AbsoluteLifeMovement = null;
         var _loc3_:int = getTimer();
         var _loc4_:int = _lastTimer == 0 ? 0 : int(_loc3_ - _lastTimer);
         if(_lastTimer == 0 || _loc4_ >= 100 || param1)
         {
            if(_lifeObject.status != -1)
            {
               _loc2_ = new AbsoluteLifeMovement(MovementType.NORMAL,new Point(_lifeObject.x,_lifeObject.y),_loc4_,_lifeObject.status);
               _lastSampleX = _lifeObject.x;
               _lastSampleY = _lifeObject.y;
               _loc2_.pixelsPerSecond = _lifeObject.velocity.clone();
               _loc2_.flag = Flags.flags2int(_lifeObject.climbing,_lifeObject.grounded,false);
               _loc2_.foothold = _lifeObject.currFootholdId;
               _movementList.push(_loc2_);
               _lastTimer = _loc3_;
               if(param1 || _movementList.length >= 1)
               {
                  if(API.client)
                  {
                     this.sendMovement(_movementList);
                  }
                  _movementList.splice(0,_movementList.length);
                  _lastTimer = 0;
               }
            }
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:Boolean = false;
         if(character.isInvalid(Invalidation.DIRECTION,Invalidation.ACTION,Invalidation.MOVEMENT_ACTION,Invalidation.POSITION,Invalidation.VELOCITY))
         {
            _loc2_ = true;
         }
         if(character.movementAction == MovementAction.JUMP && !character.isInvalid(Invalidation.MOVEMENT_ACTION,Invalidation.ACTION,Invalidation.MOVEMENT_ACTION,Invalidation.POSITION) && character.isInvalid(Invalidation.VELOCITY))
         {
            _loc2_ = false;
         }
         if(_loc2_)
         {
            this.sampleMovement(true);
            character.validate();
         }
      }
      
      override protected function sendMovement(param1:MovementList) : void
      {
         var _loc2_:MovePetInfo = new MovePetInfo();
         var _loc3_:Pet = character as Pet;
         _loc2_.charId = _loc3_.petSpawnInfo.charId;
         _loc2_.petUid = _loc3_.petSpawnInfo.petUniqueId;
         _loc2_.startPos = new Point(character.x,character.y);
         _loc2_.movements = param1;
         API.client.requestPetMove(_loc2_.petUid,_loc2_.startPos,_loc2_.movements);
      }
   }
}

