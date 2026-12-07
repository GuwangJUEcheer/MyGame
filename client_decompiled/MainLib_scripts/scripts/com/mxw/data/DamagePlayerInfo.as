package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class DamagePlayerInfo implements ISerializable
   {
      
      public var cid:int;
      
      public var direction:int;
      
      public var skillTrigger:Boolean;
      
      public var oid:int;
      
      public var damage:int;
      
      public var skill:int;
      
      public var fake:int;
      
      public var monsteridfrom:int;
      
      public function DamagePlayerInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.cid = param1.readInt();
         this.skill = param1.readInt();
         this.skillTrigger = param1.readBoolean();
         this.damage = param1.readInt();
         this.monsteridfrom = param1.readInt();
         this.oid = param1.readInt();
         this.direction = param1.readByte();
         this.fake = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

