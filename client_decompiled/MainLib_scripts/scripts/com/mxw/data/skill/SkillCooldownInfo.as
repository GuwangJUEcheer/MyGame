package com.mxw.data.skill
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public final class SkillCooldownInfo implements ISerializable
   {
      
      public var timePassSeconds:int;
      
      public var skillId:int;
      
      public function SkillCooldownInfo()
      {
         super();
         this.skillId = 0;
         this.timePassSeconds = 0;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.skillId = param1.readInt();
         this.timePassSeconds = param1.readInt();
      }
   }
}

