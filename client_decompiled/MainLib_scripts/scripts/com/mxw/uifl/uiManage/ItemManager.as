package com.mxw.uifl.uiManage
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.inventory.AddInventorySlotInfo;
   import com.mxw.data.inventory.ClearInventoryItemInfo;
   import com.mxw.data.inventory.DropInventoryItemInfo;
   import com.mxw.data.inventory.DropInventoryItemUpdateInfo;
   import com.mxw.data.inventory.MoveAndMergeInventoryItemInfo;
   import com.mxw.data.inventory.MoveAndMergeWithRestInventoryItemInfo;
   import com.mxw.data.inventory.MoveInventoryItemInfo;
   import com.mxw.data.inventory.UpdateInventorySlotInfo;
   import com.mxw.data.item.IItem;
   import com.mxw.game.world.handlers.DropItemHandler;
   import com.mxw.uifl.controls.char.ChangeNameWindow;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.kunChong.KunChongManager;
   import com.mxw.uifl.utils.TraceUtil;
   
   public class ItemManager
   {
      
      public function ItemManager()
      {
         super();
      }
      
      public static function getInstance() : ItemManager
      {
         return InstanceManager.createSingletonInstance(ItemManager);
      }
      
      public function dropInventoryItem(param1:DropInventoryItemInfo) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc2_:IItem = API.dataCenter.getItemBySlot(param1.src,0);
         if(_loc2_)
         {
            _loc3_ = API.ui.content;
            _loc4_ = _loc2_.itemId;
            _loc5_ = StringTool.getItemString(_loc4_);
            API.ui.content.noticePnl.addNotice(CN.replaceString(CN.PROM_ITEM_LOST,_loc2_.quantity,_loc5_));
            if(param1.src < 0)
            {
               if(_loc3_.charWindow)
               {
                  _loc3_.charWindow.clearEquipSlot(param1.src);
               }
               API.dataCenter.removeEquipedItem(_loc4_);
            }
            else
            {
               API.dataCenter.setItemCount(param1.src,0,0);
               API.ui.updateQuestItem(_loc4_);
               if(API.ui.content.itemFrame.parent)
               {
                  API.ui.content.itemFrame.clearSlot(param1.src);
               }
            }
            if(ItemType.isItemXiaoHao(_loc4_) || ItemType.isItemTeShuWuPin(_loc2_.itemId))
            {
               _loc6_ = int(API.dataCenter.getItemCountWithId(_loc4_,0));
               API.ui.content.menuPane.updateShortcutKeyDataCount(KeyDef.KEY_TYPE_CONSUME,_loc4_,_loc6_);
            }
            this.updateState();
            if(API.ui.content.treasureBoxWindow)
            {
               API.ui.content.treasureBoxWindow.updateItemCount(_loc2_.itemId);
            }
         }
      }
      
      public function clearInventoryItem(param1:ClearInventoryItemInfo) : void
      {
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc2_:IItem = API.dataCenter.getItemBySlot(param1.slotId,0);
         if(_loc2_)
         {
            _loc3_ = API.ui.content;
            _loc4_ = _loc2_.itemId;
            _loc5_ = StringTool.getItemString(_loc4_);
            API.ui.content.noticePnl.addNotice(CN.replaceString(CN.PROM_ITEM_LOST,_loc2_.quantity,_loc5_));
            if(param1.inventoryType == 1)
            {
               API.dataCenter.setItemCount(param1.slotId,0,0);
               API.ui.updateQuestItem(_loc4_);
               if(API.ui.content.itemFrame.parent)
               {
                  API.ui.content.itemFrame.clearSlot(param1.slotId);
               }
            }
            else if(param1.inventoryType == 0)
            {
               if(ItemType.isItemAHunJie(_loc4_))
               {
                  API.dataCenter.setItemCount(param1.slotId,ItemType.HunJie,0);
               }
               else
               {
                  API.dataCenter.setItemCount(param1.slotId,ItemType.EQUIPPED,0);
               }
               API.ui.updateQuestItem(_loc4_);
               if(_loc3_.charWindow.parent)
               {
                  if(param1.slotId == EquipmentPosition.HunJie)
                  {
                     _loc3_.charWindow.clearEquipSlotHunjie(param1.slotId);
                  }
                  else
                  {
                     _loc3_.charWindow.clearEquipSlot(param1.slotId);
                  }
               }
            }
            else if(param1.inventoryType == 2)
            {
               API.dataCenter.setItemCount(param1.slotId,ItemType.ShenQi,0);
               if(_loc3_.charWindow)
               {
                  _loc3_.charWindow.clearEquipSlotShenQi(param1.slotId);
               }
            }
            if(ItemType.isItemXiaoHao(_loc4_) || ItemType.isItemTeShuWuPin(_loc2_.itemId))
            {
               _loc6_ = int(API.dataCenter.getItemCountWithId(_loc4_,0));
               API.ui.content.menuPane.updateShortcutKeyDataCount(KeyDef.KEY_TYPE_CONSUME,_loc4_,_loc6_);
            }
            this.updateState();
            if(API.ui.content.treasureBoxWindow)
            {
               API.ui.content.treasureBoxWindow.updateItemCount(_loc2_.itemId);
            }
         }
      }
      
      public function moveAndMergeWithRestInventoryItem(param1:MoveAndMergeWithRestInventoryItemInfo) : void
      {
         var _loc2_:* = API.ui.content.itemFrame;
         API.dataCenter.setItemCount(param1.src,0,param1.srcQ);
         if(_loc2_.parent)
         {
            _loc2_.updateSlotData(param1.src,param1.srcQ);
         }
         API.dataCenter.setItemCount(param1.dst,0,param1.dstQ);
         if(_loc2_.parent)
         {
            _loc2_.updateSlotData(param1.dst,param1.dstQ);
         }
         EquipManager.getInstance().onItemDataChanged();
      }
      
      public function moveItem(param1:MoveInventoryItemInfo) : void
      {
         var _loc6_:Object = null;
         API.dataCenter.exchangeSlots(0,param1.scr,param1.dst);
         var _loc2_:IItem = API.dataCenter.getItemBySlot(param1.dst,0);
         var _loc3_:IItem = API.dataCenter.getItemBySlot(param1.scr,0);
         var _loc4_:ItemData = ItemFactory.IItem2ItemData(_loc2_);
         var _loc5_:ItemData = ItemFactory.IItem2ItemData(_loc3_);
         if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param1.scr)) && Boolean(API.dataCenter.isItemAt_ItemWidnow(param1.dst)))
         {
            this.moveItem_ItemWindow(_loc4_,_loc5_,param1);
         }
         else if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param1.scr)) && Boolean(API.dataCenter.isItemAt_CharWindow(param1.dst)))
         {
            this.moveItem_ItemWindowToCharWidow(_loc4_,_loc5_,param1);
         }
         else if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param1.dst)) && Boolean(API.dataCenter.isItemAt_CharWindow(param1.scr)))
         {
            this.moveItem_CharWidowToItemWindow(_loc4_,_loc5_,param1);
         }
         else if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param1.scr)) && Boolean(API.dataCenter.isItemAt_KunChongPanel(param1.dst)))
         {
            this.moveItem_ItemWindowToKunChongPanel(_loc4_,_loc5_,param1);
         }
         else if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param1.dst)) && Boolean(API.dataCenter.isItemAt_KunChongPanel(param1.scr)))
         {
            this.moveItem_KunChongPanelToItemWindow(_loc4_,_loc5_,param1);
         }
         if(param1.scr < 0 || param1.dst < 0)
         {
            API.dataCenter.updateTaoZhuangAddedAttribute();
            _loc6_ = API.dataCenter.getDataForCharacterInfoWindow();
            API.ui.setCharacterData(_loc6_);
         }
         this.updateState();
      }
      
      private function moveItem_CharWidowToItemWindow(param1:ItemData, param2:ItemData, param3:MoveInventoryItemInfo) : void
      {
         var _loc4_:* = API.ui.content.itemFrame;
         var _loc5_:* = API.ui.content.charWindow;
         if(param1)
         {
            if(_loc4_.parent)
            {
               _loc4_.setSingleData(param1);
            }
         }
         if(_loc5_)
         {
            if(param2)
            {
               _loc5_.setEquipSingleData(param2);
            }
            else
            {
               _loc5_.clearEquipSlot(param3.scr);
            }
         }
      }
      
      private function moveItem_KunChongPanelToItemWindow(param1:ItemData, param2:ItemData, param3:MoveInventoryItemInfo) : void
      {
         var _loc4_:* = API.ui.content.itemFrame;
         if(param1)
         {
            if(_loc4_.parent)
            {
               _loc4_.setSingleData(param1);
            }
         }
         if(param2)
         {
            KunChongManager.getInstance().onUpdateKunChong(param2);
         }
         else
         {
            KunChongManager.getInstance().onRemoveKunChong(param3.scr);
         }
      }
      
      public function moveItem_LingQi(param1:int, param2:int, param3:int = 0) : void
      {
         this.moveSpecialEquipItem(param1,param2,param3,API.dataCenter.lingQiItems,"setEquipLingQiData","clearLingQiEquipSlot");
      }
      
      public function moveItem_RenJu(param1:int, param2:int, param3:int = 0) : void
      {
         this.moveSpecialEquipItem(param1,param2,param3,API.dataCenter.renJuItems,"setEquipRenJuData","clearRenJuEquipSlot");
      }
      
      private function moveSpecialEquipItem(param1:int, param2:int, param3:int, param4:*, param5:String, param6:String) : void
      {
         var _loc10_:Object = null;
         this.exchangeSlots(param1,param2,param3,param4);
         var _loc7_:IItem = API.dataCenter.getItemBySlot(param2,0);
         var _loc8_:IItem = API.dataCenter.getItemBySlot(param1,0);
         var _loc9_:ItemData = ItemFactory.IItem2ItemData(_loc7_);
         var _loc11_:ItemData = ItemFactory.IItem2ItemData(_loc8_);
         var _loc12_:* = API.ui.content.itemFrame;
         var _loc13_:* = API.ui.content.charWindow;
         if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param1)) && Boolean(API.dataCenter.isItemAt_CharWindow(param2)))
         {
            if(Boolean(_loc9_) && _loc13_)
            {
               _loc13_[param5]([_loc9_]);
            }
            if(_loc11_)
            {
               if(_loc12_.parent)
               {
                  _loc12_.setSingleData(_loc11_);
               }
            }
            else if(_loc12_.parent)
            {
               _loc12_.clearSlot(param1);
            }
         }
         else if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param2)) && Boolean(API.dataCenter.isItemAt_CharWindow(param1)))
         {
            if(_loc9_)
            {
               if(_loc12_.parent)
               {
                  _loc12_.setSingleData(_loc9_);
               }
            }
            if(_loc13_)
            {
               if(_loc11_)
               {
                  _loc13_[param5]([_loc11_]);
               }
               else
               {
                  _loc13_[param6](param1);
               }
            }
         }
         if(param1 < 0 || param2 < 0)
         {
            API.dataCenter.updateTaoZhuangAddedAttribute();
            _loc10_ = API.dataCenter.getDataForCharacterInfoWindow();
            API.ui.setCharacterData(_loc10_);
         }
      }
      
      private function moveItem_ItemWindowToCharWidow(param1:ItemData, param2:ItemData, param3:MoveInventoryItemInfo) : void
      {
         var _loc4_:* = API.ui.content.itemFrame;
         var _loc5_:* = API.ui.content.charWindow;
         if(Boolean(param1) && _loc5_)
         {
            _loc5_.setEquipSingleData(param1);
         }
         if(param2)
         {
            if(_loc4_.parent)
            {
               _loc4_.setSingleData(param2);
            }
         }
         else if(_loc4_.parent)
         {
            _loc4_.clearSlot(param3.scr);
         }
      }
      
      private function moveItem_ItemWindowToKunChongPanel(param1:ItemData, param2:ItemData, param3:MoveInventoryItemInfo) : void
      {
         var _loc4_:* = API.ui.content.itemFrame;
         KunChongManager.getInstance().onUpdateKunChong(param1);
         if(param2)
         {
            if(_loc4_.parent)
            {
               _loc4_.setSingleData(param2);
            }
         }
         else if(_loc4_.parent)
         {
            _loc4_.clearSlot(param3.scr);
         }
      }
      
      private function updateState() : void
      {
         EquipManager.getInstance().onItemDataChanged();
         if(API.ui.content.guwanshouji)
         {
            API.ui.content.guwanshouji.infoPanel.updateItemCellCount();
         }
         if(API.ui.content.remitMapWindow)
         {
            API.ui.content.remitMapWindow.updateIconContainer();
         }
         if(API.ui.content.lingquShouyi)
         {
            API.ui.content.lingquShouyi.updateIconContainer();
         }
         if(API.ui.content.enlargeWindow)
         {
            API.ui.content.enlargeWindow.updateItemCount();
         }
         if(Boolean(API.ui.content.coypWindow) && Boolean(API.ui.content.coypWindow.fubenLingWindow))
         {
            API.ui.content.coypWindow.fubenLingWindow.updateItemCount();
         }
         TraceUtil.debugTrace(API.ui.content.charWindow.tishengPanel);
         if(Boolean(API.ui.content.charWindow) && Boolean(API.ui.content.charWindow.tishengPanel))
         {
            API.ui.content.charWindow.tishengPanel.updataItemCount();
         }
         if(API.ui.content.exchageShopWindow)
         {
            API.ui.content.exchageShopWindow.updateNeedMaterial();
         }
         ChangeNameWindow.refreshCardCount();
      }
      
      public function dropInventoryItemUpdate(param1:DropInventoryItemUpdateInfo) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc2_:IItem = API.dataCenter.getItemBySlot(param1.position,0);
         if(_loc2_)
         {
            _loc3_ = _loc2_.itemId;
            API.dataCenter.setItemCount(param1.position,0,param1.quantity);
            API.ui.updateQuestItem(_loc3_);
            API.ui.updateInventorySlot(0,param1.position,param1.quantity);
            if(ItemType.isItemXiaoHao(_loc3_) || ItemType.isItemTeShuWuPin(_loc2_.itemId))
            {
               _loc4_ = int(API.dataCenter.getItemCountWithId(_loc3_,0));
               API.ui.content.menuPane.updateShortcutKeyDataCount(KeyDef.KEY_TYPE_CONSUME,_loc3_,_loc4_);
            }
            this.updateState();
            if(API.ui.content.treasureBoxWindow)
            {
               API.ui.content.treasureBoxWindow.updateItemCount(_loc2_.itemId);
            }
         }
      }
      
      public function updateInventorySlot(param1:UpdateInventorySlotInfo) : void
      {
         var _loc4_:ItemData = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc2_:* = API.ui.content;
         var _loc3_:IItem = API.dataCenter.getItemBySlot(param1.slotId,0);
         if(param1.itemId != _loc3_.itemId)
         {
            _loc3_.itemId = param1.itemId;
            _loc4_ = ItemFactory.IItem2ItemData(_loc3_);
            if(API.ui.content.itemFrame.parent)
            {
               API.ui.content.itemFrame.setSingleData(_loc4_);
            }
         }
         if(_loc3_)
         {
            _loc5_ = _loc3_.itemId;
            _loc6_ = param1.quantity - API.dataCenter.getItemBySlot(param1.slotId,0).quantity;
            API.dataCenter.setItemCount(param1.slotId,0,param1.quantity);
            API.dataCenter.updateItenDataCanTrade(param1.slotId,param1.canTrade);
            if(param1.fromDrop != 2 && _loc6_ != 0)
            {
               _loc7_ = StringTool.getItemString(_loc5_,"name");
               if(_loc6_ > 0)
               {
                  API.ui.content.noticePnl.addNotice(CN.replaceString(CN.PROM_ITEM_GET,_loc6_,_loc7_));
               }
               else
               {
                  API.ui.content.noticePnl.addNotice(CN.replaceString(CN.PROM_ITEM_LOST,-_loc6_,_loc7_));
               }
            }
            API.ui.updateInventorySlot(0,param1.slotId,param1.quantity);
            API.ui.updateQuestItem(_loc5_);
            if(ItemType.isItemXiaoHao(_loc5_) || ItemType.isItemTeShuWuPin(_loc5_))
            {
               _loc8_ = int(API.dataCenter.getItemCountWithId(_loc5_,0));
               API.ui.content.menuPane.updateShortcutKeyDataCount(KeyDef.KEY_TYPE_CONSUME,_loc5_,_loc8_);
            }
            this.updateState();
            if(API.ui.content.treasureBoxWindow)
            {
               API.ui.content.treasureBoxWindow.updateItemCount(_loc5_);
            }
         }
      }
      
      private function exchangeSlots(param1:int, param2:int, param3:int = 0, param4:* = null) : void
      {
         var _loc5_:IItem = null;
         var _loc6_:IItem = null;
         if(param4 == null)
         {
            param4 = API.dataCenter.lingQiItems;
         }
         if(Boolean(API.dataCenter.isItemAt_CharWindow(param1)) && Boolean(API.dataCenter.isItemAt_ItemWidnow(param2)))
         {
            _loc5_ = API.dataCenter.getItemBySlot(param1,param3);
            _loc5_.position = param2;
            param4.splice(param4.indexOf(_loc5_),1);
            _loc6_ = API.dataCenter.getItemBySlot(param2,param3);
            if(_loc6_)
            {
               _loc6_.position = param1;
               API.dataCenter.commonItems.splice(API.dataCenter.commonItems.indexOf(_loc6_),1);
               param4.push(_loc6_);
            }
            API.dataCenter.commonItems.push(_loc5_);
         }
         else if(Boolean(API.dataCenter.isItemAt_ItemWidnow(param1)) && Boolean(API.dataCenter.isItemAt_CharWindow(param2)))
         {
            _loc5_ = API.dataCenter.getItemBySlot(param1,param3);
            _loc5_.position = param2;
            API.dataCenter.commonItems.splice(API.dataCenter.commonItems.indexOf(_loc5_),1);
            _loc6_ = API.dataCenter.getItemBySlot(param2,param3);
            if(_loc6_)
            {
               _loc6_.position = param1;
               param4.splice(param4.indexOf(_loc6_),1);
               API.dataCenter.commonItems.push(_loc6_);
            }
            param4.push(_loc5_);
         }
      }
      
      public function getInventoryFull(param1:int) : void
      {
         DropItemHandler.getInstance().getInventoryFull(param1);
         API.waiGuaHandler.onPackFull();
      }
      
      public function addInventorySlot(param1:AddInventorySlotInfo) : void
      {
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc2_:* = API.ui.content;
         switch(param1.inventoryType)
         {
            case 0:
               if(ItemType.isItemAHunJie(param1.item.itemId))
               {
                  API.dataCenter.setItemCount(param1.slotId,ItemType.HunJie,param1.item.quantity,param1.item);
                  break;
               }
               API.dataCenter.setItemCount(param1.slotId,ItemType.EQUIPPED,param1.item.quantity,param1.item);
               break;
            case 1:
               API.dataCenter.setItemCount(param1.slotId,0,param1.item.quantity,param1.item);
               break;
            case 2:
               API.dataCenter.setItemCount(param1.slotId,ItemType.ShenQi,param1.item.quantity,param1.item);
               break;
            case 3:
               API.dataCenter.setItemCount(param1.slotSrc,ItemType.LIngQi,param1.slotDst,param1.item);
               break;
            case 6:
               API.dataCenter.setItemCount(param1.slotSrc,ItemType.RenJu,param1.slotDst,param1.item);
         }
         var _loc3_:ItemData = ItemFactory.IItem2ItemData(param1.item);
         if(param1.inventoryType == 1)
         {
            if(Boolean(_loc2_.itemFrame) && Boolean(_loc2_.itemFrame.parent))
            {
               _loc2_.itemFrame.setSingleData(_loc3_);
            }
            if(ItemType.isItemJiNengShuPlayer(_loc3_.id))
            {
               API.dataCenter.setSkillStudyState(_loc3_.id);
               if(_loc2_.skillWindow)
               {
                  _loc2_.skillWindow.setStudyState(_loc3_.id);
               }
            }
         }
         else if(param1.inventoryType == 0)
         {
            if(Boolean(_loc2_.charWindow) && Boolean(_loc2_.charWindow.parent))
            {
               if(ItemType.isItemAHunJie(_loc3_.id))
               {
                  _loc2_.charWindow.setEquipSingleHunjieData(_loc3_);
               }
               else
               {
                  _loc2_.charWindow.setEquipSingleData(_loc3_);
               }
            }
         }
         else if(param1.inventoryType == 2)
         {
            if(Boolean(_loc2_.charWindow) && Boolean(_loc2_.charWindow.parent))
            {
               _loc2_.charWindow.setEquipSingleShenQiData(_loc3_);
            }
         }
         API.ui.updateQuestItem(param1.item.itemId);
         if(param1.slotId > 0 && param1.fromDrop != 2)
         {
            _loc5_ = StringTool.getItemString(param1.item.itemId,"name");
            API.ui.content.noticePnl.addNotice(CN.replaceString(CN.PROM_ITEM_GET,param1.item.quantity,_loc5_));
         }
         var _loc4_:IItem = API.dataCenter.getItemBySlot(param1.slotId,0);
         if(Boolean(_loc4_) && (ItemType.isItemXiaoHao(_loc4_.itemId) || ItemType.isItemTeShuWuPin(_loc4_.itemId)))
         {
            _loc6_ = _loc4_.itemId;
            _loc7_ = int(API.dataCenter.getItemCountWithId(_loc6_,0));
            _loc2_.menuPane.updateShortcutKeyDataCount(KeyDef.KEY_TYPE_CONSUME,_loc6_,_loc7_);
         }
         this.updateState();
         if(API.ui.content.treasureBoxWindow)
         {
            API.ui.content.treasureBoxWindow.updateItemCount(_loc3_.id);
         }
      }
      
      public function moveAndMergeInventoryItem(param1:MoveAndMergeInventoryItemInfo) : void
      {
         var _loc2_:* = API.ui.content.itemFrame;
         if(param1.src >= 0)
         {
            if(_loc2_.parent)
            {
               _loc2_.clearSlot(param1.src);
            }
         }
         API.dataCenter.setItemCount(param1.src,0,0);
         if(_loc2_.parent)
         {
            _loc2_.updateSlotData(param1.dst,param1.total);
         }
         API.dataCenter.setItemCount(param1.dst,0,param1.total);
         this.updateState();
      }
      
      private function moveItem_ItemWindow(param1:ItemData, param2:ItemData, param3:MoveInventoryItemInfo) : void
      {
         var _loc4_:* = API.ui.content.itemFrame;
         if(!_loc4_.parent)
         {
            return;
         }
         if(param1)
         {
            _loc4_.setSingleData(param1);
         }
         if(param2)
         {
            _loc4_.setSingleData(param2);
         }
         else
         {
            _loc4_.clearSlot(param3.scr);
         }
      }
   }
}

