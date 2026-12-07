package com.mxw.common.ui.chat
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   
   public class BitmapScale9Grid extends Sprite
   {
      
      private var arrow:Bitmap;
      
      private var _text:TextWithFace;
      
      private var _showBmp:Bitmap;
      
      private var nw:Bitmap;
      
      private var se:Bitmap;
      
      private var c:Bitmap;
      
      private var sw:Bitmap;
      
      private var e:Bitmap;
      
      private var _sprite:Sprite;
      
      private var n:Bitmap;
      
      private var w:Bitmap;
      
      private var s:Bitmap;
      
      private var ne:Bitmap;
      
      public function BitmapScale9Grid(param1:Object)
      {
         var _loc2_:String = null;
         super();
         for(_loc2_ in param1)
         {
            if(_loc2_ == "nw")
            {
               this.nw = param1[_loc2_];
            }
            else if(_loc2_ == "w")
            {
               this.w = param1[_loc2_];
            }
            else if(_loc2_ == "sw")
            {
               this.sw = param1[_loc2_];
            }
            else if(_loc2_ == "c")
            {
               this.c = param1[_loc2_];
            }
            else if(_loc2_ == "n")
            {
               this.n = param1[_loc2_];
            }
            else if(_loc2_ == "s")
            {
               this.s = param1[_loc2_];
            }
            else if(_loc2_ == "ne")
            {
               this.ne = param1[_loc2_];
            }
            else if(_loc2_ == "e")
            {
               this.e = param1[_loc2_];
            }
            else if(_loc2_ == "se")
            {
               this.se = param1[_loc2_];
            }
            else if(_loc2_ == "arrow")
            {
               this.arrow = param1[_loc2_];
            }
         }
         this.init();
      }
      
      private function init() : void
      {
         this.mouseChildren = this.mouseEnabled = false;
         this._sprite = new Sprite();
         this.nw.x = 0;
         this.nw.y = 0;
         this._sprite.addChild(this.nw);
         this.n.x = this.nw.width;
         this.n.y = 0;
         this._sprite.addChild(this.n);
         this.ne.x = this.nw.width + this.n.width;
         this.ne.y = 0;
         this._sprite.addChild(this.ne);
         this.w.x = 0;
         this.w.y = this.nw.height;
         this._sprite.addChild(this.w);
         this.sw.x = 0;
         this.sw.y = this.nw.height + this.w.height;
         this._sprite.addChild(this.sw);
         this.c.x = this.nw.width;
         this.c.y = this.nw.height;
         this._sprite.addChild(this.c);
         this.s.x = this.sw.width;
         this.s.y = this.nw.height + this.w.height;
         this._sprite.addChild(this.s);
         this.se.x = this.nw.width + this.n.width;
         this.se.y = this.nw.height + this.w.height;
         this._sprite.addChild(this.se);
         this.e.x = this.nw.width + this.n.width;
         this.e.y = this.nw.height;
         this._sprite.addChild(this.e);
         this.arrow.x = 0;
         this.arrow.y = -this.arrow.height;
         this._sprite.x = this.arrow.x - (this._sprite.width - this.arrow.width) / 2;
         this._sprite.y = this.arrow.y - (this._sprite.height - this.s.height);
         this.addChild(this.arrow);
         this._text = new TextWithFace();
         this.addChild(this._text);
      }
      
      public function set text(param1:String) : void
      {
         this._text.setText(param1);
         this.refurbishSize();
      }
      
      private function drawBmp() : void
      {
         var _loc1_:BitmapData = new BitmapData(this._sprite.width,this._sprite.height,true,0);
         _loc1_.draw(this._sprite);
         if(this._showBmp)
         {
            this._showBmp.bitmapData = _loc1_;
         }
         else
         {
            this._showBmp = new Bitmap(_loc1_,"auto",true);
         }
         this._showBmp.x = this._sprite.x;
         this._showBmp.y = this._sprite.y;
         this.addChildAt(this._showBmp,0);
      }
      
      public function refurbishSize() : void
      {
         var _loc1_:Number = this._text.getTextWidth();
         var _loc2_:Number = this._text.getTextHeight();
         this.c.width = _loc1_;
         this.c.height = _loc2_;
         this.w.height = this.c.height;
         this.sw.y = this.w.height + this.nw.height;
         this.n.width = this.c.width;
         this.s.width = this.c.width;
         this.s.y = this.sw.y;
         this.ne.x = this.n.width + this.nw.width;
         this.e.x = this.ne.x;
         this.e.height = this.c.height;
         this.se.x = this.ne.x;
         this.se.y = this.sw.y;
         this._sprite.x = this.arrow.x - (this._sprite.width - this.arrow.width) / 2;
         this._sprite.y = this.arrow.y - (this._sprite.height - this.s.height);
         this._text.x = this._sprite.x + this.c.x;
         this._text.y = this._sprite.y + this.c.y;
         this.drawBmp();
      }
   }
}

