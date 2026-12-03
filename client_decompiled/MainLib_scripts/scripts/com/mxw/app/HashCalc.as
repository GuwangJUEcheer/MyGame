package com.mxw.app
{
   import flash.utils.ByteArray;
   
   public class HashCalc
   {
      
      private var a:uint;
      
      private var c:uint;
      
      private var b:uint;
      
      public function HashCalc()
      {
         super();
      }
      
      public function ComputeHash(param1:ByteArray) : uint
      {
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         var _loc7_:uint = 0;
         var _loc2_:int = int(param1.length);
         this.a = this.b = 2654435769;
         this.c = 0;
         var _loc3_:* = 0;
         while(_loc3_ + 12 <= _loc2_)
         {
            _loc4_ = uint(param1[_loc3_++] & 0xFF);
            _loc5_ = uint(param1[_loc3_++] & 0xFF);
            _loc6_ = uint(param1[_loc3_++] & 0xFF);
            _loc7_ = uint(param1[_loc3_++] & 0xFF);
            this.a += _loc4_ | _loc5_ << 8 | _loc6_ << 16 | _loc7_ << 24;
            _loc4_ = uint(param1[_loc3_++] & 0xFF);
            _loc5_ = uint(param1[_loc3_++] & 0xFF);
            _loc6_ = uint(param1[_loc3_++] & 0xFF);
            _loc7_ = uint(param1[_loc3_++] & 0xFF);
            this.b += _loc4_ | _loc5_ << 8 | _loc6_ << 16 | _loc7_ << 24;
            _loc4_ = uint(param1[_loc3_++] & 0xFF);
            _loc5_ = uint(param1[_loc3_++] & 0xFF);
            _loc6_ = uint(param1[_loc3_++] & 0xFF);
            _loc7_ = uint(param1[_loc3_++] & 0xFF);
            this.c += _loc4_ | _loc5_ << 8 | _loc6_ << 16 | _loc7_ << 24;
            this.Mix();
         }
         this.c += _loc2_ as uint;
         if(_loc3_ < _loc2_)
         {
            this.a += param1[_loc3_++];
         }
         if(_loc3_ < _loc2_)
         {
            this.a += (param1[_loc3_++] as uint) << 8;
         }
         if(_loc3_ < _loc2_)
         {
            this.a += (param1[_loc3_++] as uint) << 16;
         }
         if(_loc3_ < _loc2_)
         {
            this.a += (param1[_loc3_++] as uint) << 24;
         }
         if(_loc3_ < _loc2_)
         {
            this.b += param1[_loc3_++] as uint;
         }
         if(_loc3_ < _loc2_)
         {
            this.b += (param1[_loc3_++] as uint) << 8;
         }
         if(_loc3_ < _loc2_)
         {
            this.b += (param1[_loc3_++] as uint) << 16;
         }
         if(_loc3_ < _loc2_)
         {
            this.b += (param1[_loc3_++] as uint) << 24;
         }
         if(_loc3_ < _loc2_)
         {
            this.c += (param1[_loc3_++] as uint) << 8;
         }
         if(_loc3_ < _loc2_)
         {
            this.c += (param1[_loc3_++] as uint) << 16;
         }
         if(_loc3_ < _loc2_)
         {
            this.c += (param1[_loc3_++] as uint) << 24;
         }
         this.Mix();
         return this.c;
      }
      
      private function Mix() : void
      {
         this.a -= this.b;
         this.a -= this.c;
         this.a ^= this.c >>> 13;
         this.b -= this.c;
         this.b -= this.a;
         this.b ^= this.a << 8;
         this.c -= this.a;
         this.c -= this.b;
         this.c ^= this.b >>> 13;
         this.a -= this.b;
         this.a -= this.c;
         this.a ^= this.c >>> 12;
         this.b -= this.c;
         this.b -= this.a;
         this.b ^= this.a << 16;
         this.c -= this.a;
         this.c -= this.b;
         this.c ^= this.b >>> 5;
         this.a -= this.b;
         this.a -= this.c;
         this.a ^= this.c >>> 3;
         this.b -= this.c;
         this.b -= this.a;
         this.b ^= this.a << 10;
         this.c -= this.a;
         this.c -= this.b;
         this.c ^= this.b >>> 15;
      }
   }
}

