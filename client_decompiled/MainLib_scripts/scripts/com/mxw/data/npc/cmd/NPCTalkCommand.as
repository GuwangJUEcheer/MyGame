package com.mxw.data.npc.cmd
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class NPCTalkCommand implements ISerializable
   {
      
      public static const MODE_QUIT:int = -1;
      
      public var mode:int;
      
      public var type:int;
      
      public function NPCTalkCommand()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeByte(this.type);
         param1.writeByte(this.mode);
      }
      
      public function decode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

