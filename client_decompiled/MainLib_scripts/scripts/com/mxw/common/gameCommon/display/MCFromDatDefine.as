package com.mxw.common.gameCommon.display
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.managers.SwfLibEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.utils.getTimer;
   
   public class MCFromDatDefine extends MovieClip
   {
      
      protected var _direction:Number = Direction.LEFT;
      
      public var _actionEnd:Boolean = false;
      
      public var onSwfLoaded:Function;
      
      protected var _autoTick:Boolean = false;
      
      protected var lastLoopTime:int;
      
      private var _mcFrame:int;
      
      protected var _frameTime:int = 10;
      
      protected var _pastTime:int = 0;
      
      protected var _once:Boolean = false;
      
      private var _effectName:String;
      
      protected var _fps:int = 100;
      
      protected var _totalTime:int;
      
      private var _mc:MovieClip;
      
      public var pause:Boolean = false;
      
      private var _datObj:Object;
      
      public function MCFromDatDefine(param1:String)
      {
         super();
         this._effectName = param1;
         this.create();
      }
      
      public function get once() : Boolean
      {
         return this._once;
      }
      
      public function set once(param1:Boolean) : void
      {
         this._once = param1;
      }
      
      public function tick(param1:int) : void
      {
         this._pastTime += param1;
         this.tickAnimation(this._pastTime);
      }
      
      public function set direction(param1:Number) : void
      {
         if(this._direction == param1)
         {
            return;
         }
         this._direction = param1;
         if(this._mc)
         {
            if(this._direction == Direction.LEFT)
            {
               this._mc.scaleX = 1;
            }
            else
            {
               this._mc.scaleX = -1;
            }
         }
      }
      
      public function set fps(param1:int) : void
      {
         this._fps = param1;
         this._frameTime = 1000 / this._fps;
         this.calculate();
      }
      
      public function get mc() : MovieClip
      {
         return this._mc;
      }
      
      public function get direction() : Number
      {
         return this._direction;
      }
      
      public function set autoTick(param1:Boolean) : void
      {
         this._autoTick = param1;
         if(this._autoTick)
         {
            this.lastLoopTime = getTimer();
            addEventListener(Event.ENTER_FRAME,this.loop);
         }
         else
         {
            removeEventListener(Event.ENTER_FRAME,this.loop);
         }
      }
      
      public function set frame(param1:int) : void
      {
         this._mcFrame = param1;
         if(this._mc)
         {
            this._mc.gotoAndStop(param1);
         }
      }
      
      protected function calculate() : void
      {
         this._totalTime = this._datObj.frameCount * this._frameTime;
      }
      
      public function actionEnd() : Boolean
      {
         return this._actionEnd;
      }
      
      private function onSwfComplete(param1:SwfLibEvent) : void
      {
         if(param1.swfUrl == ImgUtil.getFullSwfName(this._datObj.swfName))
         {
            SwfLibManager.getInstance().removeEventListener(SwfLibEvent.SWF_COMPLETE,this.onSwfComplete);
            this._mc = InstanceManager.createInstance(this._datObj.className);
            this._mc.gotoAndStop(this.frame == 0 ? 1 : this.frame);
            addChildAt(this._mc,0);
            if(this._direction == Direction.LEFT)
            {
               this._mc.scaleX = 1;
            }
            else
            {
               this._mc.scaleX = -1;
            }
            this.calculate();
            if(this.onSwfLoaded != null)
            {
               this.onSwfLoaded();
            }
         }
      }
      
      private function loop(param1:Event) : void
      {
         var _loc2_:int = this.lastLoopTime;
         var _loc3_:int = getTimer();
         this.lastLoopTime = _loc3_;
         this.tick(_loc3_ - _loc2_);
      }
      
      public function get frame() : int
      {
         return this._mcFrame;
      }
      
      public function tickAnimation(param1:int) : void
      {
         if(this.pause)
         {
            return;
         }
         var _loc2_:int = this._pastTime / this._frameTime % this._datObj.frameCount + 1;
         if(this.once)
         {
            if(this._pastTime > this._datObj.frameCount * this._frameTime)
            {
               this._actionEnd = true;
               this.pause = true;
            }
            else
            {
               this.frame = _loc2_;
            }
         }
         else
         {
            this.frame = _loc2_;
         }
      }
      
      public function hasReachedAnimationEnd() : Boolean
      {
         return this._pastTime > this._totalTime;
      }
      
      public function get totalTime() : int
      {
         return this._totalTime;
      }
      
      public function get autoTick() : Boolean
      {
         return this._autoTick;
      }
      
      private function create() : void
      {
         var _loc1_:Object = null;
         if(this._effectName.indexOf("Effect_PaiHangBang") == 0)
         {
            _loc1_ = {
               "className":this._effectName,
               "frameCount":1,
               "swfName":"Effect_PaiHangBang"
            };
         }
         else if(this._effectName.indexOf("Effect_RenShuJingJie") == 0)
         {
            _loc1_ = {
               "className":this._effectName,
               "frameCount":1,
               "swfName":"Effect_RenShuJingJie"
            };
         }
         else if(this._effectName.indexOf("minimap_") == 0)
         {
            _loc1_ = {
               "className":this._effectName,
               "frameCount":1,
               "swfName":"Effect_mapHelper"
            };
         }
         else if(this._effectName.indexOf("Effect_PathFindingTip") == 0)
         {
            _loc1_ = {
               "className":this._effectName,
               "frameCount":40,
               "swfName":this._effectName
            };
         }
         else if(this._effectName.indexOf("Effect_EliteMob_") == 0)
         {
            _loc1_ = {
               "className":this._effectName,
               "frameCount":1,
               "swfName":"Effect_EliteMob"
            };
         }
         else if(this._effectName.indexOf("Effect_KuaFuShenQi_") == 0)
         {
            _loc1_ = {
               "className":this._effectName,
               "frameCount":80,
               "swfName":"Effect_KuaFuShenQi"
            };
         }
         else if(this._effectName.indexOf("Effect_LianZhanGuanHuan") == 0)
         {
            _loc1_ = {
               "className":this._effectName,
               "frameCount":80,
               "swfName":this._effectName
            };
         }
         else
         {
            _loc1_ = ImgUtil.getImg(ImgType.Etc,"mcEffect");
            _loc1_ = ObjectAccessor.getFromObject(_loc1_,this._effectName);
         }
         if(_loc1_)
         {
            this._datObj = _loc1_;
            if(SwfLibManager.getInstance().hasPicLoaded(_loc1_.className))
            {
               this._mc = InstanceManager.createInstance(_loc1_.className);
               this._mc.gotoAndStop(1);
               addChildAt(this._mc,0);
               if(this._direction == Direction.LEFT)
               {
                  this._mc.scaleX = 1;
               }
               else
               {
                  this._mc.scaleX = -1;
               }
               this.calculate();
            }
            else
            {
               SwfLibManager.getInstance().addEventListener(SwfLibEvent.SWF_COMPLETE,this.onSwfComplete,false,0,true);
               SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(_loc1_.swfName));
            }
         }
      }
   }
}

