package com.mxw.data.pet
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PetStatItemList extends Array implements ISerializable
   {
      
      public function PetStatItemList()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:PetStatItem = null;
         var _loc2_:int = int(param1.readUnsignedShort());
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new PetStatItem();
            _loc4_.type = param1.readUnsignedByte();
            _loc4_.value = param1.readInt();
            this.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:PetStatItem = null;
         param1.writeByte(this.length);
         var _loc2_:int = 0;
         while(_loc2_ < this.length)
         {
            _loc3_ = this[_loc2_] as PetStatItem;
            param1.writeByte(_loc3_.type);
            param1.writeInt(_loc3_.value);
            _loc2_++;
         }
      }
   }
}

