package com.mxw.data.npc
{
   import com.mxw.data.Int32List;
   import flash.utils.ByteArray;
   
   public class NPCTalkJobTransfer extends NPCTalkBase
   {
      
      public var jobIds:Int32List = new Int32List();
      
      public function NPCTalkJobTransfer()
      {
         super();
      }
      
      override public function decode(param1:ByteArray) : void
      {
         super.decode(param1);
         this.jobIds = new Int32List();
         this.jobIds.decode(param1);
      }
   }
}

