package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class MobSkillItem implements ISerializable
   {
      
      public var skillLevel:int = 0;
      
      public var skillId:int = 0;
      
      public function MobSkillItem()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.skillId);
         param1.writeInt(this.skillLevel);
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.skillId = param1.readInt();
         this.skillLevel = param1.readInt();
      }
   }
}

