package com.mxw.data.chat
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class WhisperReply implements ISerializable
   {
      
      public var success:Boolean;
      
      public var targetPlayerName:String;
      
      public function WhisperReply()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.targetPlayerName = _loc2_.value;
         this.success = param1.readBoolean();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

