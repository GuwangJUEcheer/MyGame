package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.banghui.BanghuiCreateInfo;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class BanghuiProcessor extends AbstractProcessor
   {
      
      public function BanghuiProcessor()
      {
         super();
      }
      
      public function requestRejectApply(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(13);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestQueryBanghuiBossTime(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(201);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.BANGHUI,this.handleBanghuiPacket)];
      }
      
      public function requestChangeLeader(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(18);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      private function actionBanghuiCreateResult(param1:ByteArray) : void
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
            channelListener.onBanghuiCreateResult(data);
         }
      }
      
      public function requestBanghuiShopData() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeShort(205);
         sendPacket(SendOpCodes.BANGHUI,_loc1_);
      }
      
      public function requestBuyBanghuiShopItem(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(206);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestQueryBanghuiFlag(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(103);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      private function actionBanghuiSummary(param1:ByteArray) : void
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
            channelListener.onBanghuiSummary(data);
         }
      }
      
      public function requestUpgradeFlag(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(10);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.BANGHUI,_loc3_);
      }
      
      public function requestQueryBanghuiSummary(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(102);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestChangeMemberNick(param1:int, param2:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(16);
         _loc3_.writeInt(param1);
         _loc3_.writeUTF(param2);
         sendPacket(SendOpCodes.BANGHUI,_loc3_);
      }
      
      private function actionBanghuiShopData(param1:ByteArray) : void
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
            channelListener.onBanghuiShopData(data);
         }
      }
      
      private function actionBanghuiCharOnline(param1:ByteArray) : void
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
            channelListener.onBanghuiCharOnline(data);
         }
      }
      
      public function requestApply(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      private function actionBanghuiShowInfo(param1:ByteArray) : void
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
            channelListener.onBanghuiShowInfo(data);
         }
      }
      
      private function actionBanghuiCheckNameResult(param1:ByteArray) : void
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
            channelListener.onBanghuiCheckNameResult(data);
         }
      }
      
      private function actionBanghuiLeaveMember(param1:ByteArray) : void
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
            channelListener.onBanghuiLeaveMember(data);
         }
      }
      
      private function handleBanghuiPacket(param1:ByteArray) : void
      {
         var action:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            action = bytes.readShort();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         switch(action)
         {
            case 1:
               this.actionBanghuiSummary(bytes);
               break;
            case 2:
               this.actionBanghuiCreateResult(bytes);
               break;
            case 3:
               this.actionBanghuiList(bytes);
               break;
            case 4:
               this.actionBanghuiFlag(bytes);
               break;
            case 5:
               this.actionBanghuiContriList(bytes);
               break;
            case 6:
               this.actionBanghuiMemberList(bytes);
               break;
            case 7:
               this.actionBanghuiNewMember(bytes);
               break;
            case 8:
               this.actionBanghuiMemberApply(bytes);
               break;
            case 9:
               this.actionBanghuiRejectInvitation(bytes);
               break;
            case 10:
               this.actionBanghuiCharOffline(bytes);
               break;
            case 11:
               this.actionBanghuiCharOnline(bytes);
               break;
            case 12:
               this.actionBanghuiExpelMember(bytes);
               break;
            case 13:
               this.actionBanghuiDisband(bytes);
               break;
            case 14:
               this.actionBanghuiLeaveMember(bytes);
               break;
            case 15:
               this.actionBanghuiInfo(bytes);
               break;
            case 16:
               this.actionBanghuiInvitation(bytes);
               break;
            case 17:
               this.actionBanghuiContriResult(bytes);
               break;
            case 18:
               this.actionBanghuiMemberData(bytes);
               break;
            case 19:
               this.actionBanghuiCheckNameResult(bytes);
               break;
            case 20:
               this.actionBanghuiContriValue(bytes);
               break;
            case 21:
               this.actionBanghuiShowInfo(bytes);
               break;
            case 22:
               this.actionBanghuiUpdatePlugFlagCnt(bytes);
               break;
            case 23:
               this.actionBanghuiShopData(bytes);
         }
      }
      
      private function actionBanghuiMemberList(param1:ByteArray) : void
      {
         var data:Array = null;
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
            channelListener.onBanghuiMemberList(data);
         }
      }
      
      private function actionBanghuiCharOffline(param1:ByteArray) : void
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
            channelListener.onBanghuiCharOffline(data);
         }
      }
      
      private function actionBanghuiExpelMember(param1:ByteArray) : void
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
            channelListener.onBanghuiExpelMember(data);
         }
      }
      
      private function actionBanghuiMemberData(param1:ByteArray) : void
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
            channelListener.onBanghuiMemberData(data);
         }
      }
      
      public function requestEnterBanghuiBossMap() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeShort(203);
         sendPacket(SendOpCodes.BANGHUI,_loc1_);
      }
      
      private function actionBanghuiDisband(param1:ByteArray) : void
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
            channelListener.onBanghuiDisband(data);
         }
      }
      
      public function requestAcceptApply(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(14);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      private function actionBanghuiFlag(param1:ByteArray) : void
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
            channelListener.onBanghuiFlag(data);
         }
      }
      
      public function requestDisband() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeShort(5);
         sendPacket(SendOpCodes.BANGHUI,_loc1_);
      }
      
      public function requestExpel(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestContribution(param1:Array) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(12);
         DataUtil.writeObjectAsBuffer(_loc2_,param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestFlagMap(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(11);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestQueryBanghuiContribution(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(104);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestQueryBanghuiMemberList(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(105);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestChangeFlagStyle(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(9);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.BANGHUI,_loc3_);
      }
      
      public function requestRejectInvitation(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestQueryBanghuiList(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(101);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.BANGHUI,_loc3_);
      }
      
      private function actionBanghuiNewMember(param1:ByteArray) : void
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
            channelListener.onBanghuiNewMember(data);
         }
      }
      
      public function requestChangeAutoAcceptMember(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(20);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestChangeFlagName(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(8);
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestChangeNotice(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(7);
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestGainHanghuiBossPrize() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeShort(204);
         sendPacket(SendOpCodes.BANGHUI,_loc1_);
      }
      
      private function actionBanghuiUpdatePlugFlagCnt(param1:ByteArray) : void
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
            channelListener.onBanghuiUpdatePlugFlagCnt(data);
         }
      }
      
      private function actionBanghuiContriResult(param1:ByteArray) : void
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
            channelListener.onBanghuiContriResult(data);
         }
      }
      
      public function requestChangeMemberRank(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(17);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.BANGHUI,_loc3_);
      }
      
      private function actionBanghuiRejectInvitation(param1:ByteArray) : void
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
            channelListener.onBanghuiRejectInvitation(data);
         }
      }
      
      private function actionBanghuiInvitation(param1:ByteArray) : void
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
            channelListener.onBanghuiInvitation(data);
         }
      }
      
      public function requestLeave() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeShort(6);
         sendPacket(SendOpCodes.BANGHUI,_loc1_);
      }
      
      public function requestCreate(param1:BanghuiCreateInfo) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(1);
         param1.encode(_loc2_);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      private function actionBanghuiList(param1:ByteArray) : void
      {
         var totalLen:int = 0;
         var numPerPage:int = 0;
         var pageId:int = 0;
         var data:Array = null;
         var bytes:ByteArray = param1;
         try
         {
            totalLen = bytes.readInt();
            numPerPage = bytes.readInt();
            pageId = bytes.readInt();
            data = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onBanghuiList(totalLen,numPerPage,pageId,data);
         }
      }
      
      private function actionBanghuiMemberApply(param1:ByteArray) : void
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
            channelListener.onBanghuiMemberApply(data);
         }
      }
      
      public function requestAcceptInvitation(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(15);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestSetBanghuiBossTime(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeShort(202);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.BANGHUI,_loc3_);
      }
      
      private function actionBanghuiContriList(param1:ByteArray) : void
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
            channelListener.onBanghuiContriList(data);
         }
      }
      
      public function requestCheckBanghuiName(param1:String) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(21);
         _loc2_.writeUTF(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
      
      public function requestKickBanghuiLeader() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeShort(22);
         sendPacket(SendOpCodes.BANGHUI,_loc1_);
      }
      
      private function actionBanghuiContriValue(param1:ByteArray) : void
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
            channelListener.onBanghuiContriValue(data);
         }
      }
      
      private function actionBanghuiInfo(param1:ByteArray) : void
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
            channelListener.onBanghuiInfo(data);
         }
      }
      
      public function requestInvite(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeShort(19);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.BANGHUI,_loc2_);
      }
   }
}

