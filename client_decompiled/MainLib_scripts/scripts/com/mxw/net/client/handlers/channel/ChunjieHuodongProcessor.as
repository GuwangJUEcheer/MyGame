package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.chunjiehuodong.KillDaSheWanInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class ChunjieHuodongProcessor extends AbstractProcessor
   {
      
      public function ChunjieHuodongProcessor()
      {
         super();
      }
      
      public function requestSubmitMultigainCard() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      public function requestGetKillDaSheWanPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      private function action_chunJieQianDaoSuccess(param1:ByteArray) : void
      {
         var ss:int = 0;
         var suc:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            ss = int(bytes.readUnsignedByte());
            suc = ss == 1 ? true : false;
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChujieHuodong_chunJieQianDaoSuccess(suc);
         }
      }
      
      private function action_showChunjieHuodong(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         try
         {
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChujieHuodong_showChunjieHuodong();
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.CHUNJIE_HUODONG,this.handleChunjieHuodongAction)];
      }
      
      private function action_multigainCardInfoResult(param1:ByteArray) : void
      {
         var yesterdayCnt:int = 0;
         var todayCnt:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            yesterdayCnt = bytes.readInt();
            todayCnt = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChujieHuodong_multigainCardInfoResult(yesterdayCnt,todayCnt);
         }
      }
      
      private function action_chunJieQianDaoResult(param1:ByteArray) : void
      {
         var sysTime:Number = NaN;
         var len:int = 0;
         var days:Array = null;
         var i:int = 0;
         var starTime:Number = NaN;
         var endTime:Number = NaN;
         var online:Number = NaN;
         var lingFinalPrize:Boolean = false;
         var day:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            sysTime = bytes.readInt() * 1000;
            len = bytes.readInt();
            days = [];
            i = 0;
            while(i < len)
            {
               day = bytes.readInt();
               days.push(day);
               i++;
            }
            starTime = bytes.readInt() * 1000;
            endTime = bytes.readInt() * 1000;
            online = bytes.readInt();
            lingFinalPrize = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChujieHuodong_chunJieQianDaoResult(sysTime,days,starTime,endTime,online,lingFinalPrize);
         }
      }
      
      public function requestQianDaoInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(6);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      public function requestJiQingManManInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      public function requestGetMultigainCardInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      public function requestGetKillDaSheWanList() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      public function requestQianDaoTenDayPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(8);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      private function action_showJiQingManMan(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cnt = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChujieHuodong_JiQingManManInfo(cnt);
         }
      }
      
      public function requestLingQuJiQingManManPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(5);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
      
      private function action_showKillDaSheWanList(param1:ByteArray) : void
      {
         var size:int = 0;
         var arr:Array = null;
         var i:int = 0;
         var killCnt:int = 0;
         var info:KillDaSheWanInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            size = bytes.readInt();
            arr = [];
            i = 0;
            while(i < size)
            {
               info = new KillDaSheWanInfo();
               info.chrId = bytes.readInt();
               info.chrName = bytes.readUTF();
               info.cnt = bytes.readInt();
               arr.push(info);
               i++;
            }
            killCnt = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChujieHuodong_killDaSheWanList(arr,killCnt);
         }
      }
      
      private function action_multigainCardSubmitResult(param1:ByteArray) : void
      {
         var successCnt:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            successCnt = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onChujieHuodong_multigainCardSubmitResult(successCnt);
         }
      }
      
      private function handleChunjieHuodongAction(param1:ByteArray) : void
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
               this.action_showKillDaSheWanList(bytes);
               break;
            case 1:
               this.action_multigainCardInfoResult(bytes);
               break;
            case 2:
               this.action_multigainCardSubmitResult(bytes);
               break;
            case 3:
               this.action_showChunjieHuodong(bytes);
               break;
            case 4:
               this.action_showJiQingManMan(bytes);
               break;
            case 5:
               this.action_chunJieQianDaoResult(bytes);
               break;
            case 6:
               this.action_chunJieQianDaoSuccess(bytes);
         }
      }
      
      public function requestQianDaoOneDayPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(7);
         sendPacket(SendOpCodes.CHUNJIE_HUODONG,_loc1_);
      }
   }
}

