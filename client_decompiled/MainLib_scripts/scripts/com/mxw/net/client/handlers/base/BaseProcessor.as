package com.mxw.net.client.handlers.base
{
   import com.mxw.data.ServerMessage;
   import com.mxw.net.client.BaseClient;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public final class BaseProcessor extends AbstractProcessor
   {
      
      public function BaseProcessor()
      {
         super();
      }
      
      protected function handleFlashEffect(param1:ByteArray) : void
      {
         var effectId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            effectId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(listener_)
         {
            listener_.onFlashEffect(effectId);
         }
      }
      
      public function hello(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.HELLO,_loc2_);
      }
      
      protected function handleHelloPacket(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         if(_loc2_ == BaseClient.VERSION)
         {
            if(listener_)
            {
               listener_.onVersionOK();
            }
         }
         else if(listener_)
         {
            listener_.onVersionFailed();
         }
      }
      
      protected function handleServerMessagePacket(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var msg:ServerMessage = new ServerMessage();
         try
         {
            msg.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(listener_)
         {
            listener_.onServerMessage(msg);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.PING,this.handlePingPacket),new RegisterInfo(ReceiveOpCodes.HELLO,this.handleHelloPacket),new RegisterInfo(ReceiveOpCodes.SERVERMESSAGE,this.handleServerMessagePacket),new RegisterInfo(ReceiveOpCodes.FLASH_EFFECT,this.handleFlashEffect)];
      }
      
      protected function pong() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         sendPacket(SendOpCodes.PONG,_loc1_);
      }
      
      protected function handlePingPacket(param1:ByteArray) : void
      {
         var _loc2_:Number = param1.readDouble();
         this.pong();
         if(listener_)
         {
            listener_.onPingTimeStamp(_loc2_);
         }
      }
   }
}

