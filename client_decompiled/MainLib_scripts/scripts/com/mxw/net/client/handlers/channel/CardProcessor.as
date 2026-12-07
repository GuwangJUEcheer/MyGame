package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.card.CardLevelInfo;
   import com.mxw.data.card.CardNodeItemInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class CardProcessor extends AbstractProcessor
   {
      
      public function CardProcessor()
      {
         super();
      }
      
      private function action_levelInfo(param1:ByteArray) : void
      {
         var level:int = 0;
         var cnt:int = 0;
         var infoList:Array = null;
         var i:int = 0;
         var info:CardLevelInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            level = bytes.readInt();
            cnt = bytes.readInt();
            infoList = new Array();
            i = 0;
            while(i < cnt)
            {
               info = new CardLevelInfo();
               info.decode(bytes);
               infoList.push(info);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCard_levelInfo(level,infoList);
         }
      }
      
      public function requestCard_getNodeInfo(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.CARD_ACTION,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.CARD_ACTION,this.handleCardAction)];
      }
      
      private function action_nodeInfo(param1:ByteArray) : void
      {
         var level:int = 0;
         var nodeId:int = 0;
         var finish:Boolean = false;
         var gain:Boolean = false;
         var cnt:int = 0;
         var itemList:Array = null;
         var i:int = 0;
         var info:CardNodeItemInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            level = bytes.readInt();
            nodeId = bytes.readInt();
            finish = bytes.readBoolean();
            gain = bytes.readBoolean();
            cnt = bytes.readInt();
            itemList = new Array();
            i = 0;
            while(i < cnt)
            {
               info = new CardNodeItemInfo();
               info.decode(bytes);
               itemList.push(info);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCard_NodeInfo(level,nodeId,finish,gain,itemList);
         }
      }
      
      public function requestCard_commitItems(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.CARD_ACTION,_loc3_);
      }
      
      public function requestCard_getLevelInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.CARD_ACTION,_loc2_);
      }
      
      private function handleCardAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cmd = int(bytes.readUnsignedByte());
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               this.action_levelInfo(bytes);
               break;
            case 1:
               this.action_nodeInfo(bytes);
         }
      }
      
      public function requestCard_gain(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(3);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.CARD_ACTION,_loc3_);
      }
   }
}

