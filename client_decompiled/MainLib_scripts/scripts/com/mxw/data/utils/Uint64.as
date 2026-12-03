package com.mxw.data.utils
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   import flash.utils.Endian;
   
   public class Uint64 implements ISerializable
   {
      
      private static const FACTOR:Number = Math.pow(2,32);
      
      protected static const ZERO:Uint64 = new Uint64(0,0);
      
      protected static const ONE:Uint64 = new Uint64(0,1);
      
      public var high:uint = 0;
      
      public var low:uint = 0;
      
      public function Uint64(param1:uint = 0, param2:uint = 0)
      {
         super();
         this.high = param1;
         this.low = param2;
      }
      
      public static function get zero() : Uint64
      {
         return Uint64.ZERO.clone();
      }
      
      public static function get one() : Uint64
      {
         return Uint64.ONE.clone();
      }
      
      public function or(param1:Uint64) : Uint64
      {
         return new Uint64(this.high | param1.high,this.low | param1.low);
      }
      
      public function set value(param1:Number) : void
      {
         this.low = param1 % FACTOR;
         this.high = param1 / FACTOR;
      }
      
      public function flip(param1:Uint64) : Uint64
      {
         return new Uint64(~this.high,~this.low);
      }
      
      public function decode(param1:ByteArray) : void
      {
         if(Endian.LITTLE_ENDIAN == param1.endian)
         {
            this.low = param1.readUnsignedInt();
            this.high = param1.readUnsignedInt();
         }
         else
         {
            this.high = param1.readUnsignedInt();
            this.low = param1.readUnsignedInt();
         }
      }
      
      public function shiftLeftLocal(param1:uint) : Uint64
      {
         if(param1 <= 32)
         {
            this.high <<= param1;
            this.high |= this.low >>> 32 - param1;
            this.low <<= param1;
         }
         else
         {
            this.high = this.low << param1 - 32;
            this.low = 0;
         }
         return this;
      }
      
      public function shiftLeft(param1:uint) : Uint64
      {
         return this.clone().shiftLeftLocal(param1);
      }
      
      public function get value() : Number
      {
         return this.high * FACTOR + this.low;
      }
      
      public function isZero() : Boolean
      {
         return this.equals(Uint64.ZERO);
      }
      
      public function encode(param1:ByteArray) : void
      {
         if(Endian.LITTLE_ENDIAN == param1.endian)
         {
            param1.writeUnsignedInt(this.low);
            param1.writeUnsignedInt(this.high);
         }
         else
         {
            param1.writeUnsignedInt(this.high);
            param1.writeUnsignedInt(this.low);
         }
      }
      
      public function and(param1:Uint64) : Uint64
      {
         return new Uint64(this.high & param1.high,this.low & param1.low);
      }
      
      public function shiftRightLocal(param1:uint) : Uint64
      {
         if(param1 <= 32)
         {
            this.low >>= param1;
            this.low |= this.high << 32 - param1;
            this.high >>>= param1;
         }
         else
         {
            this.low = this.high >>> param1 - 32;
            this.high = 0;
         }
         return this;
      }
      
      public function shiftRight(param1:uint) : Uint64
      {
         return this.clone().shiftRightLocal(param1);
      }
      
      public function xor(param1:Uint64) : Uint64
      {
         return new Uint64(this.high ^ param1.high,this.low ^ param1.high);
      }
      
      public function isOne() : Boolean
      {
         return this.equals(Uint64.ONE);
      }
      
      public function clone() : Uint64
      {
         return new Uint64(this.high,this.low);
      }
      
      public function equals(param1:Uint64) : Boolean
      {
         return this.high == param1.high && this.low == param1.low;
      }
   }
}

