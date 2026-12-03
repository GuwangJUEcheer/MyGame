package com.mxw.data.chat
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.DataUtil;
   import flash.utils.ByteArray;
   
   public class ChatTextInfo implements ISerializable
   {
      
      public var tag:*;
      
      public var chatInfo:Object;
      
      public var text:String;
      
      public var date:Date;
      
      public var whiteBackground:Boolean;
      
      public var charIdFrom:int;
      
      public var show:Boolean;
      
      public function ChatTextInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charIdFrom = param1.readInt();
         var _loc2_:int = param1.readByte();
         this.whiteBackground = _loc2_ == 1;
         this.text = param1.readUTF();
         var _loc3_:int = param1.readByte();
         this.show = _loc3_ == 1;
         this.tag = DataUtil.readBufferAsObject(param1);
      }
   }
}

