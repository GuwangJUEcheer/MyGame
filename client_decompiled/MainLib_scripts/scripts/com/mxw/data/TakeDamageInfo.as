package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class TakeDamageInfo implements ISerializable
   {
      
      public var skillTrigger:Boolean;
      
      public var oid:int;
      
      public var skillid:int;
      
      public var damage:int;
      
      public var skilllevel:int;
      
      public var monsterId:int;
      
      public var bsk:int;
      
      public var jump:Boolean;
      
      public var direction:int;
      
      public function TakeDamageInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.oid);
         param1.writeInt(this.monsterId);
         param1.writeInt(this.damage);
         param1.writeInt(this.bsk);
         param1.writeInt(this.skillid);
         param1.writeInt(this.skilllevel);
         param1.writeByte(this.skillTrigger ? 1 : 0);
         param1.writeByte(this.direction);
         param1.writeByte(this.jump ? 1 : 0);
      }
   }
}

