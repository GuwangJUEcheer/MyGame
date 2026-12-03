package com.mxw.roles.avatar
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.Animation;
   import com.mxw.common.gameCommon.display.CharacterItem;
   import com.mxw.common.gameCommon.display.InteractivePNG;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   
   public class InteractiveAnimation extends Animation
   {
      
      private var _frameData:Object;
      
      private var ci:CharacterItem;
      
      private var _skinObj:Object;
      
      public function InteractiveAnimation()
      {
         super();
         this.ci = new CharacterItem();
         addChild(this.ci);
         this.interactiveSprite.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseSelect,false,0,true);
         this.interactiveSprite.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOut,false,0,true);
         this.interactiveSprite.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver,false,0,true);
      }
      
      override public function get delay() : int
      {
         return int(_crtDelays[_frame]) || 100;
      }
      
      override public function set direction(param1:int) : void
      {
         if(_direction == param1)
         {
            return;
         }
         _direction = param1;
         if(_direction == Direction.LEFT)
         {
            this.ci.scaleX = 1;
         }
         else if(_flipable)
         {
            this.ci.scaleX = -1;
         }
      }
      
      public function release() : void
      {
         this.interactiveSprite.removeEventListener(MouseEvent.MOUSE_DOWN,this.onMouseSelect);
         this.interactiveSprite.removeEventListener(MouseEvent.MOUSE_OUT,this.onMouseOut);
         this.interactiveSprite.removeEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver);
      }
      
      public function showMouseOverEffect(param1:Boolean) : void
      {
         if(param1)
         {
            filters = [new GlowFilter(16777215,1,6,6,5)];
         }
         else
         {
            filters = [];
         }
      }
      
      override public function get interactiveSprite() : DisplayObject
      {
         return this.ci;
      }
      
      override public function get totalFrames() : int
      {
         return _crtTotalFrame;
      }
      
      override public function render() : void
      {
         var _loc2_:BitmapData = null;
         var _loc1_:Object = ObjectAccessor.getFromObject(this._skinObj,[_action,_frame + ""]);
         if(_loc1_)
         {
            _loc2_ = SwfLibManager.getInstance().getBitmapDataFromClassName(ObjectAccessor.getFromObject(_loc1_,["value","className"]));
            if(_loc2_ == null)
            {
               _waitingRes = true;
               SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(_loc1_,["value","swfName"])),true,true);
               this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_MOB);
               this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_MOB));
            }
            else
            {
               _waitingRes = false;
               this.ci.data = _loc2_;
               this.ci.setOrigin(ObjectAccessor.getFromObject(_loc1_,"origin"));
               (this.interactiveSprite as InteractivePNG).drawBitmapHitArea();
            }
         }
         else
         {
            _waitingRes = true;
            this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_MOB);
            this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_MOB));
         }
      }
      
      override public function setAction(param1:int, param2:Boolean = true, param3:Boolean = false) : void
      {
         if(_action != param1 || param3)
         {
            _action = param1;
            _frame = 0;
            _pastTime = 0;
            _invalid = true;
            _actionEnd = false;
            this.calculate();
         }
         _toLoopThisAction = param2;
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         if(_isPlaying)
         {
            _pastTime += param1;
            _loc2_ = this.delay;
            if(_pastTime > _loc2_)
            {
               if(frame >= this.totalFrames - 1)
               {
                  _actionEnd = true;
                  if(!_toLoopThisAction)
                  {
                     _isPlaying = false;
                  }
               }
               else
               {
                  _actionEnd = false;
               }
               if(_toLoopThisAction)
               {
                  if(this.totalFrames > 1)
                  {
                     if(frame >= this.totalFrames - 1)
                     {
                        gotoAndStop(0);
                     }
                     else
                     {
                        nextFrame();
                     }
                  }
               }
               else if(this.totalFrames > 1)
               {
                  if(!_actionEnd)
                  {
                     nextFrame();
                  }
               }
               _pastTime -= _loc2_;
            }
            else
            {
               _actionEnd = false;
            }
            _isPlaying = true;
         }
         weatherToRender();
      }
      
      protected function onMouseSelect(param1:Event) : void
      {
      }
      
      protected function onMouseOut(param1:Event) : void
      {
         this.showMouseOverEffect(false);
      }
      
      protected function calculate() : void
      {
         var _loc2_:String = null;
         var _loc1_:Object = ObjectAccessor.getFromObject(this._skinObj,_action + "");
         _crtTotalFrame = 0;
         _crtDelays = [];
         if(_loc1_)
         {
            for(_loc2_ in _loc1_)
            {
               if(!isNaN(parseInt(_loc2_)))
               {
                  var _loc6_:int = int(_crtTotalFrame + 1);
                  _crtTotalFrame = _loc6_;
                  _crtDelays[_loc2_] = ObjectAccessor.getFromObject(_loc1_,[_loc2_ + "","delay"]) || 0;
               }
            }
         }
      }
      
      override public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         return this.ci.bitmapHitTest();
      }
      
      public function get frameData() : Object
      {
         return this._frameData;
      }
      
      protected function onMouseOver(param1:Event) : void
      {
         this.showMouseOverEffect(true);
      }
      
      public function setSkin(param1:String, param2:Array, param3:Array, param4:int = 0) : void
      {
         _invalid = true;
         var _loc5_:Object = ImgUtil.getImg(param1,param2);
         this._skinObj = ObjectAccessor.getFromObject(_loc5_,param3);
         this.setAction(param4,true);
      }
   }
}

