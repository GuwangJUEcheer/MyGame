package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class TargetInfo implements ISerializable
   {
      
      public var objectId:int;
      
      public var mp:int;
      
      public var maxMp:int;
      
      public var hp:int;
      
      public var maxHp:int;
      
      public var type:int;
      
      public var Id:int;
      
      public function TargetInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.type = param1.readByte();
         this.objectId = param1.readInt();
         this.Id = param1.readInt();
         this.hp = param1.readInt();
         this.maxHp = param1.readInt();
         this.mp = param1.readInt();
         this.maxMp = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

