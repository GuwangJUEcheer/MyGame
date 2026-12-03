package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class TakePetDamageInfo implements ISerializable
   {
      
      public var skillTrigger:Boolean;
      
      public var skillid:int;
      
      public var damage:int;
      
      public var skilllevel:int;
      
      public var direction:int;
      
      public var attackPetUid:Number;
      
      public var bsk:int;
      
      public var attackCharacterId:int;
      
      public function TakePetDamageInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.attackCharacterId = param1.readInt();
         this.attackPetUid = param1.readDouble();
         this.damage = param1.readInt();
         this.bsk = param1.readInt();
         this.skillid = param1.readInt();
         this.skilllevel = param1.readInt();
         this.skillTrigger = param1.readBoolean();
         this.direction = param1.readByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.attackCharacterId);
         param1.writeDouble(this.attackPetUid);
         param1.writeInt(this.damage);
         param1.writeInt(this.bsk);
         param1.writeInt(this.skillid);
         param1.writeInt(this.skilllevel);
         param1.writeByte(this.skillTrigger ? 1 : 0);
         param1.writeByte(this.direction);
      }
   }
}

