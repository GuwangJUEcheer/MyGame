package com.mxw.roles.controllers
{
   import com.mxw.common.API;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.movement.AbsoluteLifeMovement;
   import com.mxw.data.movement.AbstractLifeMovement;
   import com.mxw.data.movement.MovementType;
   import com.mxw.roles.Character;
   import com.mxw.roles.Pet;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.roles.enums.Flags;
   import flash.utils.getTimer;
   
   public class PetCommandController extends CommandController
   {
      
      public function PetCommandController()
      {
         super();
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         var _loc3_:AbstractLifeMovement = null;
         var _loc4_:Pet = null;
         var _loc5_:Character = null;
         var _loc6_:AbsoluteLifeMovement = null;
         var _loc7_:Object = null;
         while(_movements.length > 0)
         {
            _loc2_ = getTimer();
            _loc3_ = _movements[0] as AbstractLifeMovement;
            if(!(_lastTime == 0 || _loc3_.duration == 0 || _loc2_ - _lastTime + _remainingTime >= _loc3_.duration))
            {
               _lastTime = 0;
               break;
            }
            _remainingTime = _loc2_ - _lastTime + _remainingTime - _loc3_.duration;
            _loc3_ = _movements[0];
            _loc4_ = _target as Pet;
            if(_loc4_.action == ActionPet.hang)
            {
               _loc5_ = API.characterHandler.getCharacter(_loc4_.petSpawnInfo.charId);
               if(_loc5_)
               {
                  _loc4_.x = _loc5_.x;
                  _loc4_.y = _loc5_.y;
                  if(_loc5_.currFoothold)
                  {
                     _loc4_.currFootholdId = _loc5_.currFootholdId;
                     _loc4_.grounded = true;
                     ALayerManager.getInstance().addChild(ALayerManager.getInstance().getALayer(_loc5_.currFoothold.index1),_loc4_);
                  }
                  else
                  {
                     ALayerManager.getInstance().addChild(ALayerManager.getInstance().getALayer(7),_loc4_);
                  }
               }
            }
            else
            {
               _loc4_.x = _loc3_.position.x;
               _loc4_.y = _loc3_.position.y;
            }
            if(_loc3_.type == MovementType.NORMAL)
            {
               _loc6_ = _loc3_ as AbsoluteLifeMovement;
               _loc4_.setVelocity(_loc6_.pixelsPerSecond);
               _loc4_.status = _loc6_.newState;
               _loc7_ = Flags.int2flags(_loc6_.flag);
               _loc4_.climbing = _loc7_.climbing;
               _loc4_.grounded = _loc7_.grounded;
               _loc4_.currFootholdId = _loc6_.foothold;
            }
            _movements.shift();
            _lastTime = _loc2_;
         }
      }
   }
}

