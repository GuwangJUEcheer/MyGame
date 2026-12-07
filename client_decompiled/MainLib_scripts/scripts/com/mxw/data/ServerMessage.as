package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public class ServerMessage implements ISerializable
   {
      
      public static const FIRST_ENTER_GAME:int = 1;
      
      public static const MESSAGE_BOX:int = 16;
      
      public static const XIU_XING:int = 17;
      
      public static const LOGIN_ELSEWHERE:int = 18;
      
      public var message:String;
      
      public var type:int;
      
      public function ServerMessage()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.type = param1.readUnsignedByte();
         this.message = param1.readUTF();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

