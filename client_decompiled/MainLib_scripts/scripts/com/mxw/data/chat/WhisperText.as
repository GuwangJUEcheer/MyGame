package com.mxw.data.chat
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class WhisperText implements ISerializable
   {
      
      public var senderPlayerName:String;
      
      public var text:String;
      
      public var tag:*;
      
      public var channelId:int;
      
      public function WhisperText()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.senderPlayerName = _loc2_.value;
         this.channelId = param1.readShort();
         _loc2_.decode(param1);
         this.text = _loc2_.value;
         this.tag = DataUtil.readBufferAsObject(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

