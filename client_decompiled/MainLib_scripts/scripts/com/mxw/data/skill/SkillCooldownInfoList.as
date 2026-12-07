package com.mxw.data.skill
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class SkillCooldownInfoList extends Array implements ISerializable
   {
      
      public function SkillCooldownInfoList(param1:int = 0)
      {
         super(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc4_:SkillCooldownInfo = null;
         this.length = 0;
         var _loc2_:int = int(param1.readUnsignedShort());
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new SkillCooldownInfo();
            _loc4_.decode(param1);
            this.push(_loc4_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

