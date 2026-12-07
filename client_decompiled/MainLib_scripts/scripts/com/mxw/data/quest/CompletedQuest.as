package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.Uint64;
   import flash.utils.ByteArray;
   
   public final class CompletedQuest implements ISerializable
   {
      
      private var timestamp_:Uint64 = new Uint64();
      
      public var questId:int;
      
      public function CompletedQuest()
      {
         super();
      }
      
      public function set completionTime(param1:Number) : void
      {
         this.timestamp_.value = param1;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function get completionTime() : Number
      {
         return this.timestamp_.value;
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.questId = param1.readShort();
         this.timestamp_.decode(param1);
      }
   }
}

