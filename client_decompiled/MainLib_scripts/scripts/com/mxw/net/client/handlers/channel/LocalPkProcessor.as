package com.mxw.net.client.handlers.channel
{
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class LocalPkProcessor extends AbstractProcessor
   {
      
      public function LocalPkProcessor()
      {
         super();
      }
      
      private function handlePkResult(param1:ByteArray) : void
      {
         var win:Boolean = false;
         var exp:int = 0;
         var shengwang:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            win = bytes.readBoolean();
            exp = bytes.readInt();
            shengwang = 0;
            if(bytes.bytesAvailable >= 4)
            {
               shengwang = bytes.readInt();
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLocalPk_result(win,exp,shengwang);
         }
      }
      
      public function requestGainPrize(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.LOCAL_PK_ACTION,_loc2_);
      }
      
      private function handleShutDown(param1:ByteArray) : void
      {
         var second:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            second = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLocalPk_shutDown(second);
         }
      }
      
      protected function handleLocalPkPacket(param1:ByteArray) : void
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
               this.handleLocalPkStatus(bytes);
               break;
            case 1:
               this.handleLocalPkMatchStat(bytes);
               break;
            case 2:
               this.handlePkResult(bytes);
               break;
            case 3:
               this.handleStartPk(bytes);
               break;
            case 4:
               this.handleBeginCountDown(bytes);
               break;
            case 5:
               this.handleEndCountDown(bytes);
               break;
            case 6:
               this.handleShutDown(bytes);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.LOCAL_PK_ACTION,this.handleLocalPkPacket)];
      }
      
      public function requestSearchStat() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.LOCAL_PK_ACTION,_loc1_);
      }
      
      public function requestRegisterPk() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.LOCAL_PK_ACTION,_loc1_);
      }
      
      private function handleLocalPkStatus(param1:ByteArray) : void
      {
         var pkCnt:int = 0;
         var winCnt:int = 0;
         var continuousWinCnt:int = 0;
         var continuousLoseCnt:int = 0;
         var maxContinuousWinCnt:int = 0;
         var prizeCnt:int = 0;
         var prizeList:Array = null;
         var i:int = 0;
         var beginTime:int = 0;
         var endTime:int = 0;
         var score:int = 0;
         var maxContinuousWinToday:int = 0;
         var prize:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            pkCnt = bytes.readInt();
            winCnt = bytes.readInt();
            continuousWinCnt = bytes.readInt();
            continuousLoseCnt = bytes.readInt();
            maxContinuousWinCnt = bytes.readInt();
            prizeCnt = bytes.readInt();
            prizeList = new Array();
            i = 0;
            while(i < prizeCnt)
            {
               prize = bytes.readInt();
               prizeList.push(prize);
               i++;
            }
            beginTime = bytes.readInt();
            endTime = bytes.readInt();
            score = bytes.readInt();
            maxContinuousWinToday = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLocalPk_status(pkCnt,winCnt,continuousWinCnt,continuousLoseCnt,maxContinuousWinCnt,prizeList,beginTime,endTime,score,maxContinuousWinToday);
         }
      }
      
      private function handleStartPk(param1:ByteArray) : void
      {
         var protectTime:int = 0;
         var continuousWin:int = 0;
         var continuousLose:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            protectTime = bytes.readInt();
            continuousWin = bytes.readInt();
            continuousLose = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLocalPk_startPk(protectTime,continuousWin,continuousLose);
         }
      }
      
      public function requestRemoveRegister() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.LOCAL_PK_ACTION,_loc1_);
      }
      
      private function handleBeginCountDown(param1:ByteArray) : void
      {
         var countDown:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            countDown = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLocalPk_beginCountDown(countDown);
         }
      }
      
      private function handleLocalPkMatchStat(param1:ByteArray) : void
      {
         var match:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            match = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLocalPk_matchStat(match);
         }
      }
      
      private function handleEndCountDown(param1:ByteArray) : void
      {
         var countDown:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            countDown = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onLocalPk_endCountDown(countDown);
         }
      }
   }
}

