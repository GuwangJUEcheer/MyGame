package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.mai.MaiLevelupInfo;
   import com.mxw.data.mai.MaiStatistic;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class MaiProcessor extends AbstractProcessor
   {
      
      public function MaiProcessor()
      {
         super();
      }
      
      public function requestMaiStatistics() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.MAI,_loc1_);
      }
      
      private function actionMaiStatistics(param1:ByteArray) : void
      {
         var statistic:MaiStatistic = null;
         var bytes:ByteArray = param1;
         try
         {
            statistic = new MaiStatistic();
            statistic.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMaiStatistic(statistic);
         }
      }
      
      private function actionUpdateMaiExplodedCount(param1:ByteArray) : void
      {
         var chrId:int = 0;
         var maiListId:int = 0;
         var maiExplodedCount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            chrId = bytes.readInt();
            maiListId = bytes.readByte();
            maiExplodedCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateMaiExplodedCount(chrId,maiListId,maiExplodedCount);
         }
      }
      
      public function requestMaiLevelUpInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.MAI,_loc1_);
      }
      
      private function actionUpdateMaiStatus(param1:ByteArray) : void
      {
         var listId:int = 0;
         var maiId:int = 0;
         var ptCount:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            listId = bytes.readInt();
            maiId = bytes.readInt();
            ptCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateMaiStatus(listId,maiId,ptCount);
         }
      }
      
      public function requestMaiLevelUp() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.MAI,_loc1_);
      }
      
      private function actionShowLevelupInfo(param1:ByteArray) : void
      {
         var levelupInfo:MaiLevelupInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            levelupInfo = new MaiLevelupInfo();
            levelupInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMaiLevelupInfo(levelupInfo);
         }
      }
      
      public function requestMaiExplode(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeByte(2);
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeByte(param3);
         sendPacket(SendOpCodes.MAI,_loc4_);
      }
      
      private function handleMaiStatePacket(param1:ByteArray) : void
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
               this.actionMaiDelayExplode(bytes);
               break;
            case 2:
               this.actionUpdateMaiStatus(bytes);
               break;
            case 3:
               this.actionMaiStatistics(bytes);
               break;
            case 4:
               this.actionUpdateMaiExplodedCount(bytes);
               break;
            case 5:
               this.actionShowLevelupInfo(bytes);
         }
      }
      
      private function actionMaiDelayExplode(param1:ByteArray) : void
      {
         var playerId:int = 0;
         var delaySeconds:int = 0;
         var lastPt:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            playerId = bytes.readInt();
            delaySeconds = bytes.readInt();
            lastPt = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMaiDelayExplode(playerId,delaySeconds,lastPt);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.MAI,this.handleMaiStatePacket)];
      }
   }
}

