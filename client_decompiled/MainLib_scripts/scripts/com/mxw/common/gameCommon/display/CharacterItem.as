package com.mxw.common.gameCommon.display
{
   import com.mxw.common.API;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.events.Event;
   import flash.geom.Point;
   
   public class CharacterItem extends InteractivePNG
   {
      
      public var bmp:Bitmap;
      
      private var _hasBitmapHitDrawOnce:Boolean = false;
      
      public var bmd:BitmapData;
      
      public function CharacterItem()
      {
         super();
         this.bmp = new Bitmap();
         addChild(this.bmp);
      }
      
      public function setNeck(param1:Object, param2:Object) : void
      {
         param1 ||= {
            "x":0,
            "y":0
         };
         param2 ||= {
            "x":0,
            "y":0
         };
         x += param2.x - param1.x;
         y += param2.y - param1.y;
      }
      
      public function setHandMove(param1:Object, param2:Object) : void
      {
         param1 ||= {
            "x":0,
            "y":0
         };
         param2 ||= {
            "x":0,
            "y":0
         };
         x += param2.x - param1.x;
         y += param2.y - param1.y;
      }
      
      public function setOrigin(param1:Object) : void
      {
         if(param1 != null)
         {
            this.bmp.x = -param1.x;
            this.bmp.y = -param1.y;
         }
      }
      
      override public function drawBitmapHitArea(param1:Event = null) : void
      {
         if(this._hasBitmapHitDrawOnce == false || Boolean(API.world && this.bmp != null) && Boolean(this.bmd != null) && Boolean(API.world.testRedrawBitmap(this.bmp.localToGlobal(new Point(0,0)),this.bmd.width,this.bmd.height)))
         {
            this._hasBitmapHitDrawOnce = true;
            super.drawBitmapHitArea(param1);
         }
      }
      
      public function setNavel(param1:Object, param2:Object) : void
      {
         param1 ||= {
            "x":0,
            "y":0
         };
         param2 ||= {
            "x":0,
            "y":0
         };
         x += param2.x - param1.x;
         y += param2.y - param1.y;
      }
      
      public function setHand(param1:Object, param2:Object) : void
      {
         param1 ||= {
            "x":0,
            "y":0
         };
         param2 ||= {
            "x":0,
            "y":0
         };
         x += param2.x - param1.x;
         y += param2.y - param1.y;
      }
      
      public function set data(param1:*) : void
      {
         this.bmd = param1;
         this.bmp.bitmapData = this.bmd;
      }
      
      public function setEarOverHead(param1:Object, param2:Object) : void
      {
         param1 ||= {
            "x":0,
            "y":0
         };
         param2 ||= {
            "x":0,
            "y":0
         };
         x += param2.x - param1.x;
         y += param2.y - param1.y;
      }
      
      public function setBrow(param1:Object, param2:Object) : void
      {
         param1 ||= {
            "x":0,
            "y":0
         };
         param2 ||= {
            "x":0,
            "y":0
         };
         x += param2.x - param1.x;
         y += param2.y - param1.y;
      }
      
      public function setEarBelowHead(param1:Object, param2:Object) : void
      {
         param1 ||= {
            "x":0,
            "y":0
         };
         param2 ||= {
            "x":0,
            "y":0
         };
         x += param2.x - param1.x;
         y += param2.y - param1.y;
      }
      
      public function setBmd(param1:*) : void
      {
         this.bmd = param1;
      }
   }
}

