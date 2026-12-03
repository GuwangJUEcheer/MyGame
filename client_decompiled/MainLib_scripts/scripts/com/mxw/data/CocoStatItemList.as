package com.mxw.data
{
   import com.mxw.data.enums.CocoStatType;
   import flash.utils.ByteArray;
   
   public dynamic class CocoStatItemList extends Array implements ISerializable
   {
      
      public function CocoStatItemList()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:CocoStatItem = null;
         var _loc2_:int = int(param1.readUnsignedShort());
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new CocoStatItem();
            _loc4_.type = param1.readUnsignedByte();
            switch(_loc4_.type)
            {
               case CocoStatType.EXP:
               case CocoStatType.COCONUTS:
               case CocoStatType.COCONUTS_BIND:
               case CocoStatType.CASH_BIND:
                  _loc4_.value = param1.readDouble();
                  break;
               default:
                  _loc4_.value = param1.readInt();
            }
            this.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:CocoStatItem = null;
         param1.writeByte(this.length);
         var _loc2_:int = 0;
         while(_loc2_ < this.length)
         {
            _loc3_ = this[_loc2_] as CocoStatItem;
            param1.writeInt(_loc3_.type);
            param1.writeInt(_loc3_.value);
            _loc2_++;
         }
      }
   }
}

