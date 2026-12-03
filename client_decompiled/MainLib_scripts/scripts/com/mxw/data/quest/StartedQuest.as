package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.Int16List;
   import flash.utils.ByteArray;
   
   public class StartedQuest implements ISerializable
   {
      
      public var killedMobs:Int16List = new Int16List();
      
      public var flagged:int;
      
      public var questId:int;
      
      public function StartedQuest()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.questId = param1.readUnsignedShort();
         this.flagged = param1.readUnsignedShort();
         this.killedMobs.decode(param1);
      }
   }
}

