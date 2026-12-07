package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class CoupleAttackInfo implements ISerializable
   {
      
      public var enemyPlayerId:int = 0;
      
      public var speed:int = 0;
      
      public var skillId:int = 0;
      
      public var charId:int = 0;
      
      public var enemyMobId:int = 0;
      
      public var taId:int = 0;
      
      public var stance:int = 0;
      
      public var skillLevel:int = 0;
      
      public var skillPos_x:int;
      
      public var skillPos_y:int;
      
      public var direction:int = 0;
      
      public function CoupleAttackInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         param1.writeInt(this.charId);
         param1.writeInt(this.taId);
         param1.writeByte(this.stance);
         param1.writeByte(this.direction);
         param1.writeByte(this.speed);
         param1.writeInt(this.skillId);
         param1.writeInt(this.skillLevel);
         param1.writeInt(this.enemyPlayerId);
         param1.writeInt(this.enemyMobId);
         param1.writeInt(this.skillPos_x);
         param1.writeInt(this.skillPos_y);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         this.charId = param1.readInt();
         this.taId = param1.readInt();
         this.stance = param1.readByte();
         this.direction = param1.readByte();
         this.speed = param1.readByte();
         this.skillId = param1.readInt();
         this.skillLevel = param1.readInt();
         this.enemyPlayerId = param1.readInt();
         this.enemyMobId = param1.readInt();
         this.skillPos_x = param1.readInt();
         this.skillPos_y = param1.readInt();
      }
   }
}

