package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.ItemPair;
   import com.mxw.data.copy.CopyPlayerInfo;
   import com.mxw.data.copy.CopyVisitInfo;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class CopyProcessor extends AbstractProcessor
   {
      
      public function CopyProcessor()
      {
         super();
      }
      
      private function action_finish(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var huodongItems:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var pair:ItemPair = null;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
            huodongItems = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               pair = new ItemPair();
               pair.itemid = bytes.readInt();
               pair.count = bytes.readInt();
               huodongItems.push(pair);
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
            channelListener.onCopy_finish(copyId,huodongItems);
         }
      }
      
      private function action_startSingleMode(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var copyType:int = 0;
         var passTime:int = 0;
         var charId:int = 0;
         var minCostTime:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
            copyType = bytes.readInt();
            passTime = bytes.readInt();
            charId = bytes.readInt();
            minCostTime = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_startSingleMode(copyId,copyType,passTime,charId,minCostTime);
         }
      }
      
      public function requestCopy_open(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.COPY_ACTION,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.COPY_ACTION,this.handleCopyAction),new RegisterInfo(ReceiveOpCodes.XIULIAN_ACTION,this.handleXiuLianAction)];
      }
      
      public function requestCopy_finishEscort() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.COPY_ACTION,_loc1_);
      }
      
      public function requestCopy_conform(param1:Boolean) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeByte(param1 ? 1 : 0);
         sendPacket(SendOpCodes.COPY_ACTION,_loc2_);
      }
      
      private function action_gainResult(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var succ:Boolean = false;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
            succ = bytes.readBoolean();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_gianPrizeResult(copyId,succ);
         }
      }
      
      private function action_showEnteringStats(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var time:int = 0;
         var invitor:CopyPlayerInfo = null;
         var members:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var player:CopyPlayerInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
            time = bytes.readInt();
            invitor = new CopyPlayerInfo();
            invitor.decode(bytes);
            members = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               player = new CopyPlayerInfo();
               player.decode(bytes);
               members.push(player);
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
            channelListener.onCopy_showEnteringStats(copyId,time,invitor,members);
         }
      }
      
      private function action_updateEnteringStat(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var charId:int = 0;
         var stat:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
            charId = bytes.readInt();
            stat = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_updateEnteringStat(copyId,charId,stat);
         }
      }
      
      private function action_stopCopyEffect(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_stopCopyEffect(copyId);
         }
      }
      
      private function action_visitHistory(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var visitList:Array = null;
         var i:int = 0;
         var totalCount:int = 0;
         var info:CopyVisitInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            cnt = bytes.readInt();
            visitList = new Array();
            i = 0;
            while(i < cnt)
            {
               info = new CopyVisitInfo();
               info.decode(bytes);
               visitList.push(info);
               i++;
            }
            totalCount = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_visitHistory(visitList,totalCount);
         }
      }
      
      private function handleCopyAction(param1:ByteArray) : void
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
               this.action_visitHistory(bytes);
               break;
            case 1:
               this.action_showEnterClock(bytes);
               break;
            case 2:
               this.action_startCopyEffect(bytes);
               break;
            case 3:
               this.action_showEnteringStats(bytes);
               break;
            case 4:
               this.action_updateEnteringStat(bytes);
               break;
            case 5:
               this.action_startSingleMode(bytes);
               break;
            case 6:
               this.action_stopCopyEffect(bytes);
               break;
            case 7:
               this.action_inviteFail(bytes);
               break;
            case 8:
               this.action_finish(bytes);
               break;
            case 9:
               this.action_gainResult(bytes);
               break;
            case 10:
               this.action_stopTiming(bytes);
         }
      }
      
      private function action_stopTiming(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_stopTiming(copyId);
         }
      }
      
      private function action_inviteFail(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var charId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
            charId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_inviteFail(copyId,charId);
         }
      }
      
      public function requestCopy_gainPrize(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.COPY_ACTION,_loc2_);
      }
      
      public function requestCopy_getHistory() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.COPY_ACTION,_loc1_);
      }
      
      public function requestXiuLianAction(param1:int, param2:Object) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(param1);
         DataUtil.writeObjectAsBuffer(_loc3_,param2);
         sendPacket(SendOpCodes.XIULIAN_ACTION,_loc3_);
      }
      
      private function action_showEnterClock(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var time:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
            time = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_showEnterClock(copyId,time);
         }
      }
      
      private function handleXiuLianAction(param1:ByteArray) : void
      {
         var action:int = 0;
         var data:Object = null;
         var bytes:ByteArray = param1;
         try
         {
            action = int(bytes.readUnsignedByte());
            data = DataUtil.readBufferAsObject(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onXiuLianAction(action,data);
         }
      }
      
      private function action_startCopyEffect(param1:ByteArray) : void
      {
         var copyId:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            copyId = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCopy_startCopyEffect(copyId);
         }
      }
   }
}

