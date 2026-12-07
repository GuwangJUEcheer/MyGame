package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.CharacterLook;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public final class MessengerProcessor extends AbstractProcessor
   {
      
      public function MessengerProcessor()
      {
         super();
      }
      
      public function requestInviteToMessenger(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getInviteToMessengerPacket(param1);
         sendPacket(SendOpCodes.MESSENGER,_loc2_);
      }
      
      public function requestJoinMessenger(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getJoinMessengerPacket(param1);
         sendPacket(SendOpCodes.MESSENGER,_loc2_);
      }
      
      public function requestExitMessenger() : void
      {
         var _loc1_:ByteArray = PacketCreator.getExitMessengerPacket();
         sendPacket(SendOpCodes.MESSENGER,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.MESSENGER,this.handleMessengerPacket)];
      }
      
      public function requestCreateMessenger() : void
      {
         var _loc1_:ByteArray = PacketCreator.getCreateMessengerPacket();
         sendPacket(SendOpCodes.MESSENGER,_loc1_);
      }
      
      private function handleAction_UpdateMessengerPlayer(param1:ByteArray) : void
      {
         var position:int = 0;
         var charLook:CharacterLook = null;
         var charId:int = 0;
         var from:String = null;
         var channel:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            position = bytes.readByte();
            charLook.decode(bytes);
            charId = bytes.readInt();
            from = bytes.readUTF();
            channel = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateMessengerPlayer(position,charLook,charId,from,channel);
         }
      }
      
      private function handleAction_MessengerInviteNote(param1:ByteArray) : void
      {
         var text:String = null;
         var bytes:ByteArray = param1;
         try
         {
            text = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMessengerInviteNote(text);
         }
      }
      
      private function handleAction_InviteToMessenger(param1:ByteArray) : void
      {
         var fromChar:String = null;
         var messengerid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            fromChar = bytes.readUTF();
            messengerid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onInviteToMessenger(fromChar,messengerid);
         }
      }
      
      private function handleAction_RemoveMessengerPlayer(param1:ByteArray) : void
      {
         var position:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            position = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onRemoveMessengerPlayer(position);
         }
      }
      
      private function handleAction_MessengerChat(param1:ByteArray) : void
      {
         var text:String = null;
         var bytes:ByteArray = param1;
         try
         {
            text = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMessengerChat(text);
         }
      }
      
      protected function handleMessengerPacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 3:
               this.handleAction_InviteToMessenger(bytes);
               break;
            case 0:
               this.handleAction_AddMessengerPlayer(bytes);
               break;
            case 2:
               this.handleAction_RemoveMessengerPlayer(bytes);
               break;
            case 7:
               this.handleAction_UpdateMessengerPlayer(bytes);
               break;
            case 1:
               this.handleAction_JoinMessenger(bytes);
               break;
            case 6:
               this.handleAction_MessengerChat(bytes);
               break;
            case 4:
               this.handleAction_MessengerInviteNote(bytes);
               break;
            case 5:
               this.handleAction_MessengerDeclineNote(bytes);
         }
      }
      
      private function handleAction_AddMessengerPlayer(param1:ByteArray) : void
      {
         var position:int = 0;
         var charLook:CharacterLook = null;
         var charId:int = 0;
         var from:String = null;
         var channel:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            position = bytes.readByte();
            charLook.decode(bytes);
            charId = bytes.readInt();
            from = bytes.readUTF();
            channel = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onAddMessengerPlayer(position,charLook,charId,from,channel);
         }
      }
      
      private function handleAction_JoinMessenger(param1:ByteArray) : void
      {
         var position:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            position = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onJoinMessenger(position);
         }
      }
      
      private function handleAction_MessengerDeclineNote(param1:ByteArray) : void
      {
         var text:String = null;
         var bytes:ByteArray = param1;
         try
         {
            text = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMessengerDeclineNote(text);
         }
      }
      
      public function requestDeclineInviteToMessenger(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getDeclineInviteToMessengerPacket(param1);
         sendPacket(SendOpCodes.MESSENGER,_loc2_);
      }
      
      public function requestSendMessageInMessenger(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getSendMessageInMessengerPacket(param1);
         sendPacket(SendOpCodes.MESSENGER,_loc2_);
      }
   }
}

