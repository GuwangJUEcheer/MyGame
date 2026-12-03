package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class ReturnActivityProcessor extends AbstractProcessor
   {
      
      public function ReturnActivityProcessor()
      {
         super();
      }
      
      public function requestReturnActivityManyFriendGift(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.RETURN_ACTIVITY,_loc2_);
      }
      
      public function requestReturnActivityCheckInGift(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.RETURN_ACTIVITY,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.RETURN_ACTIVITY,this.handleReturnActivityPacket)];
      }
      
      private function actionReturnActivityCheckInGiftUpdateStatus(param1:ByteArray) : void
      {
         var state:int = 0;
         var onlineRemainSecond:int = 0;
         var currentTimeMills:Number = NaN;
         var n:int = 0;
         var gainRecord:Array = null;
         var i:int = 0;
         var time:Number = NaN;
         var bytes:ByteArray = param1;
         try
         {
            state = bytes.readInt();
            onlineRemainSecond = bytes.readInt();
            currentTimeMills = bytes.readInt() * 1000;
            n = bytes.readInt();
            gainRecord = new Array();
            i = 0;
            while(i < n)
            {
               time = bytes.readInt() * 1000;
               gainRecord.push(time);
               i++;
            }
            channelListener.onReturnActivityCheckInGiftUpdateStatus(state,onlineRemainSecond,currentTimeMills,gainRecord);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
      }
      
      private function actionShowReturnActivityIcon(param1:ByteArray) : void
      {
         var remainSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainSec = bytes.readInt();
            channelListener.onShowReturnActivityIcon(remainSec);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
      }
      
      private function actionReturnActivityManyFriendGiftUpdateStatus(param1:ByteArray) : void
      {
         var state:int = 0;
         var newFriendNum:int = 0;
         var myChatNum:int = 0;
         var friendChatNum:int = 0;
         var macSetCount:int = 0;
         var n:int = 0;
         var gainRecord:Array = null;
         var i:int = 0;
         var time:Number = NaN;
         var bytes:ByteArray = param1;
         try
         {
            state = bytes.readInt();
            newFriendNum = bytes.readInt();
            myChatNum = bytes.readInt();
            friendChatNum = bytes.readInt();
            macSetCount = bytes.readInt();
            n = bytes.readInt();
            gainRecord = new Array();
            i = 0;
            while(i < n)
            {
               time = bytes.readInt() * 1000;
               gainRecord.push(time);
               i++;
            }
            channelListener.onReturnActivityManyFriendGiftUpdateStatus(state,newFriendNum,myChatNum,friendChatNum,macSetCount,gainRecord);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
      }
      
      protected function handleReturnActivityPacket(param1:ByteArray) : void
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
            case 0:
               this.actionShowReturnActivityIcon(bytes);
               break;
            case 1:
               this.actionReturnActivityCheckInGiftUpdateStatus(bytes);
               break;
            case 2:
               this.actionReturnActivityManyFriendGiftUpdateStatus(bytes);
         }
      }
   }
}

