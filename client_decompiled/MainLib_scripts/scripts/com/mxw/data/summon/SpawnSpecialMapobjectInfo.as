package com.mxw.data.summon
{
   import flash.utils.ByteArray;
   
   public class SpawnSpecialMapobjectInfo
   {
      
      public var animated:int;
      
      public var owner_id:int;
      
      public var move_type:int;
      
      public var skill_id:int;
      
      public var attack:int;
      
      public var skill_level:int;
      
      public var summon_id:int;
      
      public var summon_x:int;
      
      public var summon_y:int;
      
      public function SpawnSpecialMapobjectInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.owner_id);
         param1.writeInt(this.summon_id);
         param1.writeInt(this.skill_id);
         param1.writeByte(114);
         param1.writeByte(this.skill_level);
         param1.writeShort(this.summon_x);
         param1.writeShort(this.summon_y);
         param1.writeByte(4);
         param1.writeByte(31);
         param1.writeByte(0);
         param1.writeByte(this.move_type);
         param1.writeByte(this.attack);
         param1.writeByte(this.animated);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.owner_id = param1.readInt();
         this.summon_id = param1.readInt();
         this.skill_id = param1.readInt();
         param1.readByte();
         this.skill_level = param1.readByte();
         this.summon_x = param1.readShort();
         this.summon_y = param1.readShort();
         param1.readByte();
         param1.readByte();
         param1.readByte();
         this.move_type = param1.readByte();
         this.attack = param1.readByte();
         this.animated = param1.readByte();
      }
   }
}

