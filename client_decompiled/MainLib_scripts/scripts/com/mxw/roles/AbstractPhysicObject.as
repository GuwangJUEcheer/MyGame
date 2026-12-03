package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.Physics;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.common.ui.aLayer.IALayerItem;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.map.GVector;
   import com.mxw.map.Map;
   import com.mxw.map.MapUtil;
   import com.mxw.map.data.Foothold;
   import com.mxw.map.data.LadderRope;
   import com.mxw.map.data.MapData;
   import com.mxw.map.data.Portal;
   import com.mxw.roles.enums.Action;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class AbstractPhysicObject extends AbstractAnimatedObject implements IALayerItem
   {
      
      public static const JumpSafeHeight:Number = 110;
      
      private var myVector1:GVector;
      
      public var floor:int = -1;
      
      public var currLadderRope:LadderRope = null;
      
      private var _isApplyVelocity:Boolean = true;
      
      public var oldVelocity:Point = null;
      
      public var isWithoutGravity:Boolean = false;
      
      public var topBound:Boolean = false;
      
      protected var _velocity:Point = new Point();
      
      public var belowY:int = 1000;
      
      protected var _positionChange:Boolean = false;
      
      private var _currFoothold:Foothold = null;
      
      protected var _dataProtector:DataProtector = new DataProtector(12,[1.4,1.2,1,1,0,0,1,0,0,0,0,0]);
      
      protected var _aLayerDepth:int;
      
      public var gravityAccFactor:Number = 1;
      
      protected var _aLayerIndex:int;
      
      protected var _foothodY:int = -2147483648;
      
      public var climbType:Number = 1;
      
      public var topY:int = -100;
      
      protected var _inLayerNow:Boolean = false;
      
      public var isJumpTwo:Boolean = false;
      
      private var _oldFoothold:Foothold = null;
      
      protected var vy:Number = 0;
      
      public var canClimb:Boolean = false;
      
      public var leftBlock:Boolean = false;
      
      public var belowBound:Boolean = false;
      
      public var rightBlock:Boolean = false;
      
      public var hitPortal:Portal = null;
      
      private var _recentPortal:Portal = null;
      
      private var _recentPortalUntil:int = 0;
      
      private var _lastPortalCheckX:Number = 0;
      
      private var _lastPortalCheckY:Number = 0;
      
      private var _portalCheckInitialized:Boolean = false;
      
      protected var vx:Number = 0;
      
      public var isLadder:Boolean = false;
      
      public function AbstractPhysicObject()
      {
         super();
      }
      
      protected function applyGravity(param1:int) : void
      {
         var _loc2_:Number = Number(NaN);
         if(!this.grounded)
         {
            _loc2_ = this._velocity.y + this.gravityAcc * param1 / 1000;
            this.setVelocity({"y":_loc2_});
            this._velocity.y = Math.min(this._velocity.y,Physics.FALL_SPEED);
         }
      }
      
      public function set climbSpeedFactor(param1:Number) : void
      {
         this._dataProtector.writeNumber(2,param1);
      }
      
      public function get flySpeedFactor() : Number
      {
         return this._dataProtector.readNumber(3);
      }
      
      public function set currFoothold(param1:Foothold) : void
      {
         if(!this.isWithoutGravity)
         {
            this._currFoothold = param1;
            if(Boolean(this._currFoothold) && !this._currFoothold.isVertical && Boolean(this._currFoothold.y1))
            {
               this._foothodY = this._currFoothold.y1;
            }
         }
      }
      
      public function set flySpeedFactor(param1:Number) : void
      {
         this._dataProtector.writeNumber(3,param1);
      }
      
      public function get inLayerNow() : Boolean
      {
         return this._inLayerNow;
      }
      
      public function set inLayerNow(param1:Boolean) : void
      {
         this._inLayerNow = param1;
      }
      
      protected function checkCollision(param1:int) : void
      {
         this.checkInit(param1);
         this.checkBounds();
         this.checkFoothold();
         this.checkLadder();
      }
      
      public function set climbing(param1:Boolean) : void
      {
         this._dataProtector.writeIndex(11,param1 ? 1 : 0);
      }
      
      public function get climbing() : Boolean
      {
         return this._dataProtector.readIndex(11) == 1;
      }
      
      public function get mapData() : MapData
      {
         return Map.getInstance().data;
      }
      
      public function getNextVerticalHeight() : Number
      {
         var _loc3_:Foothold = null;
         if(!this.currFoothold)
         {
            return -1;
         }
         var _loc1_:Number = this.currFoothold.x2 - this.currFoothold.x1;
         var _loc2_:Number = 0;
         if(_loc1_ * this.vx > 0)
         {
            _loc3_ = this.mapData.footholds[this.currFoothold.next];
            while(Boolean(_loc3_) && _loc3_.isVertical)
            {
               _loc2_ += _loc3_.y1 - _loc3_.y2;
               _loc3_ = this.mapData.footholds[_loc3_.next];
            }
            return _loc2_;
         }
         if(_loc1_ * this.vx < 0)
         {
            _loc3_ = this.mapData.footholds[this.currFoothold.prev];
            while(Boolean(_loc3_) && _loc3_.isVertical)
            {
               _loc2_ += _loc3_.y2 - _loc3_.y1;
               _loc3_ = this.mapData.footholds[_loc3_.prev];
            }
            return _loc2_;
         }
         return -1;
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      public function get foothodY() : int
      {
         return this._foothodY;
      }
      
      public function get aLayerDepth() : int
      {
         return this._aLayerDepth;
      }
      
      public function get rushHitXSpeed() : Number
      {
         return direction == Direction.LEFT ? -this.walkSpeed * 1.5 : this.walkSpeed * 1.5;
      }
      
      override protected function setAction(param1:Number, param2:Boolean = true, param3:Boolean = true, param4:Boolean = false) : void
      {
         if(action != Action.jump && param1 == Action.jump)
         {
            this.currFoothold = null;
         }
         super.setAction(param1,param2,param3,param4);
      }
      
      public function get positionChange() : Boolean
      {
         return this._positionChange;
      }
      
      public function get aLayerIndex() : int
      {
         return this._aLayerIndex;
      }
      
      protected function checkInit(param1:int) : void
      {
         this.vx = this._velocity.x * param1 / 1000;
         this.vy = this._velocity.y * param1 / 1000;
         this.myVector1 = GVector.vFrom1Point(new Point(x,y),this.vx,this.vy);
         this.leftBlock = this.rightBlock = false;
         this.topBound = this.belowBound = false;
      }
      
      public function checkLadder() : void
      {
         var _loc1_:LadderRope = null;
         var _loc4_:Object = null;
         this.canClimb = false;
         this.currLadderRope = null;
         var _loc2_:Point = new Point(x,y + this.headPoint.y);
         var _loc3_:Point = new Point(x,y);
         for each(_loc1_ in this.mapData.ladderRopes)
         {
            _loc4_ = MapUtil.hitLadderRope(_loc2_,_loc3_,_loc1_,this.mapData.horizentalFootholds);
            if(Boolean(_loc4_.hit) && !(_loc4_.midFoothold && !this.climbing))
            {
               this.currLadderRope = _loc1_;
               this.isLadder = _loc1_.l == 1;
               this.canClimb = true;
               this.climbType = _loc4_.type;
               break;
            }
         }
      }
      
      public function get gravityAcc() : Number
      {
         return Physics.GRAVITY_ACC * this.gravityAccFactor;
      }
      
      public function get outerHeadPoint() : Point
      {
         return new Point(x,y + this.headPoint.y);
      }
      
      protected function needCheckFoodhold(param1:Foothold) : Boolean
      {
         return true;
      }
      
      protected function checkFoothold() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Foothold = null;
         var _loc3_:* = 0;
         var _loc4_:Foothold = null;
         var _loc5_:Number = Number(NaN);
         if(this.grounded)
         {
            this.isJumpTwo = false;
         }
         if(this.vx == 0 && this.vy == 0)
         {
            return;
         }
         if(this.currFoothold == null)
         {
            this.grounded = false;
            this.landed = false;
            _loc3_ = 0;
            if(this.vx < 0)
            {
               _loc3_ = int(this.mapData.verticalFootholds.length - 1);
               while(_loc3_ >= 0)
               {
                  _loc2_ = this.mapData.verticalFootholds[_loc3_];
                  if(_loc2_.isVertical && this.needCheckFoodhold(_loc2_))
                  {
                     _loc1_ = GVector.findIntersection(this.myVector1,_loc2_.vector);
                     if(_loc1_[1] < GVector.INFINATE)
                     {
                        this.x = _loc1_[0].x + 1;
                        this.y = _loc1_[0].y;
                        if(this.vx < 0)
                        {
                           this.leftBlock = true;
                        }
                        else if(this.vx > 0)
                        {
                           this.rightBlock = true;
                        }
                        if(this.vy > 0)
                        {
                           this._velocity.x = 0;
                           this.vx = 0;
                           this.myVector1 = GVector.vFrom1Point(new Point(x,y),0,this.vy);
                        }
                        break;
                     }
                  }
                  _loc3_--;
               }
            }
            else if(this.vx > 0)
            {
               _loc3_ = 0;
               while(_loc3_ <= this.mapData.verticalFootholds.length - 1)
               {
                  _loc2_ = this.mapData.verticalFootholds[_loc3_];
                  if(_loc2_.isVertical && this.needCheckFoodhold(_loc2_))
                  {
                     _loc1_ = GVector.findIntersection(this.myVector1,_loc2_.vector);
                     if(_loc1_[1] < GVector.INFINATE)
                     {
                        this.x = _loc1_[0].x - 1;
                        this.y = _loc1_[0].y;
                        if(this.vx < 0)
                        {
                           this.leftBlock = true;
                        }
                        else if(this.vx > 0)
                        {
                           this.rightBlock = true;
                        }
                        if(this.vy > 0)
                        {
                           this._velocity.x = 0;
                           this.vx = 0;
                           this.myVector1 = GVector.vFrom1Point(new Point(x,y),0,this.vy);
                        }
                        break;
                     }
                  }
                  _loc3_++;
               }
            }
            for each(_loc2_ in this.mapData.footholds)
            {
               if(!_loc2_.isVertical && this.needCheckFoodhold(_loc2_))
               {
                  _loc1_ = GVector.findIntersection(this.myVector1,_loc2_.vector);
                  if(_loc1_[1] < GVector.INFINATE)
                  {
                     this.currFoothold = _loc2_;
                     this.x = _loc1_[0].x;
                     this.y = _loc1_[0].y;
                     this.grounded = true;
                     this.landed = true;
                     this.setVelocity({"y":0});
                     break;
                  }
               }
            }
         }
         if(this.currFoothold != null)
         {
            _loc4_ = null;
            _loc5_ = this.currFoothold.x2 - this.currFoothold.x1;
            if(_loc5_ * this.vx > 0 && Math.abs(this.currFoothold.x2 - this.x) <= Math.abs(this.vx))
            {
               _loc4_ = this.mapData.footholds[this.currFoothold.next];
               if(_loc4_ != null && !_loc4_.isVertical)
               {
                  this.x = _loc4_.x1;
                  this.y = _loc4_.y1;
                  this.currFoothold = _loc4_;
               }
               else if(_loc4_ != null && _loc4_.y2 < _loc4_.y1)
               {
                  if(this.vx < 0)
                  {
                     this.leftBlock = true;
                  }
                  else if(this.vx > 0)
                  {
                     this.rightBlock = true;
                  }
               }
               else
               {
                  this.onWalkToAir();
               }
            }
            else if(_loc5_ * this.vx < 0 && Math.abs(this.currFoothold.x1 - this.x) <= Math.abs(this.vx))
            {
               _loc4_ = this.mapData.footholds[this.currFoothold.prev];
               if(_loc4_ != null && !_loc4_.isVertical)
               {
                  this.x = _loc4_.x2;
                  this.y = _loc4_.y2 - 1;
                  this.currFoothold = _loc4_;
               }
               else if(_loc4_ != null && _loc4_.y1 < _loc4_.y2)
               {
                  if(this.vx < 0)
                  {
                     this.leftBlock = true;
                  }
                  else if(this.vx > 0)
                  {
                     this.rightBlock = true;
                  }
               }
               else
               {
                  this.onWalkToAir();
               }
            }
            if(this.currFoothold != null)
            {
               if(this.vx == 0 || this.leftBlock && this.vx < 0 || this.rightBlock && this.vx > 0)
               {
                  this.landedSpeedAdjust();
               }
               else if(!this.isWithoutGravity)
               {
                  if(this.currFoothold.slope == 0)
                  {
                     this.setVelocity({"y":0});
                  }
                  else
                  {
                     this.setVelocity({"y":int.MAX_VALUE});
                  }
               }
            }
         }
      }
      
      public function setVelocity(param1:Object, param2:Boolean = true) : void
      {
         if(param1.x != null && this._velocity.x != param1.x)
         {
            this._velocity.x = param1.x;
            if(param2)
            {
               invalidate(Invalidation.VELOCITY);
            }
         }
         if(param1.y != null && this._velocity.y != param1.y)
         {
            this._velocity.y = param1.y;
            if(param2)
            {
               invalidate(Invalidation.VELOCITY);
            }
         }
      }
      
      public function get isApplyVelocity() : Boolean
      {
         return this._isApplyVelocity;
      }
      
      public function get ce() : Boolean
      {
         return this._dataProtector.ce;
      }
      
      public function get grounded() : Boolean
      {
         return this._dataProtector.readIndex(9) == 1;
      }
      
      protected function onWalkToAir() : void
      {
         this.grounded = false;
         this.landed = false;
         this.currFoothold = null;
      }
      
      public function get jumpSpeedFactor() : Number
      {
         return this._dataProtector.readNumber(1);
      }
      
      protected function applyVelocity(param1:int) : void
      {
         if(this._isApplyVelocity)
         {
            if(!(this.leftBlock && this._velocity.x < 0))
            {
               if(!(this.rightBlock && this._velocity.x > 0))
               {
                  if(this._velocity.x != 0)
                  {
                     x += this._velocity.x * param1 / 1000;
                     this._positionChange = true;
                     if(this._velocity.x > 0)
                     {
                        x = Math.floor(x);
                     }
                     else if(this._velocity.x < 0)
                     {
                        x = Math.ceil(x);
                     }
                  }
               }
            }
            if(this._velocity.y != 0)
            {
               if(this._velocity.y != int.MAX_VALUE)
               {
                  y += this._velocity.y * param1 / 1000;
               }
               else if(this.currFoothold)
               {
                  y = this.currFoothold.y1 + (this.currFoothold.y2 - this.currFoothold.y1) * (x - this.currFoothold.x1) / (this.currFoothold.x2 - this.currFoothold.x1);
               }
               this._positionChange = true;
            }
         }
      }
      
      public function set aLayerDepth(param1:int) : void
      {
         this._aLayerDepth = param1;
      }
      
      public function set isDarkSight(param1:Boolean) : void
      {
         this._dataProtector.writeNumber(4,param1 ? 1 : 0);
      }
      
      public function get oldFoothold() : Foothold
      {
         return this._oldFoothold;
      }
      
      public function get currFoothold() : Foothold
      {
         return this._currFoothold;
      }
      
      public function get climbSpeedFactor() : Number
      {
         return this._dataProtector.readNumber(2);
      }
      
      public function set aLayerIndex(param1:int) : void
      {
         this._aLayerIndex = param1;
      }
      
      public function getDistanceToFootholdEnd() : Number
      {
         var _loc2_:Number = Number(NaN);
         var _loc1_:Number = -1;
         if(this.currFoothold != null)
         {
            _loc2_ = this.currFoothold.x2 - this.currFoothold.x1;
            if(_loc2_ * this.vx > 0)
            {
               _loc1_ = Math.abs(this.currFoothold.x2 - x);
            }
            else if(_loc2_ * this.vx < 0)
            {
               _loc1_ = Math.abs(this.currFoothold.x1 - x);
            }
         }
         return _loc1_;
      }
      
      public function get climbSpeed() : Number
      {
         return Physics.CLIMB_SPEED * this.walkSpeedFactor;
      }
      
      public function set landed(param1:Boolean) : void
      {
         this._dataProtector.writeIndex(10,param1 ? 1 : 0);
      }
      
      public function get headPoint() : Point
      {
         return null;
      }
      
      public function get flySpeed() : Number
      {
         return Physics.FLY_SPEED * this.flySpeedFactor;
      }
      
      public function tick(param1:int) : void
      {
      }
      
      public function getPosition() : Object
      {
         return {
            "x":x,
            "y":y
         };
      }
      
      public function checkPortal() : void
      {
         var _loc1_:Portal = null;
         var _loc2_:Portal = null;
         var _loc3_:Number = Number.MAX_VALUE;
         var _loc4_:Number = 0;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:int = getTimer();
         var _loc8_:Boolean = false;
         var _loc9_:Boolean = this._portalCheckInitialized && Math.abs(this._lastPortalCheckX - x) <= 240 && Math.abs(this._lastPortalCheckY - y) <= 240;
         this.hitPortal = null;
         for each(_loc1_ in API.map.portals)
         {
            if(_loc1_ == this._recentPortal)
            {
               _loc8_ = true;
            }
            if(_loc1_.pt != 4)
            {
               _loc5_ = Math.abs(_loc1_.x - x) <= 48 && Math.abs(_loc1_.y - y) <= 58;
               _loc6_ = _loc9_ && _loc1_.x >= Math.min(this._lastPortalCheckX,x) - 27 && _loc1_.x <= Math.max(this._lastPortalCheckX,x) + 27 && _loc1_.y >= Math.min(this._lastPortalCheckY,y) - 58 && _loc1_.y <= Math.max(this._lastPortalCheckY,y) + 58;
               if(_loc5_ || _loc6_)
               {
                  _loc4_ = Math.abs(_loc1_.x - x) + Math.abs(_loc1_.y - y) * 0.25;
                  if(_loc4_ < _loc3_)
                  {
                     _loc3_ = _loc4_;
                     _loc2_ = _loc1_;
                  }
               }
            }
         }
         this._lastPortalCheckX = x;
         this._lastPortalCheckY = y;
         this._portalCheckInitialized = true;
         if(!_loc8_)
         {
            this._recentPortal = null;
         }
         if(_loc2_ != null)
         {
            this.hitPortal = _loc2_;
            this._recentPortal = _loc2_;
            this._recentPortalUntil = _loc7_ + 320;
         }
         else if(this._recentPortal != null && _loc7_ <= this._recentPortalUntil)
         {
            this.hitPortal = this._recentPortal;
         }
         else
         {
            this._recentPortal = null;
         }
      }
      
      public function setPosition(param1:Object) : void
      {
         if(param1.x != null && x != param1.x)
         {
            x = param1.x;
            invalidate(Invalidation.POSITION);
         }
         if(param1.y != null && y != param1.y)
         {
            y = param1.y;
            invalidate(Invalidation.POSITION);
         }
      }
      
      protected function landedSpeedAdjust() : void
      {
         this.setVelocity({"y":0});
      }
      
      public function setFoothold(param1:Foothold, param2:Object) : void
      {
         this.setPosition(param2);
         this.currFoothold = param1;
         if(this.currFoothold)
         {
            this.grounded = true;
         }
         else
         {
            this.grounded = false;
         }
         this.tikcLayer(0);
      }
      
      protected function checkAbyss(param1:int) : void
      {
         if(x > this.mapData.maxX)
         {
            x = this.mapData.maxX - 2;
            this._velocity.x = 0;
         }
         if(x < this.mapData.minX)
         {
            x = this.mapData.minX + 2;
            this._velocity.x = 0;
         }
         var _loc2_:int = this.mapData.helper.getLowestYByX(x);
         if(y > _loc2_)
         {
            y = _loc2_;
         }
      }
      
      public function get jumpSpeed() : Number
      {
         return Physics.JUMP_SPEED * this.jumpSpeedFactor;
      }
      
      public function get isDarkSight() : Boolean
      {
         return this._dataProtector.readNumber(4) == 1;
      }
      
      public function set isApplyVelocity(param1:Boolean) : void
      {
         this._isApplyVelocity = param1;
      }
      
      protected function tikcLayer(param1:int) : void
      {
         if(this.currFoothold)
         {
            ALayerManager.getInstance().getALayer(this.currFoothold.index1).addChild(this);
         }
         else if(this.oldFoothold == null && this._foothodY == int.MIN_VALUE)
         {
            ALayerManager.getInstance().getALayer(7).addChild(this);
         }
         if(Boolean(this.currLadderRope) && this.climbing)
         {
            ALayerManager.getInstance().getALayer(this.currLadderRope.page).addChild(this);
         }
      }
      
      public function get rushHitYSpeed() : Number
      {
         return -this.jumpSpeed / 2;
      }
      
      public function get landed() : Boolean
      {
         return this._dataProtector.readIndex(10) == 1;
      }
      
      public function set grounded(param1:Boolean) : void
      {
         if(!this.isWithoutGravity)
         {
            this._dataProtector.writeIndex(9,param1 ? 1 : 0);
         }
      }
      
      public function set jumpSpeedFactor(param1:Number) : void
      {
         this._dataProtector.writeNumber(1,param1);
      }
      
      protected function getNextFootHold() : Foothold
      {
         if(!this.currFoothold)
         {
            return null;
         }
         var _loc1_:Number = this.currFoothold.x2 - this.currFoothold.x1;
         if(_loc1_ * this.vx > 0)
         {
            return this.mapData.footholds[this.currFoothold.next];
         }
         if(_loc1_ * this.vx < 0)
         {
            return this.mapData.footholds[this.currFoothold.prev];
         }
         return null;
      }
      
      public function set walkSpeedFactor(param1:Number) : void
      {
         this._dataProtector.writeNumber(0,param1);
      }
      
      public function get velocity() : Point
      {
         return this._velocity;
      }
      
      public function checkJumpUpFoothold() : int
      {
         var _loc1_:Foothold = null;
         var _loc4_:Array = null;
         var _loc2_:Point = new Point(x + (this.vx > 0 ? 20 : -20),y - 5);
         var _loc3_:GVector = GVector.vFrom1Point(_loc2_,0,-JumpSafeHeight);
         for each(_loc1_ in this.mapData.footholds)
         {
            _loc4_ = GVector.findIntersectionAdvance(_loc3_,_loc1_.vector);
            if(_loc4_[1] < GVector.INFINATE && !_loc1_.isVertical)
            {
               return 1;
            }
         }
         return 0;
      }
      
      public function get aLayerType() : int
      {
         return ALayerType.RANKCHAR;
      }
      
      public function set isDie(param1:Boolean) : void
      {
         this._dataProtector.writeNumber(5,param1 ? 1 : 0);
      }
      
      public function get walkSpeedFactor() : Number
      {
         return this._dataProtector.readNumber(0);
      }
      
      public function set oldFoothold(param1:Foothold) : void
      {
         this._oldFoothold = param1;
      }
      
      public function set currFootholdId(param1:int) : void
      {
         if(param1 <= 0 || param1 >= this.mapData.footholds.length)
         {
            this.currFoothold = null;
         }
         else
         {
            this.currFoothold = this.mapData.footholds[param1];
         }
      }
      
      protected function checkBounds() : void
      {
         var _loc1_:Foothold = null;
         var _loc2_:Array = null;
         if(this.vx == 0 && this.vy == 0)
         {
            return;
         }
         if(y > this.belowY)
         {
            this.belowBound = true;
         }
         if(y < this.topY)
         {
            this.topBound = true;
         }
         var _loc3_:Array = [this.mapData.leftWall,this.mapData.rightWall];
         for each(_loc1_ in _loc3_)
         {
            _loc2_ = GVector.findIntersection(this.myVector1,_loc1_.vector);
            if(_loc2_[1] < GVector.INFINATE)
            {
               this.x = _loc2_[0].x + (this.vx == 0 ? 0 : (this.vx < 0 ? 1 : -1));
               this.y = _loc2_[0].y;
               if(this.vx < 0)
               {
                  this.leftBlock = true;
               }
               else if(this.vx > 0)
               {
                  this.rightBlock = true;
               }
               this._velocity.x = 0;
               this.vx = 0;
               this.myVector1 = GVector.vFrom1Point(new Point(x,y),0,this.vy);
               break;
            }
         }
      }
      
      public function get isDie() : Boolean
      {
         return this._dataProtector.readNumber(5) == 1;
      }
      
      public function get currFootholdId() : int
      {
         return this.currFoothold == null ? 0 : this.currFoothold.id;
      }
      
      public function get walkSpeed() : Number
      {
         return Physics.WALK_SPEED * this.walkSpeedFactor;
      }
      
      public function getNextAction() : int
      {
         var _loc3_:Foothold = null;
         var _loc4_:Number = Number(NaN);
         if(!this.currFoothold)
         {
            return 0;
         }
         var _loc1_:int = direction == Direction.RIGHT ? 1 : -1;
         var _loc2_:Number = this.x + 10 * _loc1_;
         if(_loc2_ < this.currFoothold.x1 || _loc2_ > this.currFoothold.x2)
         {
            _loc4_ = this.currFoothold.x2 - this.currFoothold.x1;
            if(_loc4_ * _loc1_ > 0)
            {
               _loc3_ = this.mapData.footholds[this.currFoothold.next];
            }
            if(_loc4_ * _loc1_ < 0)
            {
               _loc3_ = this.mapData.footholds[this.currFoothold.prev];
            }
            if(!_loc3_)
            {
               return 2;
            }
            if(Boolean(_loc3_) && _loc3_.isVertical)
            {
               if(this.currFoothold.y1 < _loc3_.y1)
               {
                  if(_loc3_.isEnd)
                  {
                     return 2;
                  }
                  return 3;
               }
               if(_loc3_.isEnd)
               {
                  return 2;
               }
               return 4;
            }
         }
         return 1;
      }
   }
}

