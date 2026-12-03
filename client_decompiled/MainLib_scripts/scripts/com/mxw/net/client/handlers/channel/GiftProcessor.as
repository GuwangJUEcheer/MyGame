package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   
   public class GiftProcessor extends AbstractProcessor
   {
      
      public function GiftProcessor()
      {
         super();
      }
      
      private function actionUpdateFirstLoginGift(param1:ByteArray) : void
      {
         var currGiftIndex:int = 0;
         var remainingSec:int = 0;
         var totalSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            currGiftIndex = bytes.readInt();
            remainingSec = bytes.readInt();
            totalSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateFirstLoginGift(currGiftIndex,remainingSec,totalSec);
         }
      }
      
      public function requestQueryFirstLoginGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      private function actionGainEverydayGiftResult() : void
      {
         if(channelListener)
         {
            channelListener.onGainEverydayGiftResult();
         }
      }
      
      public function requestQueryMonthlyGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(31);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      public function requestGainWeeklyGift(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(11);
         _loc2_.writeByte(param1);
         sendPacket(SendOpCodes.GIFT,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.GIFT_INFO,this.handleGiftInfo)];
      }
      
      public function requestQueryActivity(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(51);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.GIFT,_loc2_);
      }
      
      private function actionUpdateLevelupGift(param1:ByteArray) : void
      {
         var lastGainedLevel:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            lastGainedLevel = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateLevelupGift(lastGainedLevel);
         }
      }
      
      public function requestQueryEverydayGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(43);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      public function requestGainMay7thGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(62);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      private function handleGiftInfo(param1:ByteArray) : void
      {
         var infoType:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            infoType = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(infoType)
         {
            case 1:
               this.actionUpdateFirstLoginGift(bytes);
               break;
            case 2:
               this.actionUpdateWeeklyGift(bytes);
               break;
            case 3:
               this.actionUpdateLevelupGift(bytes);
               break;
            case 4:
               this.actionUpateMonthlyGift(bytes);
               break;
            case 5:
               this.actionUpdateEverydayGift(bytes);
               break;
            case 6:
               this.actionUpdateActivityGift(bytes);
               break;
            case 7:
               this.actionGainEverydayGiftResult();
               break;
            case 62:
               this.actionGainMay7thGiftResult(bytes);
         }
      }
      
      public function requestGainMonthlyGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(32);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      private function actionUpdateWeeklyGift(param1:ByteArray) : void
      {
         var sz:int = 0;
         var info:Dictionary = null;
         var i:int = 0;
         var days:int = 0;
         var k:int = 0;
         var v:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            sz = bytes.readByte();
            info = new Dictionary();
            i = 0;
            while(i < sz)
            {
               k = bytes.readByte();
               v = bytes.readByte();
               info[k] = v;
               i++;
            }
            days = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateWeeklyGift(info,days);
         }
      }
      
      public function requestQueryWeeklyGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(12);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      public function requestGiftWithCode(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(41);
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.GIFT,_loc2_);
      }
      
      private function actionUpdateEverydayGift(param1:ByteArray) : void
      {
         var gained:int = 0;
         var accumulateDays:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            gained = bytes.readInt();
            accumulateDays = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateEverydayGift(gained,accumulateDays);
         }
      }
      
      private function actionGainMay7thGiftResult(param1:ByteArray) : void
      {
         var data:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            data = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onGainMay7thGiftpData(data);
         }
      }
      
      public function requestQueryLevelupGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(21);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      public function requestGainFirstLoginGift(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.GIFT,_loc2_);
      }
      
      public function requestGainWaSaiJingHua() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(61);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
      
      private function actionUpateMonthlyGift(param1:ByteArray) : void
      {
         var lastMonthOnlineMinutes:int = 0;
         var lastMonthRMB:int = 0;
         var currentMonthOnlineMinutes:int = 0;
         var gainable:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            lastMonthOnlineMinutes = bytes.readInt();
            lastMonthRMB = bytes.readInt();
            currentMonthOnlineMinutes = bytes.readInt();
            gainable = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpateMonthlyGift(lastMonthOnlineMinutes,lastMonthRMB,currentMonthOnlineMinutes,gainable);
         }
      }
      
      public function requestGainActivity(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(52);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.GIFT,_loc2_);
      }
      
      private function actionUpdateActivityGift(param1:ByteArray) : void
      {
         var data:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            data = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onUpdateActivityGift(data);
         }
      }
      
      public function requestGainEverydayGift() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(42);
         sendPacket(SendOpCodes.GIFT,_loc1_);
      }
   }
}

