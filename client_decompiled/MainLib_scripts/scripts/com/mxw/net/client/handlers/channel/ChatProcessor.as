package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.chat.ChatMessage;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public final class ChatProcessor extends AbstractProcessor
   {
      
      private var logger_:ILogger = Log.getLogger("ChatProcessor");
      
      public function ChatProcessor()
      {
         super();
      }
      
      public function requestChatMessage(param1:ChatMessage) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.CHAT_MESSAGE,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.CHAT_MESSAGE,this.handleChatMessagePacket),new RegisterInfo(ReceiveOpCodes.WINDOW_NOTICE,this.handleWindowNoticePacket)];
      }
      
      private function handleWindowNoticePacket(param1:ByteArray) : void
      {
         var windowData:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            windowData = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWindowNotice(windowData);
         }
      }
      
      private function handleChatMessagePacket(param1:ByteArray) : void
      {
         var chatMessage:ChatMessage = null;
         var bytes:ByteArray = param1;
         try
         {
            chatMessage = new ChatMessage();
            chatMessage.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChatMessage(chatMessage);
         }
      }
   }
}

