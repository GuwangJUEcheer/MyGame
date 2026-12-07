package com.mxw.uifl.controls.sage
{
   import flash.display.GradientType;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class SageButton extends Sprite
   {
      
      private var _width:Number;
      
      private var _height:Number;
      
      private var _accent:uint;
      
      private var _usable:Boolean = true;
      
      private var _hover:Boolean = false;
      
      private var _action:Function;
      
      private var _main:TextField;
      
      private var _sub:TextField;
      
      public function SageButton(param1:Number, param2:Number, param3:uint, param4:Function)
      {
         super();
         this._width = param1;
         this._height = param2;
         this._accent = param3;
         this._action = param4;
         this._main = this.createText(13,true);
         this._sub = this.createText(10,false);
         buttonMode = true;
         mouseChildren = false;
         addEventListener(MouseEvent.ROLL_OVER,this.onOver);
         addEventListener(MouseEvent.ROLL_OUT,this.onOut);
         addEventListener(MouseEvent.CLICK,this.onClick);
         this.setLabel("","");
      }
      
      public static function mix(param1:uint, param2:uint, param3:Number) : uint
      {
         var _loc4_:int = int((param1 >> 16 & 0xFF) * (1 - param3) + (param2 >> 16 & 0xFF) * param3);
         var _loc5_:int = int((param1 >> 8 & 0xFF) * (1 - param3) + (param2 >> 8 & 0xFF) * param3);
         var _loc6_:int = int((param1 & 0xFF) * (1 - param3) + (param2 & 0xFF) * param3);
         return _loc4_ << 16 | _loc5_ << 8 | _loc6_;
      }
      
      private function createText(param1:int, param2:Boolean) : TextField
      {
         var _loc3_:TextField = new TextField();
         _loc3_.selectable = false;
         _loc3_.mouseEnabled = false;
         _loc3_.width = this._width;
         _loc3_.height = param1 + 8;
         _loc3_.defaultTextFormat = new TextFormat("Microsoft YaHei",param1,16777215,param2,null,null,null,null,"center");
         addChild(_loc3_);
         return _loc3_;
      }
      
      public function setLabel(param1:String, param2:String = "") : void
      {
         this._main.text = param1;
         this._sub.text = param2;
         this._main.y = param2 == "" ? (this._height - 21) / 2 : 3;
         this._sub.y = this._height - 17;
         this.draw();
      }
      
      public function setAccent(param1:uint) : void
      {
         this._accent = param1;
         this.draw();
      }
      
      public function setUsable(param1:Boolean) : void
      {
         this._usable = param1;
         buttonMode = param1;
         this.draw();
      }
      
      private function draw() : void
      {
         var _loc1_:uint = this._usable ? this._accent : 5195355;
         var _loc2_:uint = SageButton.mix(_loc1_,16777215,this._hover && this._usable ? 0.45 : 0.28);
         var _loc3_:uint = SageButton.mix(_loc1_,0,0.4);
         var _loc4_:Matrix = new Matrix();
         _loc4_.createGradientBox(this._width,this._height,Math.PI / 2,0,0);
         graphics.clear();
         graphics.lineStyle(1,SageButton.mix(_loc1_,16777215,0.6),this._usable ? 0.9 : 0.4);
         graphics.beginGradientFill(GradientType.LINEAR,[_loc2_,_loc1_,_loc3_],[1,1,1],[0,110,255],_loc4_);
         graphics.drawRoundRect(0,0,this._width,this._height,9,9);
         graphics.endFill();
         graphics.lineStyle();
         graphics.beginFill(16777215,this._usable ? 0.16 : 0.05);
         graphics.drawRoundRect(2,2,this._width - 4,this._height / 2 - 2,7,7);
         graphics.endFill();
         this._main.alpha = this._sub.alpha = this._usable ? 1 : 0.55;
         this.filters = this._usable && this._hover ? [new GlowFilter(_loc1_,0.9,12,12,2,2)] : [];
      }
      
      private function onOver(param1:MouseEvent) : void
      {
         this._hover = true;
         this.draw();
      }
      
      private function onOut(param1:MouseEvent) : void
      {
         this._hover = false;
         this.draw();
      }
      
      private function onClick(param1:MouseEvent) : void
      {
         if(this._usable && this._action != null)
         {
            this._action();
         }
      }
   }
}

