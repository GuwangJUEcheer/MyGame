package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.ItemPair;
   import com.mxw.data.spirit.CocoSpirit;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class SpiritProcessor extends AbstractProcessor
   {
      
      public function SpiritProcessor()
      {
         super();
      }
      
      public function requestSpirit_lightSpecial(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(1);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc2_);
      }
      
      public function requestSpirit_bagExtend(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(7);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc2_);
      }
      
      private function handlePanelItems(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var itemList:Array = null;
         var i:int = 0;
         var itemid:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cnt = bytes.readInt();
            itemList = new Array();
            i = 0;
            while(i < cnt)
            {
               itemid = bytes.readInt();
               itemList.push(itemid);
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
            channelListener.onSpirit_panelItems(itemList);
         }
      }
      
      public function requestSpirit_pickUpAll() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(4);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc1_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.SPIRIT_ACTION,this.handleSpiritAction)];
      }
      
      private function handleUpdateInventoryLimit(param1:ByteArray) : void
      {
         var bagLimit:int = 0;
         var equipedLimit:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            bagLimit = bytes.readInt();
            equipedLimit = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpirit_updateInventoryLimit(bagLimit,equipedLimit);
         }
      }
      
      private function handelUpdateInventory(param1:ByteArray) : void
      {
         var isBag:Boolean = false;
         var cnt:int = 0;
         var inventory:Array = null;
         var i:int = 0;
         var item:CocoSpirit = null;
         var bytes:ByteArray = param1;
         try
         {
            isBag = bytes.readBoolean();
            cnt = bytes.readInt();
            inventory = new Array();
            i = 0;
            while(i < cnt)
            {
               item = new CocoSpirit();
               item.decode(bytes);
               inventory.push(item);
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
            channelListener.onSpirit_updateSpiritInventory(isBag,inventory);
         }
      }
      
      public function requestSpirit_pickUpOne(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc2_);
      }
      
      private function handleMoveSpiritItem(param1:ByteArray) : void
      {
         var slotFrom:int = 0;
         var slotTo:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            slotFrom = bytes.readInt();
            slotTo = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpirit_moveSpiritItem(slotFrom,slotTo);
         }
      }
      
      private function handleUpdateSpiritItem(param1:ByteArray) : void
      {
         var item:CocoSpirit = null;
         var bytes:ByteArray = param1;
         try
         {
            item = new CocoSpirit();
            item.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpirit_updateSpiritItem(item);
         }
      }
      
      private function handleSpiritAction(param1:ByteArray) : void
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
               this.handleNpcStatus(bytes);
               break;
            case 1:
               this.handlePanelItems(bytes);
               break;
            case 2:
               this.handleAddSpiritItem(bytes);
               break;
            case 3:
               this.handleRemoveSpiritItem(bytes);
               break;
            case 4:
               this.handleUpdateSpiritItem(bytes);
               break;
            case 5:
               this.handleMoveSpiritItem(bytes);
               break;
            case 6:
               this.handleUpdateInventoryLimit(bytes);
               break;
            case 7:
               this.handelUpdateInventory(bytes);
               break;
            case 8:
               this.handlePickedList(bytes);
         }
      }
      
      public function requestSpirit_sellAll() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(6);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc1_);
      }
      
      public function requestSpirit_bagMergeAll() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(8);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc1_);
      }
      
      public function requestSpirit_learnAll() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(11);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc1_);
      }
      
      public function requestSpirit_oneEatOne(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(9);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc3_);
      }
      
      public function requestSpirit_move(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(10);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc3_);
      }
      
      public function requestSpirit_gainFromNpc(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(2);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc2_);
      }
      
      private function handleNpcStatus(param1:ByteArray) : void
      {
         var cnt:int = 0;
         var statusList:Array = null;
         var i:int = 0;
         var freeCnt:int = 0;
         var yuanbaoEnable:Boolean = false;
         var yuanbaoCnt:int = 0;
         var stat:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            cnt = bytes.readInt();
            statusList = new Array();
            i = 0;
            while(i < cnt)
            {
               stat = bytes.readInt();
               statusList.push(stat);
               i++;
            }
            freeCnt = bytes.readInt();
            yuanbaoEnable = bytes.readBoolean();
            yuanbaoCnt = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpirit_npcStatus(statusList,freeCnt,yuanbaoEnable,yuanbaoCnt);
         }
      }
      
      public function requestSpirit_openPanel() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeByte(0);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc1_);
      }
      
      public function requestSpirit_sellOne(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(5);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.SPIRIT_ACTION,_loc2_);
      }
      
      private function handleAddSpiritItem(param1:ByteArray) : void
      {
         var item:CocoSpirit = null;
         var bytes:ByteArray = param1;
         try
         {
            item = new CocoSpirit();
            item.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpirit_addSpiritItem(item);
         }
      }
      
      private function handlePickedList(param1:ByteArray) : void
      {
         var list:Array = null;
         var cnt:int = 0;
         var i:int = 0;
         var spiritId:int = 0;
         var spiritPos:int = 0;
         var p:ItemPair = null;
         var bytes:ByteArray = param1;
         try
         {
            list = new Array();
            cnt = bytes.readInt();
            i = 0;
            while(i < cnt)
            {
               spiritId = bytes.readInt();
               spiritPos = bytes.readInt();
               p = new ItemPair();
               p.itemid = spiritId;
               p.pos = spiritPos;
               list.push(p);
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
            channelListener.onSpirit_pickedList(list);
         }
      }
      
      private function handleRemoveSpiritItem(param1:ByteArray) : void
      {
         var slot:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            slot = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onSpirit_removeSpiritItem(slot);
         }
      }
   }
}

