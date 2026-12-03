package com.mxw.data.npc
{
   import flash.utils.ByteArray;
   
   public class NPCTalkNumber extends NPCTalkBase
   {
      
      public var min:int;
      
      public var max:int;
      
      public var def:int;
      
      public var reserved:int;
      
      public function NPCTalkNumber()
      {
         super();
      }
      
      override public function decode(param1:ByteArray) : void
      {
         super.decode(param1);
         this.def = param1.readUnsignedInt();
         this.min = param1.readUnsignedInt();
         this.max = param1.readUnsignedInt();
         this.reserved = param1.readUnsignedInt();
      }
   }
}

