package com.mxw.data.cashshop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PackageSubItemInfo implements ISerializable
   {
      
      public var quantity:int;
      
      public var itemid:int;
      
      public function PackageSubItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.itemid = param1.readInt();
         this.quantity = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

