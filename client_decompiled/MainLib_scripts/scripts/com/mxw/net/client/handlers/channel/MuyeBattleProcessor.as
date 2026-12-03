package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.muyebattle.MuYeBattlePlayerInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class MuyeBattleProcessor extends AbstractProcessor
   {
      
      public function MuyeBattleProcessor()
      {
         super();
      }
      
      private function action_stopBattleRemainSec(param1:ByteArray) : void
      {
         var remainSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_stopBattleRemainSec(remainSec);
         }
      }
      
      public function requestPrize(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(3);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.MUYE_BATTLE,_loc3_);
      }
      
      public function muyeBattleProcessor() : void
      {
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.MUYE_BATTLE,this.handleZhongQiuHuodongAction)];
      }
      
      public function requestLeave() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.MUYE_BATTLE,_loc1_);
      }
      
      public function requestEnter() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.MUYE_BATTLE,_loc1_);
      }
      
      public function requestPanelInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.MUYE_BATTLE,_loc1_);
      }
      
      private function action_updateFamePoint(param1:ByteArray) : void
      {
         var famePoint:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            famePoint = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_updateFamePoint(famePoint);
         }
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
            channelListener.onMuyeBattle_countDown(sec);
         }
      }
      
      private function action_enterPlayer(param1:ByteArray) : void
      {
         var info:MuYeBattlePlayerInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            info = new MuYeBattlePlayerInfo();
            info.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_enterPlayer(info);
         }
      }
      
      private function handleZhongQiuHuodongAction(param1:ByteArray) : void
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
               this.action_popEnterIcon(bytes);
               break;
            case 1:
               this.action_showPanel(bytes);
               break;
            case 2:
               this.action_enterPlayer(bytes);
               break;
            case 3:
               this.action_totalList(bytes);
               break;
            case 4:
               this.action_selfStatic(bytes);
               break;
            case 5:
               this.action_leavePlayer(bytes);
               break;
            case 6:
               this.action_updatePlayerPoint(bytes);
               break;
            case 7:
               this.action_showBattleResult(bytes);
               break;
            case 8:
               this.action_updateFamePoint(bytes);
               break;
            case 9:
               this.action_stopBattleRemainSec(bytes);
               break;
            case 10:
               this.action_updateTopRanker(bytes);
               break;
            case 11:
               this.action_countDown(bytes);
         }
      }
      
      private function action_selfStatic(param1:ByteArray) : void
      {
         var killCnt:int = 0;
         var point:int = 0;
         var combo:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            killCnt = bytes.readInt();
            point = bytes.readInt();
            combo = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_selfStatic(killCnt,point,combo);
         }
      }
      
      private function action_leavePlayer(param1:ByteArray) : void
      {
         var playerId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_leavePlayer(playerId);
         }
      }
      
      private function action_popEnterIcon(param1:ByteArray) : void
      {
         var remainSec:int = 0;
         var zhanDouSec:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainSec = bytes.readInt();
            zhanDouSec = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_popEnterIcon(remainSec,zhanDouSec);
         }
      }
      
      private function action_totalList(param1:ByteArray) : void
      {
         var arr:Array = null;
         var size:int = 0;
         var i:int = 0;
         var info:MuYeBattlePlayerInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            arr = [];
            size = bytes.readInt();
            i = 0;
            while(i < size)
            {
               info = new MuYeBattlePlayerInfo();
               info.decode(bytes);
               arr.push(info);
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
            channelListener.onMuyeBattle_totalList(arr);
         }
      }
      
      private function action_showBattleResult(param1:ByteArray) : void
      {
         var killCnt:int = 0;
         var frame:int = 0;
         var rank:int = 0;
         var money:int = 0;
         var exp:int = 0;
         var team1KillCnt:int = 0;
         var team2KillCnt:int = 0;
         var combo:int = 0;
         var totalFame:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            killCnt = bytes.readInt();
            frame = bytes.readInt();
            rank = bytes.readInt();
            money = bytes.readInt();
            exp = bytes.readInt();
            team1KillCnt = bytes.readInt();
            team2KillCnt = bytes.readInt();
            combo = bytes.readInt();
            totalFame = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_showBattleResult(killCnt,frame,rank,money,exp,team1KillCnt,team2KillCnt,combo,totalFame);
         }
      }
      
      private function action_updateTopRanker(param1:ByteArray) : void
      {
         var id:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            id = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_updateTopRanker(id);
         }
      }
      
      private function action_updatePlayerPoint(param1:ByteArray) : void
      {
         var playerId:int = 0;
         var point:int = 0;
         var title:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            playerId = bytes.readInt();
            point = bytes.readInt();
            title = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_updatePlayerPoint(playerId,point,title);
         }
      }
      
      private function action_showPanel(param1:ByteArray) : void
      {
         var team1Num:int = 0;
         var team2Num:int = 0;
         var point:int = 0;
         var team1Point:int = 0;
         var team2Point:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            team1Num = bytes.readInt();
            team2Num = bytes.readInt();
            point = bytes.readInt();
            team1Point = bytes.readInt();
            team2Point = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMuyeBattle_showPanel(team1Num,team2Num,point,team1Point,team2Point);
         }
      }
   }
}

