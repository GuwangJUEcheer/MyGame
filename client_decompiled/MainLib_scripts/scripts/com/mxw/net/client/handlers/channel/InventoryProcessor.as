package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.inventory.AddInventorySlotInfo;
   import com.mxw.data.inventory.ClearInventoryItemInfo;
   import com.mxw.data.inventory.DropInventoryItemInfo;
   import com.mxw.data.inventory.DropInventoryItemUpdateInfo;
   import com.mxw.data.inventory.MoveAndMergeInventoryItemInfo;
   import com.mxw.data.inventory.MoveAndMergeWithRestInventoryItemInfo;
   import com.mxw.data.inventory.MoveInventoryItemInfo;
   import com.mxw.data.inventory.PeiDaiOrXieXiaLingQiInfo;
   import com.mxw.data.inventory.ScrolledItemInfo;
   import com.mxw.data.inventory.UpdateEquipSlotInfo;
   import com.mxw.data.inventory.UpdateInventorySlotInfo;
   import com.mxw.net.client.PacketCreator;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.SendOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public final class InventoryProcessor extends AbstractProcessor
   {
      
      private var logger_:ILogger = Log.getLogger("InventoryProcessor");
      
      public function InventoryProcessor()
      {
         super();
      }
      
      protected function requestItemMoveInternal(param1:int, param2:int, param3:int, param4:int) : void
      {
         this.logger_.debug("item move: type={1},src={2},dst={3},quantity={4}",param1,param2,param3,param4);
         var _loc5_:ByteArray = PacketCreator.getItemMoveRequestPacket(param1,param2,param3,param4);
         sendPacket(SendOpCodes.ITEM_MOVE,_loc5_);
      }
      
      public function requestDropItem(param1:int, param2:int, param3:int) : void
      {
         this.requestItemMoveInternal(param1,param2,0,param3);
      }
      
      public function requestUseItem(param1:int, param2:int, param3:Object = null, param4:Boolean = false) : void
      {
         this.logger_.debug("use item: slot={0},itemId={1}",param1,param2);
         var _loc5_:ByteArray = PacketCreator.getUseItemRequestPacket(param1,param2,param3,param4);
         sendPacket(SendOpCodes.USE_ITEM,_loc5_);
      }
      
      public function requestMoveItem(param1:int, param2:int, param3:int) : void
      {
         this.requestItemMoveInternal(param1,param2,param3,0);
      }
      
      public function requestEquipItem(param1:int, param2:int, param3:Boolean = false) : void
      {
         this.requestItemMoveInternal(0,param1,param2 - (param3 ? 100 : 0),0);
      }
      
      public function requestItemPickup(param1:int) : void
      {
         this.logger_.debug("item pickup: oid={01}",param1);
         var _loc2_:ByteArray = PacketCreator.getItemPickupRequestPacket(param1);
         sendPacket(SendOpCodes.ITEM_PICKUP,_loc2_);
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.MODIFY_INVENTORY_ITEM,this.handleModifyInventoryItemPacket)];
      }
      
      public function requestUnequipItem(param1:int, param2:int) : void
      {
         this.requestItemMoveInternal(0,param1,param2,0);
      }
      
      protected function handleModifyInventoryItemPacket(param1:ByteArray) : void
      {
         var addInventorySlotInfo:AddInventorySlotInfo = null;
         var updateInventorySlotInfo:UpdateInventorySlotInfo = null;
         var moveInventoryItemInfo:MoveInventoryItemInfo = null;
         var moveAndMergeInventoryItemInfo:MoveAndMergeInventoryItemInfo = null;
         var moveAndMergeWithRestInventoryItemInfo:MoveAndMergeWithRestInventoryItemInfo = null;
         var clearInventoryItemInfo:ClearInventoryItemInfo = null;
         var scrolledItemInfo:ScrolledItemInfo = null;
         var dropInventoryItemInfo:DropInventoryItemInfo = null;
         var dropInventoryItemUpdateInfo:DropInventoryItemUpdateInfo = null;
         var itemOid:int = 0;
         var updateEquipSlotInfo:UpdateEquipSlotInfo = null;
         var addLingQiInfo:PeiDaiOrXieXiaLingQiInfo = null;
         var bytes:ByteArray = param1;
         var flag:int = bytes.readByte();
         var callback:Function = null;
         var params:Array = [];
         try
         {
            switch(flag)
            {
               case 0:
                  addInventorySlotInfo = new AddInventorySlotInfo();
                  addInventorySlotInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onAddInventorySlot;
                     params.push(addInventorySlotInfo);
                  }
                  break;
               case 1:
                  updateInventorySlotInfo = new UpdateInventorySlotInfo();
                  updateInventorySlotInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onUpdateInventorySlot;
                     params.push(updateInventorySlotInfo);
                  }
                  break;
               case 2:
                  moveInventoryItemInfo = new MoveInventoryItemInfo();
                  moveInventoryItemInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onMoveInventoryItem;
                     params.push(moveInventoryItemInfo);
                  }
                  break;
               case 3:
                  moveAndMergeInventoryItemInfo = new MoveAndMergeInventoryItemInfo();
                  moveAndMergeInventoryItemInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onMoveAndMergeInventoryItem;
                     params.push(moveAndMergeInventoryItemInfo);
                  }
                  break;
               case 4:
                  moveAndMergeWithRestInventoryItemInfo = new MoveAndMergeWithRestInventoryItemInfo();
                  moveAndMergeWithRestInventoryItemInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onMoveAndMergeWithRestInventoryItem;
                     params.push(moveAndMergeWithRestInventoryItemInfo);
                  }
                  break;
               case 5:
                  clearInventoryItemInfo = new ClearInventoryItemInfo();
                  clearInventoryItemInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onClearInventoryItem;
                     params.push(clearInventoryItemInfo);
                  }
                  break;
               case 6:
                  scrolledItemInfo = new ScrolledItemInfo();
                  scrolledItemInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onScrolledItem;
                     params.push(scrolledItemInfo);
                  }
                  break;
               case 7:
                  dropInventoryItemInfo = new DropInventoryItemInfo();
                  dropInventoryItemInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onDropInventoryItem;
                     params.push(dropInventoryItemInfo);
                  }
                  break;
               case 8:
                  dropInventoryItemUpdateInfo = new DropInventoryItemUpdateInfo();
                  dropInventoryItemUpdateInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onDropInventoryItemUpdate;
                     params.push(dropInventoryItemUpdateInfo);
                  }
                  break;
               case 9:
                  itemOid = bytes.readInt();
                  if(channelListener)
                  {
                     callback = channelListener.onGetInventoryFull;
                     params.push(itemOid);
                  }
                  break;
               case 10:
                  break;
               case 11:
                  updateEquipSlotInfo = new UpdateEquipSlotInfo();
                  updateEquipSlotInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onUpdateEquipSlot;
                     params.push(updateEquipSlotInfo);
                  }
                  break;
               case 12:
                  addLingQiInfo = new PeiDaiOrXieXiaLingQiInfo();
                  addLingQiInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onAddInventorySlot;
                     params.push(addLingQiInfo);
                  }
                  break;
               case 13:
                  addLingQiInfo = new PeiDaiOrXieXiaLingQiInfo();
                  addLingQiInfo.decode(bytes);
                  if(channelListener)
                  {
                     callback = channelListener.onAddInventorySlot;
                     params.push(addLingQiInfo);
                  }
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener != null && callback != null)
         {
            callback.apply(channelListener,params);
         }
      }
   }
}

