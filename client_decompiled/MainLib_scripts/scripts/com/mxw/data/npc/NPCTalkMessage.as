package com.mxw.data.npc
{
   import flash.utils.ByteArray;
   
   public class NPCTalkMessage extends NPCTalkBase
   {
      
      public var hasNext:Boolean = false;
      
      public var hasPrev:Boolean = false;
      
      public function NPCTalkMessage()
      {
         super();
      }
      
      public function get isOk() : Boolean
      {
         return !this.hasNext && !this.hasPrev;
      }
      
      override public function decode(param1:ByteArray) : void
      {
         super.decode(param1);
         this.hasPrev = param1.readBoolean();
         this.hasNext = param1.readBoolean();
      }
   }
}

