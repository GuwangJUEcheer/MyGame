package com.mxw.uifl.controls.jingMai
{
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class PointItem extends Sprite
   {
      
      private static const PANEL_WIDTH:Number = 190;
      
      private static const TEXT_WIDTH:Number = 40;
      
      public static const LEFT:String = "left";
      
      public static const RIGHT:String = "right";
      
      public static const RIGHT_TOP:String = "rightTop";
      
      public static const LEFT_TOP:String = "leftTop";
      
      public var pointBtn:PointButton;
      
      public var index:int;
      
      private var _light:Boolean = false;
      
      private var _label:MGlowLabel;
      
      public var clickFun:Function;
      
      public var direction:String;
      
      public function PointItem()
      {
         super();
         mouseEnabled = true;
         mouseChildren = false;
         buttonMode = true;
         useHandCursor = true;
         this._label = new MGlowLabel();
         this._label.color = 16777215;
         this._label.setSize(42,18);
         this._label.adjustContent = false;
         this._label.enableScrollText = true;
         this._label.showTip = false;
         addChild(this._label);
         this._label.buttonMode = true;
         this._label.useHandCursor = true;
         this.pointBtn.addEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         this.pointBtn.addEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         this._label.addEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         this._label.addEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         this._label.addEventListener(MouseEvent.CLICK,this.clickHandler);
         this.pointBtn.addEventListener(MouseEvent.CLICK,this.clickHandler);
         addEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         addEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         addEventListener(MouseEvent.CLICK,this.clickHandler);
      }
      
      public function destroy() : void
      {
         removeEventListener(MouseEvent.CLICK,this.clickHandler);
         removeEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         removeEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         this._label.removeEventListener(MouseEvent.CLICK,this.clickHandler);
         this._label.removeEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         this._label.removeEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         this.pointBtn.removeEventListener(MouseEvent.CLICK,this.clickHandler);
         this.pointBtn.removeEventListener(MouseEvent.ROLL_OUT,this.outHandler);
         this.pointBtn.removeEventListener(MouseEvent.ROLL_OVER,this.overHandler);
         this.pointBtn.destroy();
         removeChild(this._label);
         removeChild(this.pointBtn);
      }
      
      private function clickHandler(param1:MouseEvent) : void
      {
         if(this.clickFun != null)
         {
            this.clickFun(this.index);
         }
      }
      
      private function outHandler(param1:MouseEvent) : void
      {
         this.pointBtn.outHandler();
         var _loc2_:* = parent.parent.parent;
         _loc2_.clearPoint();
      }
      
      public function get position() : Point
      {
         var _loc1_:Point = new Point();
         _loc1_.x = x + this.pointBtn.width / 2;
         _loc1_.y = y + this.pointBtn.height / 2;
         return _loc1_;
      }
      
      private function overHandler(param1:MouseEvent) : void
      {
         this.pointBtn.overHandler();
         var _loc2_:* = parent.parent.parent;
         _loc2_.updatePoint(this.index);
      }
      
      public function set text(param1:String) : void
      {
         var _loc4_:Point = null;
         var _loc5_:Point = null;
         var _loc2_:uint = 2365460;
         var _loc3_:uint = 12165493;
         graphics.clear();
         graphics.lineStyle(1,_loc2_);
         graphics.beginFill(_loc3_);
         if(this.direction == LEFT || this.direction == LEFT_TOP)
         {
            _loc5_ = new Point(this.pointBtn.width / 2,this.pointBtn.height / 2);
            _loc4_ = new Point();
            _loc4_.y = _loc5_.y;
            _loc4_.x = _loc5_.x - Math.abs(this.position.x - TEXT_WIDTH - 6);
            if(this.direction == LEFT_TOP)
            {
               this._label.setPosition(_loc4_.x - TEXT_WIDTH - 8,-23);
               graphics.drawCircle(_loc4_.x - 2,_loc4_.y - 18,3);
               graphics.lineStyle(1,_loc2_);
               graphics.moveTo(_loc5_.x + 1,_loc4_.y);
               graphics.lineTo(_loc5_.x + 1,_loc4_.y - 19);
               graphics.lineTo(_loc5_.x - 1,_loc4_.y - 19);
               graphics.lineTo(_loc5_.x - 1,_loc4_.y);
               graphics.lineStyle(1,_loc3_);
               graphics.lineTo(_loc5_.x + 1,_loc4_.y);
               _loc4_.y = _loc5_.y = _loc4_.y - 18;
               --_loc5_.x;
            }
            else
            {
               this._label.setPosition(_loc4_.x - TEXT_WIDTH - 8,-5);
               graphics.drawCircle(_loc4_.x - 2,_loc4_.y,3);
            }
            this._label.align = "right";
         }
         else if(this.direction == RIGHT || this.direction == RIGHT_TOP)
         {
            _loc4_ = new Point(this.pointBtn.width / 2,this.pointBtn.height / 2);
            _loc5_ = new Point();
            _loc5_.y = _loc4_.y;
            _loc5_.x = _loc4_.x + PointItem.PANEL_WIDTH - this.position.x - TEXT_WIDTH - 6;
            if(this.direction == RIGHT_TOP)
            {
               this._label.setPosition(_loc5_.x + 8,-25);
               graphics.drawCircle(_loc5_.x + 2,_loc4_.y - 18,3);
               graphics.lineStyle(1,_loc2_);
               graphics.moveTo(_loc4_.x + 1,_loc4_.y);
               graphics.lineTo(_loc4_.x + 1,_loc4_.y - 19);
               graphics.lineTo(_loc4_.x - 1,_loc4_.y - 19);
               graphics.lineTo(_loc4_.x - 1,_loc4_.y);
               graphics.lineStyle(1,_loc3_);
               graphics.lineTo(_loc4_.x + 1,_loc4_.y);
               _loc4_.y = _loc5_.y = _loc4_.y - 18;
               _loc4_.x += 1;
            }
            else
            {
               graphics.drawCircle(_loc5_.x + 2,_loc4_.y,3);
               this._label.setPosition(_loc5_.x + 8,-5);
            }
            this._label.align = "left";
         }
         this._label.text = param1;
         graphics.lineStyle(1,_loc2_);
         graphics.moveTo(_loc4_.x,_loc4_.y - 1);
         graphics.lineTo(_loc5_.x,_loc5_.y - 1);
         graphics.lineStyle(1,_loc3_);
         graphics.lineTo(_loc5_.x - 1,_loc5_.y + 1);
         graphics.lineStyle(1,_loc2_);
         graphics.lineTo(_loc4_.x,_loc4_.y + 1);
         graphics.lineStyle(1,_loc3_);
         graphics.lineTo(_loc4_.x,_loc4_.y - 1);
         graphics.endFill();
      }
      
      public function set light(param1:Boolean) : void
      {
         this._light = param1;
         this.pointBtn.isLight = this._light;
         if(this._light)
         {
            this._label.color = 16635392;
         }
         else
         {
            this._label.color = 16777215;
         }
      }
   }
}

