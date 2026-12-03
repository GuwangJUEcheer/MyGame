package com.mxw.uifl.controls
{
   import com.mxw.common.ui.Style;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class GirdCool extends Sprite
   {
      
      private var _mask:Shape;
      
      private var _coolTime:int;
      
      private var _ellipse:int;
      
      private var _lastTime:int = 0;
      
      private var _color:uint;
      
      private var _alp:Number;
      
      private var _board:Number;
      
      private var _g:Graphics;
      
      private var _radius:int;
      
      public function GirdCool(param1:uint = 0, param2:Number = 0.8, param3:Number = 42, param4:int = 10, param5:Boolean = true)
      {
         super();
         this._color = param1;
         this._alp = param2;
         this._board = param3;
         this._radius = Math.sqrt(param3 * param3 * 2) / 2;
         this._ellipse = param4;
         if(param5)
         {
            this.addEventListener(Event.ADDED_TO_STAGE,this.onAddToStageHand);
         }
         this.init();
      }
      
      public function setCoolDown(param1:int, param2:int) : void
      {
         this._lastTime = param1;
         this._coolTime = param2;
         this.draw();
      }
      
      private function draw() : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc1_:Number = this._lastTime / this._coolTime * 360;
         this._g.clear();
         this._g.beginFill(this._color,this._alp);
         this._g.moveTo(this._board,this._board / 2);
         this._g.lineTo(this._board / 2,this._board / 2);
         var _loc4_:Number = this._board / 2;
         if(_loc1_ <= 45)
         {
            _loc3_ = _loc4_ + Math.sin(_loc1_ * Math.PI / 180) * this._radius;
            this._g.lineTo(this._board,_loc3_);
            this._g.lineTo(this._board,this._board);
            this._g.lineTo(0,this._board);
            this._g.lineTo(0,0);
            this._g.lineTo(this._board,0);
            this._g.lineTo(this._board,this._board / 2);
            this._g.endFill();
         }
         else if(_loc1_ < 135)
         {
            _loc2_ = _loc4_ + Math.cos(_loc1_ * Math.PI / 180) * this._radius;
            this._g.lineTo(_loc2_,this._board);
            this._g.lineTo(0,this._board);
            this._g.lineTo(0,0);
            this._g.lineTo(this._board,0);
            this._g.lineTo(this._board,this._board / 2);
            this._g.endFill();
         }
         else if(_loc1_ < 225)
         {
            _loc3_ = _loc4_ + Math.sin(_loc1_ * Math.PI / 180) * this._radius;
            this._g.lineTo(0,_loc3_);
            this._g.lineTo(0,0);
            this._g.lineTo(this._board,0);
            this._g.lineTo(this._board,this._board / 2);
            this._g.endFill();
         }
         else if(_loc1_ < 315)
         {
            _loc2_ = _loc4_ + Math.cos(_loc1_ * Math.PI / 180) * this._radius;
            this._g.lineTo(_loc2_,0);
            this._g.lineTo(this._board,0);
            this._g.lineTo(this._board,this._board / 2);
            this._g.endFill();
         }
         else if(_loc1_ <= 360)
         {
            _loc3_ = _loc4_ + Math.sin(_loc1_ * Math.PI / 180) * this._radius;
            this._g.lineTo(this._board,_loc3_);
            this._g.lineTo(this._board,this._board / 2);
            this._g.endFill();
         }
         else
         {
            this.destroy();
         }
      }
      
      private function init() : void
      {
         this._g = this.graphics;
         this._g.clear();
         this._g.beginFill(this._color,this._alp);
         this._g.drawRect(0,0,this._board,this._board);
         this._g.endFill();
         this.rotation = -90;
         this.x = 0;
         this.y = 0;
         this._mask = new Shape();
         this._mask.graphics.beginFill(16711680);
         this._mask.graphics.drawRoundRect(0,0,this._board,this._board,this._ellipse);
         this._mask.graphics.endFill();
         this.addChild(this._mask);
         this.mask = this._mask;
      }
      
      private function onAddToStageHand(param1:Event) : void
      {
         Sprite(this.parent).filters = Style.getDisableFilter();
      }
      
      override public function set y(param1:Number) : void
      {
         super.y = param1 + this._board;
      }
      
      override public function set x(param1:Number) : void
      {
         super.x = param1;
      }
      
      public function destroy() : void
      {
         this._g.clear();
         if(this.parent)
         {
            Sprite(this.parent).filters = [];
            this.parent.removeChild(this);
         }
      }
   }
}

