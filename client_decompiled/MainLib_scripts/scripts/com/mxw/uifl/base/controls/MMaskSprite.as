package com.mxw.uifl.base.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.ITick;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.utils.getTimer;
   
   public class MMaskSprite extends MovieClip implements ITick
   {
      
      public static const LEFT:String = "left";
      
      public static const RIGHT:String = "right";
      
      public static const TOP:String = "top";
      
      public static const BOTTOM:String = "bottom";
      
      private var _overTime:int = 0;
      
      public var display:DisplayObject;
      
      private var _percent:Number = 0;
      
      private var _curPercent:Number = 0;
      
      private var _dis:Number = 0;
      
      public var maxTime:int = 500;
      
      public var myMask:DisplayObject;
      
      public var direction:String = "left";
      
      public function MMaskSprite()
      {
         super();
         if(!this.display)
         {
            this.display = getChildAt(0);
         }
         if(!this.myMask)
         {
            this.myMask = new Shape();
            addChild(this.myMask);
            this.display.mask = this.myMask;
         }
         this.drawMask();
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,width,height);
         graphics.endFill();
      }
      
      public function set percent(param1:Number) : void
      {
         API.customHander.removeTick(this);
         this._curPercent = this._percent;
         this._dis = param1 - this._percent;
         this._overTime = getTimer();
         API.customHander.addTick(this);
         this.drawMask();
      }
      
      public function get percent() : Number
      {
         return this._percent;
      }
      
      public function reset() : void
      {
         API.customHander.removeTick(this);
         this._curPercent = 0;
         this._overTime = 0;
         this._dis = 0;
      }
      
      protected function drawMask() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Graphics = null;
         if(isNaN(this._percent))
         {
            return;
         }
         if(this.myMask is Shape)
         {
            _loc3_ = Shape(this.myMask).graphics;
         }
         else if(this.myMask is Sprite)
         {
            _loc3_ = Sprite(this.myMask).graphics;
         }
         _loc3_.clear();
         _loc3_.beginFill(16777215,0);
         switch(this.direction)
         {
            case LEFT:
               _loc1_ = this._percent * width / 100;
               _loc2_ = height;
               _loc3_.drawRect(0,0,_loc1_,_loc2_);
               break;
            case RIGHT:
               _loc1_ = this._percent * width / 100;
               _loc2_ = height;
               _loc3_.drawRect(width - _loc1_,0,_loc1_,_loc2_);
               break;
            case TOP:
               _loc1_ = width;
               _loc2_ = this._percent * height / 100;
               _loc3_.drawRect(0,0,_loc1_,_loc2_);
               break;
            case BOTTOM:
               _loc1_ = width;
               _loc2_ = this._percent * height / 100;
               _loc3_.drawRect(0,height - _loc2_,_loc1_,_loc2_);
         }
         this.myMask.width = _loc1_;
         this.myMask.height = _loc2_;
         _loc3_.endFill();
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:int = getTimer() - this._overTime;
         this._percent = this._curPercent + this._dis * (_loc2_ / this.maxTime);
         if(_loc2_ >= this.maxTime)
         {
            this._percent = this._curPercent + this._dis;
            this._curPercent = 0;
            this._dis = 0;
            this._overTime = 0;
            API.customHander.removeTick(this);
         }
         this.drawMask();
      }
   }
}

