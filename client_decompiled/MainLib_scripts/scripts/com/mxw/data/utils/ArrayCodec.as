package com.mxw.data.utils
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ArrayCodec implements ISerializable
   {
      
      public var value:Array;
      
      public var ItemClass:Class;
      
      public function ArrayCodec(param1:Class)
      {
         super();
         this.ItemClass = param1;
         this.value = null;
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:ISerializable = null;
         if(this.value == null)
         {
            param1.writeShort(0);
            return;
         }
         param1.writeShort(this.value.length);
         var _loc2_:int = 0;
         while(_loc2_ < this.value.length)
         {
            _loc3_ = this.value[_loc2_] as ISerializable;
            _loc3_.encode(param1);
            _loc2_++;
         }
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:ISerializable = null;
         var _loc2_:int = int(param1.readUnsignedShort());
         this.value = [];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new this.ItemClass();
            _loc4_.decode(param1);
            this.value.push(_loc4_);
            _loc3_++;
         }
      }
   }
}

