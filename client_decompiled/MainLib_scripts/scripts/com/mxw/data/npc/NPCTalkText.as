package com.mxw.data.npc
{
   import flash.utils.ByteArray;
   
   public class NPCTalkText extends NPCTalkBase
   {
      
      public var reserved1:int;
      
      public var reserved2:int;
      
      public function NPCTalkText()
      {
         super();
      }
      
      override public function decode(param1:ByteArray) : void
      {
         super.decode(param1);
         if(param1.bytesAvailable < 4 * 2)
         {
            throw new Error("");
         }
         this.reserved1 = param1.readUnsignedInt();
         this.reserved2 = param1.readUnsignedInt();
      }
   }
}

