package com.mxw.data.skill
{
   import flash.utils.ByteArray;
   
   public class SkillEffectInfo
   {
      
      public var op:int;
      
      public var flags:int;
      
      public var skill_id:int;
      
      public var character_id:int;
      
      public var skill_level:int;
      
      public var speed:int;
      
      public function SkillEffectInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.character_id = param1.readInt();
         this.skill_id = param1.readInt();
         this.skill_level = param1.readByte();
         this.flags = param1.readByte();
         this.speed = param1.readByte();
         this.op = param1.readByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.character_id);
         param1.writeInt(this.skill_id);
         param1.writeByte(this.skill_level);
         param1.writeByte(this.flags);
         param1.writeByte(this.speed);
         param1.writeByte(this.op);
      }
   }
}

