package com.mxw.roles.controllers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.map.path.Joint;
   import com.mxw.map.path.PathFinder;
   import com.mxw.roles.AbstractLifeObject;
   import com.mxw.roles.Character;
   import com.mxw.roles.Pet;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.roles.enums.MovementAction;
   import flash.display.Graphics;
   import flash.geom.Point;
   
   public class PetController extends AbstractController
   {
      
      public static const MAX_RANGE:Number = 500;
      
      public static const PICK_DIST:int = 200;
      
      public static const STAUS_FOLD:int = 1;
      
      public static const STAUS_SEARCH:int = 2;
      
      public static const STAUS_ATTACK:int = 3;
      
      public static const STAUS_PICK:int = 4;
      
      protected var _follow_xDis:int = 150;
      
      private var _lastJointIndex:int = 0;
      
      private var _nowJointIndex:int = 0;
      
      private var _aryJoint:Array = new Array();
      
      private var pathFinder:PathFinder;
      
      private var _destPathPos:PathPosition = null;
      
      protected var _curStaus:int = 1;
      
      public function PetController()
      {
         super();
      }
      
      protected function needSeachPath() : Boolean
      {
         var _loc1_:Character = API.player;
         if(this._curStaus != STAUS_SEARCH && _loc1_.floor != this.pet.floor && Boolean(this.pet.currFoothold))
         {
            return true;
         }
         return false;
      }
      
      public function stopPet() : void
      {
         this.pet.movementAction = ActionPet.stand0;
         this.pet.setVelocity({
            "x":0,
            "y":0
         });
      }
      
      private function moveLeftPet() : void
      {
         if(this.pet.x <= this._destPathPos.point.x + 1)
         {
            this.pet.setFoothold(this._destPathPos.foothold,this._destPathPos.point);
            ++this._nowJointIndex;
         }
         else
         {
            this.pet.direction = Direction.LEFT;
            this.pet.setVelocity({"x":-this.pet.walkSpeed});
            this.pet.movementAction = ActionPet.move;
         }
      }
      
      override public function tickEnd(param1:int) : void
      {
         var _loc2_:Character = API.player;
         if(this._curStaus != STAUS_SEARCH)
         {
            if(Boolean(this.pet.currFoothold) && this.pet.movementAction == ActionPet.jump)
            {
               this.stopPet();
            }
         }
         if(Boolean(_loc2_.currFoothold) && Boolean(!API.targetHandler.petTarget) && (Math.abs(_loc2_.y - this.pet.y) > MAX_RANGE || Math.abs(_loc2_.x - this.pet.x) > MAX_RANGE))
         {
            this.moveToTarget();
         }
      }
      
      public function fireTo(param1:AbstractLifeObject) : void
      {
      }
      
      private function moveRightPet() : void
      {
         if(this.pet.x >= this._destPathPos.point.x - 1)
         {
            this.pet.setFoothold(this._destPathPos.foothold,this._destPathPos.point);
            ++this._nowJointIndex;
         }
         else
         {
            this.pet.direction = Direction.RIGHT;
            this.pet.setVelocity({"x":this.pet.walkSpeed});
            this.pet.movementAction = ActionPet.move;
         }
      }
      
      private function jumpRightpet() : void
      {
         if(this.pet.movementAction != MovementAction.JUMP)
         {
            this.pet.direction = Direction.RIGHT;
            this.pet.climbing = false;
            this.pet.grounded = false;
            this.pet.movementAction = ActionPet.jump;
            this.pet.setVelocity({
               "x":this.pet.walkSpeed,
               "y":-this.pet.jumpSpeed
            });
         }
         else
         {
            if(this.pet.currFoothold)
            {
               this.pet.setFoothold(this._destPathPos.foothold,this._destPathPos.point);
               this.pet.grounded = true;
               ++this._nowJointIndex;
            }
            if(this.pet.x > this._destPathPos.point.x)
            {
               this.pet.setPosition({"x":this._destPathPos.point.x});
               this.pet.setVelocity({"x":0});
            }
         }
      }
      
      protected function moveToTarget() : void
      {
         var _loc1_:Character = API.player;
         this.pet.setPosition({
            "x":_loc1_.x,
            "y":_loc1_.y
         });
         this.pet.movementAction = ActionPet.jump;
         this.pet.currFoothold = _loc1_.currFoothold;
         this.pet.setVelocity({
            "x":0,
            "y":0
         });
         API.petHandler.addPetFlashEffect(this.pet.petSpawnInfo.petUniqueId);
         API.client.requestPetEffect(this.pet.petSpawnInfo.petUniqueId,0);
         this._curStaus = STAUS_FOLD;
         this._aryJoint = [];
         this._lastJointIndex = 0;
         this._nowJointIndex = 0;
      }
      
      private function forceMovePet() : void
      {
         this.pet.setFoothold(this._destPathPos.foothold,this._destPathPos.point);
         API.petHandler.addPetFlashEffect(this.pet.petSpawnInfo.petUniqueId);
         API.client.requestPetEffect(this.pet.petSpawnInfo.petUniqueId,0);
         ++this._nowJointIndex;
      }
      
      override public function tick(param1:int) : void
      {
      }
      
      private function jumpUppet() : void
      {
         if(this.pet.movementAction != MovementAction.JUMP)
         {
            this.pet.climbing = false;
            this.pet.grounded = false;
            this.pet.movementAction = ActionPet.jump;
            this.pet.setVelocity({
               "x":0,
               "y":-this.pet.jumpSpeed
            });
         }
         else if(this.pet.currFoothold)
         {
            this.pet.setFoothold(this._destPathPos.foothold,this._destPathPos.point);
            this.pet.grounded = true;
            ++this._nowJointIndex;
         }
      }
      
      public function get pet() : Pet
      {
         return target as Pet;
      }
      
      protected function movePetToPoint(param1:Point) : void
      {
         this.pet.direction = this.pet.x < param1.x ? Direction.RIGHT : Direction.LEFT;
         var _loc2_:Number = this.pet.direction == Direction.LEFT ? -this.pet.walkSpeed : this.pet.walkSpeed;
         this.pet.setVelocity({"x":_loc2_});
         this.pet.movementAction = ActionPet.move;
      }
      
      private function jumpLeftpet() : void
      {
         if(this.pet.movementAction != MovementAction.JUMP)
         {
            this.pet.direction = Direction.LEFT;
            this.pet.climbing = false;
            this.pet.grounded = false;
            this.pet.movementAction = ActionPet.jump;
            this.pet.setVelocity({
               "x":-this.pet.walkSpeed,
               "y":-this.pet.jumpSpeed
            });
         }
         else
         {
            if(this.pet.currFoothold)
            {
               this.pet.setFoothold(this._destPathPos.foothold,this._destPathPos.point);
               this.pet.grounded = true;
               ++this._nowJointIndex;
            }
            if(this.pet.x < this._destPathPos.point.x)
            {
               this.pet.setPosition({"x":this._destPathPos.point.x});
               this.pet.setVelocity({"x":0});
            }
         }
      }
      
      protected function goPath() : void
      {
         if(this._lastJointIndex == this._nowJointIndex)
         {
            this.moveToPosition();
         }
         else
         {
            if(this._nowJointIndex >= this._aryJoint.length)
            {
               this._curStaus = STAUS_FOLD;
               return;
            }
            this._destPathPos = this._aryJoint[this._nowJointIndex];
            this._lastJointIndex = this._nowJointIndex;
            this.moveToPosition();
         }
      }
      
      protected function movePetFold() : void
      {
         if(this.pet.movementAction == ActionPet.jump)
         {
            return;
         }
         var _loc1_:Character = API.player;
         var _loc2_:Number = _loc1_.x - this.pet.x;
         this.pet.direction = _loc2_ > 0 ? Direction.RIGHT : Direction.LEFT;
         if(Math.abs(_loc2_) < this._follow_xDis)
         {
            if(this.pet.currFoothold)
            {
               this.stopPet();
            }
            return;
         }
         var _loc3_:int = this.pet.getNextAction();
         if(_loc3_ != 1 && _loc3_ != 3 && _loc3_ != 4 && _loc3_ != 0)
         {
            this.stopPet();
            return;
         }
         if(_loc3_ == 1 || _loc3_ == 3)
         {
            this.pet.setVelocity({
               "x":(this.pet.direction == Direction.RIGHT ? this.pet.walkSpeed : -this.pet.walkSpeed),
               "y":0
            });
            this.pet.movementAction = ActionPet.move;
            return;
         }
         if(_loc3_ == 4)
         {
            this.jumpRightpet();
            return;
         }
      }
      
      protected function beginPath() : void
      {
         var _loc7_:Point = null;
         var _loc8_:Point = null;
         var _loc9_:Graphics = null;
         var _loc10_:Point = null;
         var _loc11_:Point = null;
         var _loc1_:Character = API.player;
         this.stopPet();
         var _loc2_:Point = new Point(this.pet.x,this.pet.y);
         var _loc3_:Point = new Point(_loc1_.x,_loc1_.y - 10);
         _loc3_.x = Math.max(API.map.leftUsefulX + 10,_loc3_.x);
         _loc3_.x = Math.min(API.map.rightUsefulX - 10,_loc3_.x);
         if(this.pathFinder == null || this.pathFinder.mapData.id != API.map.data.id)
         {
            this.pathFinder = new PathFinder(API.map.data);
         }
         this._lastJointIndex = 0;
         this._nowJointIndex = 0;
         var _loc4_:Array = this.pathFinder.getPath(_loc2_,_loc3_);
         if(_loc4_.length == 0)
         {
            this.moveToTarget();
            return;
         }
         this._aryJoint.length = 0;
         var _loc5_:* = 0;
         var _loc6_:int = 0;
         while(_loc6_ < _loc4_.length)
         {
            _loc7_ = this._aryJoint.length > 0 ? this._aryJoint[this._aryJoint.length - 1].point : new Point(this.pet.x,this.pet.y);
            if(_loc4_[_loc6_] is Joint)
            {
               _loc8_ = Joint(_loc4_[_loc6_]).fromPosition;
               if(_loc8_)
               {
                  var _loc12_:Number;
                  this._aryJoint[_loc12_ = _loc5_++] = new PathPosition(_loc8_,_loc7_.x < _loc8_.x ? Joint.WALK_RIGHT : Joint.WALK_LEFT);
                  var _loc13_:Number;
                  this._aryJoint[_loc13_ = _loc5_++] = new PathPosition(Joint(_loc4_[_loc6_]).toPosition,Joint(_loc4_[_loc6_]).method);
               }
               else
               {
                  this._aryJoint[_loc12_ = _loc5_++] = new PathPosition(Joint(_loc4_[_loc6_]).toPosition,Joint(_loc4_[_loc6_]).method);
               }
            }
            else if(_loc4_[_loc6_] is Point)
            {
               _loc8_ = _loc4_[_loc6_];
               this._aryJoint[_loc12_ = _loc5_++] = new PathPosition(_loc8_,_loc7_.x < _loc8_.x ? Joint.WALK_RIGHT : Joint.WALK_LEFT);
            }
            _loc6_++;
         }
         this._destPathPos = this._aryJoint[this._nowJointIndex];
         if(Config.DEBUG_MONSTER_PATH)
         {
            _loc9_ = API.map.effectsLayer.graphics;
            _loc9_.clear();
            _loc6_ = 0;
            while(_loc6_ < this._aryJoint.length)
            {
               _loc10_ = this._aryJoint[_loc6_].point;
               if(_loc6_ > 0)
               {
                  _loc11_ = this._aryJoint[_loc6_ - 1].point;
               }
               _loc9_.lineStyle(3,16711680);
               _loc9_.drawCircle(_loc10_.x,_loc10_.y,5);
               if(_loc11_)
               {
                  _loc9_.moveTo(_loc11_.x,_loc11_.y);
                  _loc9_.lineTo(_loc10_.x,_loc10_.y);
               }
               _loc6_++;
            }
         }
      }
      
      private function jumpDownpet() : void
      {
         if(this.pet.movementAction != MovementAction.JUMP)
         {
            this.pet.climbing = false;
            this.pet.grounded = false;
            this.pet.movementAction = ActionPet.jump;
            this.pet.y += 5;
            this.pet.setVelocity({
               "x":0,
               "y":0
            });
         }
         else if(this.pet.currFoothold)
         {
            this.pet.grounded = true;
            this.pet.setFoothold(this._destPathPos.foothold,this._destPathPos.point);
            ++this._nowJointIndex;
         }
      }
      
      private function moveToPosition() : void
      {
         var _loc1_:Character = API.player;
         if(this.pet.floor == _loc1_.floor)
         {
            this._curStaus = STAUS_FOLD;
            return;
         }
         switch(this._destPathPos.act)
         {
            case Joint.WALK_LEFT:
               this.moveLeftPet();
               break;
            case Joint.WALK_RIGHT:
               this.moveRightPet();
               break;
            case Joint.JUMP_RIGHT:
               this.jumpRightpet();
               break;
            case Joint.JUMP_LEFT:
               this.jumpLeftpet();
               break;
            case Joint.JUMP_UP:
               this.jumpUppet();
               break;
            case Joint.JUMP_DOWN:
               this.jumpDownpet();
               break;
            default:
               this.forceMovePet();
         }
      }
   }
}

import com.mxw.common.API;
import com.mxw.map.data.Foothold;
import flash.geom.Point;

class PathPosition
{
   
   public var point:Point;
   
   public var act:int;
   
   public var foothold:Foothold;
   
   public function PathPosition(param1:Point, param2:int = 0)
   {
      super();
      this.point = param1;
      this.foothold = API.map.data.helper.getFootholdBelow(this.point);
      this.act = param2;
   }
}
