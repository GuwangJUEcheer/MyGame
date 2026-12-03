package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.InteractivePNG;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.PicTool;
   import com.mxw.roles.controllers.AbstractController;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.roles.enums.MovementStatus;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;
   import flash.utils.getTimer;
   
   public class AbstractLifeObject extends AbstractPhysicObject
   {
      
      public static const EVENT_DEBUFF_CHANGE:String = "debuffChange";
      
      protected var _controller:AbstractController;
      
      private var _isMouseOver:Boolean = false;
      
      public var isHitAway:Boolean = false;
      
      protected var debuffIconLayer:Sprite;
      
      protected var debuffIcons:Object;
      
      protected var stance:Number = -1;
      
      protected var _nowshowTargetEffect:Boolean = false;
      
      public function AbstractLifeObject()
      {
         super();
         this.addAnimationListener();
         this.addDebuffIconLayer();
      }
      
      public function get outerBodyRect() : Rectangle
      {
         return null;
      }
      
      protected function addDebuffIconLayer() : void
      {
         this.debuffIcons = new Object();
         this.debuffIconLayer = new Sprite();
         this.debuffIconLayer.mouseEnabled = false;
         this.debuffIconLayer.mouseChildren = false;
         addChild(this.debuffIconLayer);
      }
      
      protected function onMouseOutLife(param1:MouseEvent) : void
      {
         this.showMouseOverEffect(false);
      }
      
      public function get movementAction() : int
      {
         return _dataProtector.readNumber(6);
      }
      
      public function setMovementAction(param1:int, param2:Boolean = true, param3:Boolean = true) : void
      {
         var _loc4_:int = this.movementAction;
         _dataProtector.writeNumber(6,param1);
         var _loc5_:int = this.movementAction2Action(this.movementAction);
         if(_loc5_ != -1)
         {
            this.setAction(_loc5_,param2,param3);
         }
         if(param2 && _loc4_ != param1)
         {
            invalidate(Invalidation.MOVEMENT_ACTION);
         }
      }
      
      public function set movementAction(param1:int) : void
      {
         this.setMovementAction(param1,true,true);
      }
      
      public function showMouseOverEffect(param1:Boolean) : void
      {
         if(param1)
         {
            this.animation.filters = [new GlowFilter(16777215,1,6,6,5)];
         }
         else
         {
            this.animation.filters = [];
         }
      }
      
      public function reset(param1:Object) : void
      {
         this.currFoothold = null;
         this.vx = this.vy = 0;
         this.isHitAway = false;
         floor = -1;
         pause = isDie = false;
         isWithoutGravity = false;
      }
      
      public function removeDebuffIcon(param1:int) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:Boolean = false;
         for(_loc2_ in this.debuffIcons)
         {
            if(this.debuffIcons[_loc2_]["type"] == param1)
            {
               this.debuffIconLayer.removeChild(this.debuffIcons[_loc2_]["icon"]);
               delete this.debuffIcons[_loc2_];
               _loc3_ = true;
            }
         }
         if(_loc3_)
         {
            this.dispatchEvent(new Event(EVENT_DEBUFF_CHANGE));
         }
         this.doLayoutDebuffIcons();
      }
      
      override protected function landedSpeedAdjust() : void
      {
         if(this.movementAction != MovementAction.ROPE && this.movementAction != MovementAction.LADDER)
         {
            setVelocity({"y":0});
         }
      }
      
      public function handleOverMe() : void
      {
         API.targetHandler.mouseOverTarget = this;
      }
      
      protected function doLayoutDebuffIcons() : void
      {
         var _loc2_:Object = null;
         var _loc3_:MovieClip = null;
         var _loc1_:int = 0;
         for each(_loc2_ in this.debuffIcons)
         {
            _loc3_ = _loc2_["icon"];
            _loc3_.x = 18 * _loc1_;
            _loc1_++;
         }
         this.debuffIconLayer.x = -this.debuffIconLayer.width / 2;
         this.debuffIconLayer.y = -40;
      }
      
      public function get controller() : AbstractController
      {
         return this._controller;
      }
      
      public function getInteractivePNG() : InteractivePNG
      {
         return animation.interactiveSprite as InteractivePNG;
      }
      
      protected function onMouseSelect(param1:MouseEvent) : void
      {
      }
      
      protected function movementAction2Action(param1:int) : int
      {
         return 0;
      }
      
      public function globalClick() : void
      {
      }
      
      public function get MobMouseOverEffectSkin() : MovieClip
      {
         return InstanceManager.createSingletonInstance("MobSelected_Effect_Skin") as MovieClip;
      }
      
      protected function onMouseOut(param1:MouseEvent) : void
      {
         this.handleOutMe();
      }
      
      public function showViewTargetEffect(param1:Boolean) : void
      {
      }
      
      protected function tickStance(param1:int) : void
      {
         if(this.stance != -1 && action == this.stance && hasReachedAnimationEnd())
         {
            this.setStance(-1);
         }
      }
      
      public function addDebuffIcon(param1:int, param2:int, param3:Boolean = false, param4:int = -1) : void
      {
         var _loc1Key_:String = param2 + "_" + param1;
         var _loc5_:MovieClip = null;
         var _loc6_:Object = this.debuffIcons[_loc1Key_];
         var _loc7_:int = getTimer();
         if(_loc6_)
         {
            _loc6_["id"] = param1;
            _loc6_["type"] = param2;
            _loc6_["isPetSkill"] = param3;
            _loc6_["duration"] = param4;
            if(param4 < 0)
            {
               _loc6_["endAt"] = -1;
            }
            else if(_loc6_["endAt"] == null || int(_loc6_["endAt"]) < _loc7_)
            {
               _loc6_["endAt"] = _loc7_ + param4;
            }
            this.doLayoutDebuffIcons();
            this.dispatchEvent(new Event(EVENT_DEBUFF_CHANGE));
            return;
         }
         if(param3)
         {
            _loc5_ = PicTool.getPetSkillPic(param1);
         }
         else
         {
            _loc5_ = PicTool.getSkillPic(param1);
         }
         this.debuffIcons[_loc1Key_] = {
            "id":param1,
            "type":param2,
            "isPetSkill":param3,
            "duration":param4,
            "endAt":(param4 >= 0 ? _loc7_ + param4 : -1),
            "icon":_loc5_
         };
         this.debuffIconLayer.addChild(_loc5_);
         _loc5_.width = _loc5_.height = 20;
         this.doLayoutDebuffIcons();
         this.dispatchEvent(new Event(EVENT_DEBUFF_CHANGE));
      }
      
      public function getDebuffInfos() : Array
      {
         var _loc2_:Object = null;
         var _loc1_:Array = [];
         for each(_loc2_ in this.debuffIcons)
         {
            _loc1_.push({
               "id":_loc2_["id"],
               "type":_loc2_["type"],
               "isPetSkill":_loc2_["isPetSkill"],
               "duration":_loc2_["duration"],
               "remainTime":(_loc2_["endAt"] >= 0 ? Math.max(0,_loc2_["endAt"] - getTimer()) : -1)
            });
         }
         return _loc1_;
      }
      
      public function get status() : int
      {
         return MovementStatus.getStatus(this.movementAction,direction);
      }
      
      protected function onEnterFrame(param1:*) : void
      {
         if(!animation)
         {
            animation.interactiveSprite.removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
            return;
         }
         if(animation.getRect(this).contains(this.mouseX,this.mouseY))
         {
            if(!this._isMouseOver)
            {
               this.onMouseOver(null);
               this._isMouseOver = true;
            }
         }
         else if(this._isMouseOver)
         {
            this.onMouseOut(null);
            this._isMouseOver = false;
         }
      }
      
      public function set selected(param1:Boolean) : void
      {
      }
      
      protected function addAnimationListener() : void
      {
         animation.interactiveSprite.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseSelect,false,0,true);
         animation.interactiveSprite.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOut,false,0,true);
         animation.interactiveSprite.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver,false,0,true);
      }
      
      public function set controller(param1:AbstractController) : void
      {
         this._controller = param1;
         if(this._controller)
         {
            this._controller.target = this;
         }
      }
      
      public function setStance(param1:Number) : void
      {
         this.stance = param1;
         if(this.stance <= 0)
         {
            this.setMovementAction(MovementAction.STAND,false);
         }
         else
         {
            this.setMovementAction(param1);
         }
      }
      
      protected function onMouseOver(param1:MouseEvent) : void
      {
         this.handleOverMe();
      }
      
      public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         return animation.checkOverMe(param1,param2);
      }
      
      public function set status(param1:int) : void
      {
         this.movementAction = MovementStatus.getMovementAction(param1);
         this.direction = MovementStatus.getDirection(param1);
      }
      
      public function handleOutMe() : void
      {
         API.targetHandler.mouseOverTarget = null;
      }
      
      override public function tickAnimation(param1:int) : void
      {
         if((this.movementAction == MovementAction.ROPE || this.movementAction == MovementAction.LADDER) && _velocity.y == 0)
         {
            stopAnimation();
         }
         else
         {
            resumeAnimation();
         }
         if(pause)
         {
            return;
         }
         super.tickAnimation(param1);
         this.tickStance(param1);
      }
   }
}

