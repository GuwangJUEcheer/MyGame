package com.mxw.data.chat
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.DataUtil;
   import flash.utils.ByteArray;
   
   public class ChannelChatInfo implements ISerializable
   {
      
      public var charName:String;
      
      public var text:String;
      
      public var charId:int;
      
      public var tag:*;
      
      public function ChannelChatInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.charName = param1.readUTF();
         this.text = param1.readUTF();
         this.tag = DataUtil.readBufferAsObject(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

