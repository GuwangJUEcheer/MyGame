package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.pk.BattleReportItem;
   import com.mxw.data.pk.PkCandidate;
   import com.mxw.data.pk.PkCharInfo;
   import com.mxw.data.pk.PkHero;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class PkProcessor extends AbstractProcessor
   {
      
      public function PkProcessor()
      {
         super();
      }
      
      private function handleUpdateCandidates(param1:ByteArray) : void
      {
         var i:int = 0;
         var candidateList:Array = null;
         var candidateCount:int = 0;
         var candidate:PkCandidate = null;
         var bytes:ByteArray = param1;
         try
         {
            i = 0;
            candidateList = new Array();
            candidateCount = bytes.readInt();
            i = 0;
            while(i < candidateCount)
            {
               candidate = new PkCandidate();
               candidate.decode(bytes);
               candidateList.push(candidate);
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
            channelListener.onPk_updateCandidates(candidateList);
         }
      }
      
      public function PK_searchHeroPaiHang() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.PK_ACTION,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.PK_ACTION,this.handlePkAction)];
      }
      
      private function handleUpdateAwardInfo(param1:ByteArray) : void
      {
         var awardLevel:int = 0;
         var awardStat:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            awardLevel = bytes.readInt();
            awardStat = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_updateAwardStat(awardLevel,awardStat);
         }
      }
      
      private function handlePanelInfo(param1:ByteArray) : void
      {
         var i:int = 0;
         var pkLevel:int = 0;
         var candidateList:Array = null;
         var reportsList:Array = null;
         var pkInfo:PkCharInfo = null;
         var candidateCount:int = 0;
         var reportCount:int = 0;
         var candidate:PkCandidate = null;
         var report:BattleReportItem = null;
         var bytes:ByteArray = param1;
         try
         {
            i = 0;
            pkLevel = bytes.readInt();
            candidateList = new Array();
            reportsList = new Array();
            pkInfo = new PkCharInfo();
            candidateCount = bytes.readInt();
            i = 0;
            while(i < candidateCount)
            {
               candidate = new PkCandidate();
               candidate.decode(bytes);
               candidateList.push(candidate);
               i++;
            }
            reportCount = bytes.readInt();
            i = 0;
            while(i < reportCount)
            {
               report = new BattleReportItem();
               report.decode(bytes);
               reportsList.push(report);
               i++;
            }
            pkInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_panelInfo(pkLevel,candidateList,reportsList,pkInfo);
         }
      }
      
      public function PK_gainPaiHangPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(5);
         sendPacket(SendOpCodes.PK_ACTION,_loc1_);
      }
      
      private function handleChallengedReport(param1:ByteArray) : void
      {
         var report:BattleReportItem = null;
         var bytes:ByteArray = param1;
         try
         {
            report = new BattleReportItem();
            report.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_challengedReport(report);
         }
      }
      
      private function handleShowPaiHangPrize(param1:ByteArray) : void
      {
         var pkLevel:int = 0;
         var yueli:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            pkLevel = bytes.readInt();
            yueli = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_showPaiHangPrize(pkLevel,yueli);
         }
      }
      
      public function PK_killCdAndStart(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(6);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PK_ACTION,_loc3_);
      }
      
      public function PK_requestOpenPanel() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.PK_ACTION,_loc1_);
      }
      
      public function PK_requestKillCd() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.PK_ACTION,_loc1_);
      }
      
      public function PK_requestStartPk(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.PK_ACTION,_loc3_);
      }
      
      private function handleShowBattleCountDown(param1:ByteArray) : void
      {
         var countDownSeconds:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            countDownSeconds = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_showBattleCountDown(countDownSeconds);
         }
      }
      
      private function handleUpdateReports(param1:ByteArray) : void
      {
         var i:int = 0;
         var reportsList:Array = null;
         var reportCount:int = 0;
         var report:BattleReportItem = null;
         var bytes:ByteArray = param1;
         try
         {
            i = 0;
            reportsList = new Array();
            reportCount = bytes.readInt();
            i = 0;
            while(i < reportCount)
            {
               report = new BattleReportItem();
               report.decode(bytes);
               reportsList.push(report);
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
            channelListener.onPk_updateBattleReports(reportsList);
         }
      }
      
      private function handleShowBattleRemainTime(param1:ByteArray) : void
      {
         var remainSeconds:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            remainSeconds = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_showBattleRemainTime(remainSeconds);
         }
      }
      
      private function handleUpdatePkLevel(param1:ByteArray) : void
      {
         var pkLevel:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            pkLevel = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_updatePkLevel(pkLevel);
         }
      }
      
      private function handlePkAction(param1:ByteArray) : void
      {
         var cmd:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cmd = bytes.readByte();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(cmd)
         {
            case 0:
               this.handlePanelInfo(bytes);
               break;
            case 1:
               this.handleUpdatePkLevel(bytes);
               break;
            case 2:
               this.handleUpdateCandidates(bytes);
               break;
            case 3:
               this.handleUpdateReports(bytes);
               break;
            case 4:
               this.handleUpdatePkInfo(bytes);
               break;
            case 5:
               this.handleShowBattleRemainTime(bytes);
               break;
            case 6:
               this.handleShowBattleCountDown(bytes);
               break;
            case 7:
               this.handleShowBattlePrize(bytes);
               break;
            case 8:
               this.handleShowPaiHangPrize(bytes);
               break;
            case 9:
               this.handleShowHeroList(bytes);
               break;
            case 10:
               this.handleChallengedReport(bytes);
               break;
            case 11:
               this.handleUpdateAwardInfo(bytes);
         }
      }
      
      private function handleUpdatePkInfo(param1:ByteArray) : void
      {
         var pkInfo:PkCharInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            pkInfo = new PkCharInfo();
            pkInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_updatePkInfo(pkInfo);
         }
      }
      
      private function handleShowBattlePrize(param1:ByteArray) : void
      {
         var win:Boolean = false;
         var yueli:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            win = bytes.readBoolean();
            yueli = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onPk_showBattlePrize(win,yueli);
         }
      }
      
      private function handleShowHeroList(param1:ByteArray) : void
      {
         var heros:Array = null;
         var heroCount:int = 0;
         var i:int = 0;
         var hero:PkHero = null;
         var bytes:ByteArray = param1;
         try
         {
            heros = new Array();
            heroCount = bytes.readInt();
            i = 0;
            while(i < heroCount)
            {
               hero = new PkHero();
               hero.decode(bytes);
               heros.push(hero);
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
            channelListener.onPk_showHeroList(heros);
         }
      }
      
      public function PK_requestAddPkCount() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(3);
         sendPacket(SendOpCodes.PK_ACTION,_loc1_);
      }
   }
}

