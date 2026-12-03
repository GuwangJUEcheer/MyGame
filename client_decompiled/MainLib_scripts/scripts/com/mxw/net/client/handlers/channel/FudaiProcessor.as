package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.ItemNode;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class FudaiProcessor extends AbstractProcessor
   {
      
      public function FudaiProcessor()
      {
         super();
      }
      
      private function actionShowBaoxiangInfo(param1:ByteArray) : void
      {
         var state:int = 0;
         var gainItem:ItemNode = null;
         var candidates:ArrayCodec = null;
         var type:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            state = bytes.readByte();
            gainItem = new ItemNode();
            gainItem.decode(bytes);
            candidates = new ArrayCodec(ItemNode);
            candidates.decode(bytes);
            type = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowBaoxiangInfo(state,gainItem,candidates.value,type);
         }
      }
      
      public function requestBaoxiangShow() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(17);
         sendPacket(SendOpCodes.FUDAI,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.FUDAI,this.handleFudaiActions)];
      }
      
      protected function handleFudaiActions(param1:ByteArray) : void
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
               this.actionShowFudaiInfo(bytes);
               break;
            case 2:
               this.actionShowFudaiGainItemInfo(bytes);
               break;
            case 17:
               this.actionShowBaoxiangInfo(bytes);
               break;
            case 18:
               this.actionShowBaoxiangGainInfo(bytes);
               break;
            case 33:
               this.actionShowFudaiWindow(bytes);
               break;
            case 34:
               this.actionShowBaoxiangWindow(bytes);
         }
      }
      
      private function actionShowFudaiWindow(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onShowFudaiWindow();
         }
      }
      
      private function actionShowFudaiGainItemInfo(param1:ByteArray) : void
      {
         var state:int = 0;
         var index:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            state = bytes.readByte();
            index = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowFudaiGainItemInfo(state,index);
         }
      }
      
      public function requestFudaiGain() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.FUDAI,_loc1_);
      }
      
      public function requestBaoxiangGain() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(20);
         sendPacket(SendOpCodes.FUDAI,_loc1_);
      }
      
      public function requestBaoxiangOpen(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(18);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.FUDAI,_loc3_);
      }
      
      public function requestFudaiStart() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.FUDAI,_loc1_);
      }
      
      private function actionShowFudaiInfo(param1:ByteArray) : void
      {
         var state:int = 0;
         var gainItem:ItemNode = null;
         var candidates:ArrayCodec = null;
         var type:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            state = bytes.readByte();
            gainItem = new ItemNode();
            gainItem.decode(bytes);
            candidates = new ArrayCodec(ItemNode);
            candidates.decode(bytes);
            type = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowFudaiInfo(state,gainItem,candidates.value,type);
         }
      }
      
      private function actionShowBaoxiangGainInfo(param1:ByteArray) : void
      {
         var state:int = 0;
         var index:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            state = bytes.readByte();
            index = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowBaoxiangGainInfo(state,index);
         }
      }
      
      public function requestBaoxiangStart() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(19);
         sendPacket(SendOpCodes.FUDAI,_loc1_);
      }
      
      private function actionShowBaoxiangWindow(param1:ByteArray) : void
      {
         if(channelListener)
         {
            channelListener.onShowBaoxiangWindow();
         }
      }
      
      public function requestFudaiOpen(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.FUDAI,_loc2_);
      }
   }
}

