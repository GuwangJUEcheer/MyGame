package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class ItemCodec implements ISerializable
   {
      
      public var value:IItem = null;
      
      public function ItemCodec()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = int(param1.readUnsignedByte());
         this.value = null;
         if(_loc2_ == 0)
         {
            return;
         }
         if(CocoItem.LING_QI == _loc2_)
         {
            this.value = new LingQi();
         }
         else if(CocoItem.REN_JU == _loc2_)
         {
            this.value = new RenJu();
         }
         else if(CocoItem.SHEN_QI == _loc2_)
         {
            this.value = new ShenQi();
         }
         else if(CocoItem.COUPLE_RING == _loc2_)
         {
            this.value = new CoupleRing();
         }
         else if(CocoItem.EQUIP == _loc2_)
         {
            this.value = new CocoEquip();
         }
         else if(CocoItem.ITEM == _loc2_)
         {
            this.value = new CocoItem();
         }
         else
         {
            if(CocoItem.PET != _loc2_)
            {
               throw new Error("invalid item type (" + _loc2_ + ")");
            }
            this.value = new CocoPet();
         }
         this.value.decode(param1);
      }
   }
}

