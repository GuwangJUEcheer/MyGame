package com.mxw.data.summon
{
   import flash.utils.ByteArray;
   
   public class RemoveSpecialMapobjectInfo
   {
      
      public var animated:int;
      
      public var owner_id:int;
      
      public var summon_id:int;
      
      public function RemoveSpecialMapobjectInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.owner_id = param1.readInt();
         this.summon_id = param1.readInt();
         this.animated = param1.readByte();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.owner_id);
         param1.writeInt(this.summon_id);
         param1.writeByte(this.animated);
      }
   }
}

