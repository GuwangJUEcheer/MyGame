package com.mxw.data.skill
{
   import flash.utils.ByteArray;
   
   public class MobForcedSkillInfo
   {
      
      public var skillRate:int;
      
      public var skillLevel:int;
      
      public var id:int;
      
      public function MobForcedSkillInfo()
      {
         super();
         this.id = 0;
         this.skillLevel = 0;
         this.skillRate = 0;
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.id);
         param1.writeInt(this.skillLevel);
         param1.writeInt(this.skillRate);
      }
      
      public function get jobId() : int
      {
         return this.id / 10000;
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.id = param1.readInt();
         this.skillLevel = param1.readInt();
         this.skillRate = param1.readInt();
      }
   }
}

