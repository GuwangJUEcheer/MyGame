package com.mxw.data.summon
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class SummonAttackInfo implements ISerializable
   {
      
      public var characterId:int;
      
      public var summonSkillId:int = 0;
      
      public var newStance:int = 0;
      
      public var allDamage:Array = [];
      
      public var summonId:int;
      
      public function SummonAttackInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:SummonAttackEntry = null;
         this.summonId = param1.readInt();
         this.characterId = param1.readInt();
         this.summonSkillId = param1.readInt();
         this.newStance = param1.readByte();
         this.allDamage = [];
         this.allDamage.length = param1.readByte();
         _loc2_ = 0;
         while(_loc2_ < this.allDamage.length)
         {
            _loc3_ = new SummonAttackEntry();
            _loc3_.decode(param1);
            this.allDamage[_loc2_] = _loc3_;
            _loc2_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc2_:int = 0;
         var _loc3_:SummonAttackEntry = null;
         param1.writeInt(this.summonId);
         param1.writeByte(this.allDamage.length);
         _loc2_ = 0;
         while(_loc2_ < this.allDamage.length)
         {
            _loc3_ = this.allDamage[_loc2_] as SummonAttackEntry;
            _loc3_.encode(param1);
            _loc2_++;
         }
      }
   }
}

