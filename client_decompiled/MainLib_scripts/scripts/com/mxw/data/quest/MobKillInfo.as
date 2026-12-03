package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class MobKillInfo implements ISerializable
   {
      
      public var isKilled:Boolean;
      
      public var mobId:int;
      
      public var mobCount:int;
      
      public function MobKillInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.mobId = param1.readInt();
         this.mobCount = param1.readShort();
         this.isKilled = param1.readBoolean();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

