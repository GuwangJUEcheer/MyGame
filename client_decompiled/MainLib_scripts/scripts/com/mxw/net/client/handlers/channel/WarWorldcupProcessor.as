package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.war.WarWorldcupResultInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class WarWorldcupProcessor extends AbstractProcessor
   {
      
      public function WarWorldcupProcessor()
      {
         super();
      }
      
      private function action_popFlyNotice(param1:ByteArray) : void
      {
         var rank:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            rank = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarWorldCup_popFlyNotice(rank);
         }
      }
      
      public function registerPlayer() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.WAR_WORLDCUP,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_WORLDCUP,this.handleAction)];
      }
      
      private function action_countDown(param1:ByteArray) : void
      {
         var sec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            sec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarWorldCup_countDown(sec);
         }
      }
      
      public function getWinnerInfo(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(0);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.WAR_WORLDCUP,_loc2_);
      }
      
      private function action_popRule(param1:ByteArray) : void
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
            channelListener.onWarWorldCup_popRule();
         }
      }
      
      public function enterZhuWei() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(6);
         sendPacket(SendOpCodes.WAR_WORLDCUP,_loc1_);
      }
      
      private function action_getInvicible(param1:ByteArray) : void
      {
         var duration:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            duration = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarWorldCup_getInvicible(duration);
         }
      }
      
      private function action_queryMatchResult(param1:ByteArray) : void
      {
         var result:Array = null;
         var i:int = 0;
         var startTime:int = 0;
         var zhuWeiRound:int = 0;
         var zhuWeiId:int = 0;
         var finishRound:int = 0;
         var info:WarWorldcupResultInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            result = new Array();
            i = 0;
            while(i < 32)
            {
               info = new WarWorldcupResultInfo();
               info.charId = bytes.readInt();
               info.rank = bytes.readInt();
               info.name = bytes.readUTF();
               info.zhuWeiCnt = bytes.readInt();
               info.nextWarTime = bytes.readInt();
               info.xiaoZu = i + 1;
               result.push(info);
               i++;
            }
            startTime = bytes.readInt();
            zhuWeiRound = bytes.readInt();
            zhuWeiId = bytes.readInt();
            finishRound = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarWorldCup_updateCupResults(result,startTime,zhuWeiRound,zhuWeiId,finishRound);
         }
      }
      
      public function zhuWei(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.WAR_WORLDCUP,_loc2_);
      }
      
      public function playerLeave() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(5);
         sendPacket(SendOpCodes.WAR_WORLDCUP,_loc1_);
      }
      
      public function queryMatchResult() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.WAR_WORLDCUP,_loc1_);
      }
      
      private function action_popWin(param1:ByteArray) : void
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
            channelListener.onWarWorldCup_popWin();
         }
      }
      
      public function getPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.WAR_WORLDCUP,_loc1_);
      }
      
      private function handleAction(param1:ByteArray) : void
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
               this.action_queryMatchResult(bytes);
               break;
            case 1:
               this.action_popWin(bytes);
               break;
            case 2:
               this.action_popRule(bytes);
               break;
            case 3:
               this.action_getInvicible(bytes);
               break;
            case 4:
               this.action_popFlyNotice(bytes);
               break;
            case 5:
               this.action_countDown(bytes);
         }
      }
   }
}

