package com.mxw.common.ui.chat
{
   import flash.display.Bitmap;
   import flash.display.Sprite;
   
   public class ChatBalloon extends Sprite
   {
      
      public static const CHAR_0:String = "char_0";
      
      public static const NPC:String = "npc";
      
      private var bit0:Bitmap;
      
      private var bit1:Bitmap;
      
      private var bit2:Bitmap;
      
      private var bit4:Bitmap;
      
      private var bit5:Bitmap;
      
      private var bit6:Bitmap;
      
      private var bit8:Bitmap;
      
      private var bit7:Bitmap;
      
      private var _bitmapScale9Grid:BitmapScale9Grid;
      
      private var bit9:Bitmap;
      
      private var bit3:Bitmap;
      
      public var obj:Object = {};
      
      public function ChatBalloon()
      {
         super();
         this.initClass();
      }
      
      private function initClass() : void
      {
      }
      
      public function set text(param1:String) : void
      {
         this._bitmapScale9Grid.text = param1;
      }
      
      public function set skin(param1:String) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:* = undefined;
         var _loc9_:* = undefined;
         var _loc10_:* = undefined;
         var _loc11_:* = undefined;
         var _loc12_:* = undefined;
         var _loc13_:* = undefined;
         var _loc14_:* = undefined;
         var _loc15_:* = undefined;
         var _loc16_:* = undefined;
         var _loc17_:* = undefined;
         var _loc18_:* = undefined;
         var _loc19_:* = undefined;
         var _loc20_:* = undefined;
         var _loc21_:* = undefined;
         if(param1 == "char_0")
         {
            _loc2_ = new char_0_arrow(0,0);
            this.bit0 = new Bitmap(_loc2_);
            _loc3_ = new char_0_nw(0,0);
            this.bit1 = new Bitmap(_loc3_);
            _loc4_ = new char_0_n(0,0);
            this.bit2 = new Bitmap(_loc4_);
            _loc5_ = new char_0_ne(0,0);
            this.bit3 = new Bitmap(_loc5_);
            _loc6_ = new char_0_e(0,0);
            this.bit4 = new Bitmap(_loc6_);
            _loc7_ = new char_0_w(0,0);
            this.bit5 = new Bitmap(_loc7_);
            _loc8_ = new char_0_sw(0,0);
            this.bit6 = new Bitmap(_loc8_);
            _loc9_ = new char_0_s(0,0);
            this.bit7 = new Bitmap(_loc9_);
            _loc10_ = new char_0_se(0,0);
            this.bit8 = new Bitmap(_loc10_);
            _loc11_ = new char_0_c(0,0);
            this.bit9 = new Bitmap(_loc11_);
         }
         else if(param1 == "npc")
         {
            _loc12_ = new npc_arrow(0,0);
            this.bit0 = new Bitmap(_loc12_);
            _loc13_ = new npc_nw(0,0);
            this.bit1 = new Bitmap(_loc13_);
            _loc14_ = new npc_n(0,0);
            this.bit2 = new Bitmap(_loc14_);
            _loc15_ = new npc_ne(0,0);
            this.bit3 = new Bitmap(_loc15_);
            _loc16_ = new npc_e(0,0);
            this.bit4 = new Bitmap(_loc16_);
            _loc17_ = new npc_w(0,0);
            this.bit5 = new Bitmap(_loc17_);
            _loc18_ = new npc_sw(0,0);
            this.bit6 = new Bitmap(_loc18_);
            _loc19_ = new npc_s(0,0);
            this.bit7 = new Bitmap(_loc19_);
            _loc20_ = new npc_se(0,0);
            this.bit8 = new Bitmap(_loc20_);
            _loc21_ = new npc_c(0,0);
            this.bit9 = new Bitmap(_loc21_);
         }
         this.obj.arrow = this.bit0;
         this.obj.nw = this.bit1;
         this.obj.n = this.bit2;
         this.obj.ne = this.bit3;
         this.obj.e = this.bit4;
         this.obj.w = this.bit5;
         this.obj.sw = this.bit6;
         this.obj.s = this.bit7;
         this.obj.se = this.bit8;
         this.obj.c = this.bit9;
         this._bitmapScale9Grid = new BitmapScale9Grid(this.obj);
         this.addChild(this._bitmapScale9Grid);
      }
      
      public function get skin() : String
      {
         return null;
      }
   }
}

