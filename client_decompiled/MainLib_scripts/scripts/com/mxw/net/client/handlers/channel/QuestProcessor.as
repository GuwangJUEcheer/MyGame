package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.Int32List;
   import com.mxw.data.quest.QuestActionType;
   import com.mxw.data.quest.QuestStatusInfo;
   import com.mxw.data.utils.ArrayCodec;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public final class QuestProcessor extends AbstractProcessor
   {
      
      private var logger_:ILogger = Log.getLogger("QuestProcessor");
      
      public function QuestProcessor()
      {
         super();
      }
      
      private function actionMixinFlyNotice(param1:ByteArray) : void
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
            channelListener.onMinxinFlyNotice(remainSec);
         }
      }
      
      protected function handleShowQuestCompletionPacket(param1:ByteArray) : void
      {
         var questId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            questId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onShowQuestCompletion(questId);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.SHOW_QUEST_COMPLETION,this.handleShowQuestCompletionPacket),new RegisterInfo(ReceiveOpCodes.QUEST_INFO,this.handleQuestInfoPacket),new RegisterInfo(ReceiveOpCodes.QUEST_INFO_UPDATE,this.handleQuestInfoUpdatePacket),new RegisterInfo(ReceiveOpCodes.UPDATE_NPC_QUEST_STATUS,this.handleUpdateQuestStatusPacket),new RegisterInfo(ReceiveOpCodes.MIXIN,this.handleUpdateMixinStatusPacket)];
      }
      
      public function requestMixin_updateStatus() : void
      {
         this.requestMixin_common(4,{});
      }
      
      private function actionMinxinUpdate(param1:ByteArray) : void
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
            channelListener.onMinxinUpdate(data);
         }
      }
      
      protected function handleUpdateQuestStatusPacket(param1:ByteArray) : void
      {
         var objectId:int = 0;
         var questStatus:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            objectId = bytes.readInt();
            questStatus = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            this.logger_.debug("onUpdateQuestStatus objectId = {0}, questStatus = {1}",objectId,questStatus);
            channelListener.onUpdateQuestStatusPacket(objectId,questStatus);
         }
      }
      
      public function requestMixin_answerHelp(param1:int) : void
      {
         var _loc2_:Object = {"taId":param1};
         this.requestMixin_common(8,_loc2_);
      }
      
      public function requestMixin_startQuest() : void
      {
         this.requestMixin_common(2,{});
      }
      
      public function requestFlagQuest(param1:int) : void
      {
         this.requestQuestAction(QuestActionType.FLAG_QUEST,param1);
      }
      
      protected function handleQuestInfoPacket(param1:ByteArray) : void
      {
         var allQuestsInfo:Int32List;
         var bytes:ByteArray = param1;
         this.logger_.debug("handleQuestInfoPacket");
         allQuestsInfo = new Int32List();
         try
         {
            allQuestsInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onAllQuestsInfo(allQuestsInfo);
         }
      }
      
      private function actionMixinShowFlag(param1:ByteArray) : void
      {
         var chrId:int = 0;
         var color:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            chrId = bytes.readInt();
            color = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMinxinShowFlag(chrId,color);
         }
      }
      
      public function requestUnflagQuest(param1:int) : void
      {
         this.requestQuestAction(QuestActionType.UNFLAG_QUEST,param1);
      }
      
      public function requestCanStartQuestInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getQuestInfoPacket();
         _loc1_.writeByte(2);
         sendPacket(SendOpCodes.QUEST_INFO,_loc1_);
      }
      
      private function requestMixin_common(param1:int, param2:Object) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         sendPacket(SendOpCodes.MIXIN,_loc3_);
      }
      
      public function requestMixin_askBanghuiHelp() : void
      {
         this.requestMixin_common(7,{});
      }
      
      protected function actionSingleProgressUpdate(param1:ByteArray) : void
      {
         var questId:int = 0;
         var updateId:int = 0;
         var updateName:String = null;
         var data:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            questId = bytes.readInt();
            updateId = bytes.readInt();
            updateName = bytes.readUTF();
            data = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onQuestProgessUpdate(questId,updateId,updateName,data);
         }
      }
      
      public function requestMixin_completeQuest() : void
      {
         this.requestMixin_common(3,{});
      }
      
      public function requestMixin_refresh(param1:int) : void
      {
         this.requestMixin_common(1,{"color":param1});
      }
      
      public function requestStartedQuestInfo() : void
      {
         var _loc1_:ByteArray = PacketCreator.getQuestInfoPacket();
         _loc1_.writeByte(1);
         sendPacket(SendOpCodes.QUEST_INFO,_loc1_);
      }
      
      protected function actionAllProgressUpdate(param1:ByteArray) : void
      {
         var statusInfo:QuestStatusInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            statusInfo = new QuestStatusInfo();
            statusInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onQuestProgessUpdateAll(statusInfo);
         }
      }
      
      private function actionMixinInvicibleBuff(param1:ByteArray) : void
      {
         var invicible:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            invicible = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMinxinInvicible(invicible);
         }
      }
      
      private function actionMixinPlayerKilledFailed(param1:ByteArray) : void
      {
         var exp:int = 0;
         var zq:int = 0;
         var banghuiName:String = null;
         var playerName:String = null;
         var bytes:ByteArray = param1;
         try
         {
            exp = bytes.readInt();
            zq = bytes.readInt();
            banghuiName = bytes.readUTF();
            playerName = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMinxinPlayerKilledFailed(exp,zq,banghuiName,playerName);
         }
      }
      
      public function requestQuestActLevelIncrease(param1:int) : void
      {
         this.requestQuestAction(QuestActionType.INCREASE_QUEST_ACT_LEVEL,param1);
      }
      
      public function requestMixin_getGain() : void
      {
         this.requestMixin_common(6,{});
      }
      
      protected function requestQuestAction(param1:int, param2:int, param3:int = -1, param4:int = -1) : void
      {
         var _loc5_:ByteArray = PacketCreator.getQuestActionRequestPacket(param1,param2,param3,param4);
         sendPacket(SendOpCodes.QUEST_ACTION,_loc5_);
      }
      
      private function actionMixinKillPlayer(param1:ByteArray) : void
      {
         var exp:int = 0;
         var zq:int = 0;
         var banghuiName:String = null;
         var playerName:String = null;
         var count:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            exp = bytes.readInt();
            zq = bytes.readInt();
            banghuiName = bytes.readUTF();
            playerName = bytes.readUTF();
            count = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMinxinKillPlayer(exp,zq,banghuiName,playerName,count);
         }
      }
      
      private function actionMixinLuckFactor(param1:ByteArray) : void
      {
         var luckyFactor:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            luckyFactor = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMinxinLuckyFactor(luckyFactor);
         }
      }
      
      public function requestForfeitQuest(param1:int) : void
      {
         this.requestQuestAction(QuestActionType.FORFEIT_QUEST,param1);
      }
      
      private function actionMixinAskHelp(param1:ByteArray) : void
      {
         var chrId:int = 0;
         var name:String = null;
         var bytes:ByteArray = param1;
         try
         {
            chrId = bytes.readInt();
            name = bytes.readUTF();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onMinxinAskHelp(chrId,name);
         }
      }
      
      public function requestQuestLoopComplete(param1:int) : void
      {
         this.requestQuestAction(QuestActionType.COMPLETE_QUEST_LOOP,param1);
      }
      
      protected function handleUpdateMixinStatusPacket(param1:ByteArray) : void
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
               this.actionMinxinUpdate(bytes);
               break;
            case 2:
               this.actionMixinFlyNotice(bytes);
               break;
            case 3:
               this.actionMixinInvicibleBuff(bytes);
               break;
            case 4:
               this.actionMixinLuckFactor(bytes);
               break;
            case 5:
               this.actionMixinPlayerKilledFailed(bytes);
               break;
            case 6:
               this.actionMixinKillPlayer(bytes);
               break;
            case 7:
               this.actionMixinAskHelp(bytes);
               break;
            case 8:
               this.actionMixinShowFlag(bytes);
         }
      }
      
      public function requestQuestReqLevelDecrease(param1:int) : void
      {
         this.requestQuestAction(QuestActionType.DECREASE_QUEST_REQ_LEVEL,param1);
      }
      
      protected function actionCanStartQuestList(param1:ByteArray) : void
      {
         var canStartQuestsInfo:Int32List = null;
         var bytes:ByteArray = param1;
         try
         {
            canStartQuestsInfo = new Int32List();
            canStartQuestsInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCanStartQuestList(canStartQuestsInfo);
         }
      }
      
      protected function handleQuestInfoUpdatePacket(param1:ByteArray) : void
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
               this.actionSingleProgressUpdate(bytes);
               break;
            case 2:
               this.actionAllProgressUpdate(bytes);
               break;
            case 3:
               this.actionQuestListUpdate(bytes);
               break;
            case 4:
               this.actionCanStartQuestList(bytes);
               break;
            case 5:
               this.actionShowLoopLevelChange(bytes);
         }
      }
      
      protected function actionQuestListUpdate(param1:ByteArray) : void
      {
         var codec:ArrayCodec = null;
         var bytes:ByteArray = param1;
         try
         {
            codec = new ArrayCodec(QuestStatusInfo);
            codec.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onStartedQuestList(codec.value);
         }
      }
      
      public function requestMixin_cancelQuest() : void
      {
         this.requestMixin_common(5,{});
      }
      
      protected function actionShowLoopLevelChange(param1:ByteArray) : void
      {
         var statusInfo:QuestStatusInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            statusInfo = new QuestStatusInfo();
            statusInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onQuestLoopLevelChange(statusInfo);
         }
      }
   }
}

