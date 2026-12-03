package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class HealProcessor extends AbstractProcessor
   {
      
      public function HealProcessor()
      {
         super();
      }
      
      public function requestHealStop() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.HEAL_OVER_TIME,_loc1_);
      }
      
      public function requestXinfaShow() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(7);
         sendPacket(SendOpCodes.HEAL_OVER_TIME,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.HEAL_STATE,this.handleHealStatePacket)];
      }
      
      protected function handleHealStatePacket(param1:ByteArray) : void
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
            case 1:
               this.handleHealStateChange(bytes);
               break;
            case 2:
               this.handleDoubleHealInvite(bytes);
               break;
            case 3:
               this.handleDefaultXinfaId(bytes);
               break;
            case 4:
               this.handleHealDeny(bytes);
         }
      }
      
      protected function handleDoubleHealInvite(param1:ByteArray) : void
      {
         var partnerId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            partnerId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDoubleHealInvite(partnerId);
         }
      }
      
      public function requestHealStart() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.HEAL_OVER_TIME,_loc1_);
      }
      
      public function requestDoubleHealAccept(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.HEAL_OVER_TIME,_loc2_);
      }
      
      public function requestDoubleHealInvite(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.HEAL_OVER_TIME,_loc2_);
      }
      
      public function requestDoubleHealDeny(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(5);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.HEAL_OVER_TIME,_loc2_);
      }
      
      protected function handleHealStateChange(param1:ByteArray) : void
      {
         var state:int = 0;
         var partnerId:int = 0;
         var charId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            state = bytes.readByte();
            partnerId = bytes.readInt();
            charId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onHealStateChange(state,partnerId,charId);
         }
      }
      
      public function requestXinfaChange(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(6);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.HEAL_OVER_TIME,_loc2_);
      }
      
      protected function handleDefaultXinfaId(param1:ByteArray) : void
      {
         var xinfaId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            xinfaId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDefaultXinfaId(xinfaId);
         }
      }
      
      protected function handleHealDeny(param1:ByteArray) : void
      {
         var chrid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            chrid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onDoubleHealDeny(chrid);
         }
      }
   }
}

