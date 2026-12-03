package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class FlagDamageInfo implements ISerializable
   {
      
      public var skillLevel:int;
      
      public var skillPos_x:int;
      
      public var speed:int;
      
      public var skillId:int;
      
      public var charId:int = 0;
      
      public var damage:int;
      
      public var stance:int;
      
      public var skillPos_y:int;
      
      public var flagOid:int;
      
      public var direction:int;
      
      public function FlagDamageInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.charId);
         param1.writeByte(this.stance);
         param1.writeByte(this.direction);
         param1.writeByte(this.speed);
         param1.writeInt(this.skillId);
         param1.writeInt(this.skillLevel);
         param1.writeInt(this.skillPos_x);
         param1.writeInt(this.skillPos_y);
         param1.writeInt(this.flagOid);
         param1.writeInt(this.damage);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.stance = param1.readByte();
         this.direction = param1.readByte();
         this.speed = param1.readByte();
         this.skillId = param1.readInt();
         this.skillLevel = param1.readInt();
         this.skillPos_x = param1.readInt();
         this.skillPos_y = param1.readInt();
         this.flagOid = param1.readInt();
         this.damage = param1.readInt();
      }
   }
}

