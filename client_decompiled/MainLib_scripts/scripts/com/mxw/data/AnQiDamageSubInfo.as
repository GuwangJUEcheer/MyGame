package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class AnQiDamageSubInfo implements ISerializable
   {
      
      public var objectId:int = 0;
      
      public var damage:int = 0;
      
      public function AnQiDamageSubInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objectId = param1.readInt();
         this.damage = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.objectId);
         param1.writeInt(this.damage);
      }
   }
}

