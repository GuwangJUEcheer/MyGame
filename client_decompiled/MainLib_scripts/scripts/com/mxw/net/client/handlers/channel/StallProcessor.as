package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.stall.StallInfo;
   import com.mxw.data.stall.StallItemInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class StallProcessor extends AbstractProcessor
   {
      
      public function StallProcessor()
      {
         super();
      }
      
      public function requestStallRemoveFromStall(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(6);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.STALL_ACTION,_loc2_);
      }
      
      public function requestStallAddItemToStall(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         var _loc6_:ByteArray = PacketCreator.getEmptyPacket();
         _loc6_.writeInt(4);
         _loc6_.writeByte(param1);
         _loc6_.writeShort(param2);
         _loc6_.writeShort(param3);
         _loc6_.writeInt(param4);
         _loc6_.writeInt(param5);
         sendPacket(SendOpCodes.STALL_ACTION,_loc6_);
      }
      
      private function handleStallAction_addItem(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var item:StallItemInfo = new StallItemInfo();
         try
         {
            item.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onStallAddItem(item);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.STALL_ACTION,this.handlePetAction)];
      }
      
      public function requestStallBuyItem(param1:int, param2:String, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(7);
         _loc4_.writeInt(param1);
         _loc4_.writeUTF(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.STALL_ACTION,_loc4_);
      }
      
      private function handleStallAction_listStalls(param1:ByteArray) : void
      {
         var stallnum:int = 0;
         var i:int = 0;
         var info:StallInfo = null;
         var bytes:ByteArray = param1;
         var total:int = 0;
         var stalls:Array = new Array();
         try
         {
            total = bytes.readInt();
            stallnum = bytes.readInt();
            i = 0;
            while(i < stallnum)
            {
               info = new StallInfo();
               info.decode(bytes);
               stalls.push(info);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onStallList(total,stalls);
         }
      }
      
      protected function handlePetAction(param1:ByteArray) : void
      {
         var _loc2_:int = param1.readInt();
         switch(_loc2_)
         {
            case 0:
               this.handleStallAction_listStalls(param1);
               break;
            case 1:
               this.handleStallAction_showStall(param1);
               break;
            case 2:
               this.handleStallAction_addItem(param1);
               break;
            case 3:
               this.handleStallAction_removeItem(param1);
               break;
            case 4:
               this.handleStallAction_addLog(param1);
         }
      }
      
      public function requestStallList(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(0);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.STALL_ACTION,_loc3_);
      }
      
      private function handleStallAction_showStall(param1:ByteArray) : void
      {
         var itemnum:int = 0;
         var i:int = 0;
         var lognum:int = 0;
         var j:int = 0;
         var item:StallItemInfo = null;
         var text:String = null;
         var bytes:ByteArray = param1;
         var playerId:int = 0;
         var playerName:String = null;
         var stallName:String = null;
         var items:Array = new Array();
         var logs:Array = new Array();
         try
         {
            playerId = bytes.readInt();
            playerName = bytes.readUTF();
            stallName = bytes.readUTF();
            itemnum = bytes.readInt();
            i = 0;
            while(i < itemnum)
            {
               item = new StallItemInfo();
               item.decode(bytes);
               items.push(item);
               i++;
            }
            lognum = bytes.readInt();
            j = 0;
            while(j < lognum)
            {
               text = bytes.readUTF();
               logs.push(text);
               j++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onStallItemList(playerId,playerName,stallName,items,logs);
         }
      }
      
      private function handleStallAction_addLog(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var buyerName:String = null;
         var itemName:String = null;
         var point:int = 0;
         var cash:int = 0;
         try
         {
            buyerName = bytes.readUTF();
            itemName = bytes.readUTF();
            point = bytes.readInt();
            cash = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onStallTeadeLog(buyerName,itemName,point,cash);
         }
      }
      
      public function requestStallAddMoneyToStall(param1:Boolean, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(8);
         _loc4_.writeByte(param1 ? 1 : 0);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.STALL_ACTION,_loc4_);
      }
      
      public function requestStallAddPetToStall(param1:Number, param2:int, param3:int) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(5);
         _loc4_.writeDouble(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeInt(param3);
         sendPacket(SendOpCodes.STALL_ACTION,_loc4_);
      }
      
      private function handleStallAction_removeItem(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var playerId:int = 0;
         var uid:int = 0;
         try
         {
            playerId = bytes.readInt();
            uid = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null)
         {
            channelListener.onStallRemoveItem(playerId,uid);
         }
      }
      
      public function requestStallSearch(param1:int, param2:String, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeInt(1);
         _loc5_.writeInt(param1);
         _loc5_.writeUTF(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         sendPacket(SendOpCodes.STALL_ACTION,_loc5_);
      }
      
      public function requestStallOpen(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.STALL_ACTION,_loc2_);
      }
      
      public function requestStallRename(param1:int, param2:String) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(3);
         _loc3_.writeInt(param1);
         _loc3_.writeUTF(param2);
         sendPacket(SendOpCodes.STALL_ACTION,_loc3_);
      }
   }
}

