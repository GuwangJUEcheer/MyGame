package com.mxw.roles.controllers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.ActionPet;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class AttackPetController extends PetController
   {
      
      private var _lastTime:int = 0;
      
      private var _pickTime:int = 1000;
      
      private var _pickItemArr:Array = [];
      
      public function AttackPetController()
      {
         super();
         _follow_xDis = 200;
      }
      
      override public function fireTo(param1:AbstractLifeObject) : void
      {
         var _loc2_:Number = param1.x - pet.x;
         pet.direction = _loc2_ > 0 ? Direction.RIGHT : Direction.LEFT;
         if(API.skillHandler.petCanFire(pet,param1))
         {
            pet.velocity.x = 0;
            pet.velocity.y = 0;
            API.skillHandler.petFire(pet.curSkillID || 101);
         }
         else if(Math.floor(GeomUtil.getDistance(pet.x,pet.y,param1.x,param1.y)) > 50)
         {
            movePetToPoint(new Point(param1.x,param1.y));
         }
         else
         {
            stopPet();
         }
      }
      
      override public function tick(param1:int) : void
      {
         if(needSeachPath())
         {
            _curStaus = STAUS_SEARCH;
            beginPath();
         }
         if(_curStaus == STAUS_SEARCH)
         {
            goPath();
         }
         else
         {
            if(this.getIsFire())
            {
               _curStaus = STAUS_ATTACK;
               this.fireTo(API.targetHandler.petTarget);
               return;
            }
            if(_curStaus == STAUS_ATTACK)
            {
               _curStaus = STAUS_FOLD;
            }
            if(_curStaus == STAUS_FOLD && this.getCanPick(param1))
            {
               _curStaus = STAUS_PICK;
            }
            if(_curStaus == STAUS_PICK)
            {
               this.moveToItem();
               return;
            }
            movePetFold();
         }
      }
      
      private function getIsFire() : Boolean
      {
         var _loc1_:Character = API.player;
         var _loc2_:AbstractLifeObject = API.targetHandler.petTarget;
         if(_loc2_ == API.player)
         {
            return true;
         }
         return _loc2_ && API.skillHandler.canAttack(_loc2_) && pet.currFoothold && _loc2_.currFoothold && !API.player.climbing && pet.floor == _loc2_.currFoothold.floor && pet.floor == _loc1_.floor && Math.abs(_loc2_.x - _loc1_.x) < 400;
      }
      
      private function getCanPick(param1:int) : Boolean
      {
         var _loc4_:* = undefined;
         return false;
      }
      
      private function moveToItem() : void
      {
         if(this._pickItemArr.length <= 0)
         {
            if(_curStaus == STAUS_PICK)
            {
               this._pickTime = 1000;
               this._lastTime = getTimer();
               _curStaus = STAUS_FOLD;
            }
            return;
         }
         var _loc1_:Point = new Point(this._pickItemArr[0].x,this._pickItemArr[0].y);
         var _loc2_:Number = _loc1_.x - pet.x;
         pet.direction = _loc2_ > 0 ? Direction.RIGHT : Direction.LEFT;
         if(Math.abs(_loc2_) > 10)
         {
            pet.setVelocity({
               "x":(pet.direction == Direction.RIGHT ? pet.walkSpeed : -pet.walkSpeed),
               "y":pet.jumpSpeed
            });
            pet.movementAction = ActionPet.move;
         }
         else
         {
            pet.setVelocity({
               "x":0,
               "y":0
            });
            pet.movementAction = ActionPet.stand0;
            API.dropItemHandler.petPickDropItem(this._pickItemArr[0],pet.objectId);
            this._pickItemArr.shift();
         }
      }
   }
}

