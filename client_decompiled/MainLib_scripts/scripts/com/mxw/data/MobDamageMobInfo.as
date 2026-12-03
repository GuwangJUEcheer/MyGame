package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class MobDamageMobInfo implements ISerializable
   {
      
      public var skillTrigger:Boolean = true;
      
      public var skillid:int;
      
      public var damage:int;
      
      public var monsterOid:int;
      
      public var skilllevel:int;
      
      public var attackerOid:int;
      
      public var bsk:int;
      
      public var direction:int;
      
      public function MobDamageMobInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.attackerOid);
         param1.writeInt(this.monsterOid);
         param1.writeInt(this.damage);
         param1.writeInt(this.bsk);
         param1.writeInt(this.skillid);
         param1.writeInt(this.skilllevel);
         param1.writeByte(this.skillTrigger ? 1 : 0);
         param1.writeByte(this.direction);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.attackerOid = param1.readInt();
         this.monsterOid = param1.readInt();
         this.damage = param1.readInt();
         this.bsk = param1.readInt();
         this.skillid = param1.readInt();
         this.skilllevel = param1.readInt();
         this.skillTrigger = param1.readByte() == 1 ? true : false;
         this.direction = param1.readByte();
      }
   }
}

