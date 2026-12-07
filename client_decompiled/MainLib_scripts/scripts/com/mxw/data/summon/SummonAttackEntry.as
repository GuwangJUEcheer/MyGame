package com.mxw.data.summon
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class SummonAttackEntry implements ISerializable
   {
      
      public var mobId:int;
      
      public var damage:int;
      
      public function SummonAttackEntry()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.mobId = param1.readInt();
         this.damage = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.mobId);
         param1.writeInt(this.damage);
      }
   }
}

