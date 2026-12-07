package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.inventory.MoveAndMergeInventoryItemInfo;
   import com.mxw.data.item.IItem;
   import com.mxw.data.item.ItemCodec;
   import com.mxw.data.item.ItemList;
   import com.mxw.data.utils.DataUtil;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public class WarBagProcessor extends AbstractProcessor
   {
      
      public function WarBagProcessor()
      {
         super();
      }
      
      private function action_removeItem(param1:ByteArray) : void
      {
         var pos:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            pos = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarBag_removeItem(pos);
         }
      }
      
      public function requestWarBag_moveInWar(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(2);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.WAR_BAG_ACTION,_loc3_);
      }
      
      private function action_updateItem(param1:ByteArray) : void
      {
         var pos:int = 0;
         var itemC:ItemCodec = null;
         var item:IItem = null;
         var bytes:ByteArray = param1;
         try
         {
            pos = bytes.readInt();
            itemC = new ItemCodec();
            itemC.decode(bytes);
            item = itemC.value;
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarBag_updateItem(pos,item);
         }
      }
      
      public function requestWarBag_removeItem(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeByte(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.WAR_BAG_ACTION,_loc2_);
      }
      
      private function action_updateInventory(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var items:ItemList = new ItemList();
         try
         {
            items.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarBag_updateInventory(items);
         }
      }
      
      private function action_addItem(param1:ByteArray) : void
      {
         var pos:int = 0;
         var itemC:ItemCodec = null;
         var item:IItem = null;
         var bytes:ByteArray = param1;
         try
         {
            pos = bytes.readInt();
            itemC = new ItemCodec();
            itemC.decode(bytes);
            item = itemC.value;
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarBag_addItem(pos,item);
         }
      }
      
      public function requestWarBag_warToCommon(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(1);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.WAR_BAG_ACTION,_loc3_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.WAR_BAG_ACTION,this.handleWarBagAction)];
      }
      
      public function requestWarBag_useItem(param1:int, param2:int, param3:Object = null, param4:Boolean = false) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeByte(3);
         _loc5_.writeShort(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeByte(param4 ? 1 : 0);
         DataUtil.writeObjectAsBuffer(_loc5_,param3);
         sendPacket(SendOpCodes.WAR_BAG_ACTION,_loc5_);
      }
      
      public function requestWarBag_commonToWar(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeByte(0);
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.WAR_BAG_ACTION,_loc3_);
      }
      
      private function action_moveItem(param1:ByteArray) : void
      {
         var from:int = 0;
         var to:int = 0;
         var bytes:ByteArray = param1;
         try
         {
            from = bytes.readInt();
            to = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarBag_moveItem(from,to);
         }
      }
      
      private function action_mergeItems(param1:ByteArray) : void
      {
         var moveAndMergeInventoryItemInfo:MoveAndMergeInventoryItemInfo = null;
         var bytes:ByteArray = param1;
         try
         {
            moveAndMergeInventoryItemInfo = new MoveAndMergeInventoryItemInfo();
            moveAndMergeInventoryItemInfo.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onWarBag_moveAndMergeItem(moveAndMergeInventoryItemInfo);
         }
      }
      
      private function handleWarBagAction(param1:ByteArray) : void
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
               this.action_updateInventory(bytes);
               break;
            case 1:
               this.action_addItem(bytes);
               break;
            case 2:
               this.action_updateItem(bytes);
               break;
            case 3:
               this.action_removeItem(bytes);
               break;
            case 4:
               this.action_mergeItems(bytes);
               break;
            case 5:
               this.action_moveItem(bytes);
         }
      }
   }
}

