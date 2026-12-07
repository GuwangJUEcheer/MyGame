package com.mxw.uifl.controls.kunChong
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.ItemList;
   
   public class KunChongManager
   {
      
      public static const LIMIT_LEVEL:int = 40;
      
      public var kunChongItems:Array;
      
      public function KunChongManager()
      {
         super();
      }
      
      public static function getInstance() : KunChongManager
      {
         return InstanceManager.createSingletonInstance(KunChongManager);
      }
      
      public function onRecieveKunChongList(param1:ItemList) : void
      {
         if(param1)
         {
            API.dataCenter.kunChongItems = param1;
            this.kunChongItems = ItemFactory.createInitEqpedItems(param1);
            if(Boolean(this.kunChongPanel) && this.kunChongPanel.visible)
            {
               this.kunChongPanel.updateView(this.kunChongItems);
            }
         }
      }
      
      public function showStrengthView(param1:*) : void
      {
         var _loc2_:KunChongStrengthWindow = API.ui.content.windowMap[UIConfig.KUNCHONG_STRENGTH_WINDOW];
         if(_loc2_)
         {
            API.ui.content.deleteTwoWindow(UIConfig.KUNCHONG_STRENGTH_WINDOW,UIConfig.ITEM_WINDOW2_F);
         }
         else
         {
            API.ui.content.centerTwoWindow(UIConfig.KUNCHONG_STRENGTH_WINDOW,UIConfig.ITEM_WINDOW2_F);
            _loc2_ = API.ui.content.windowMap[UIConfig.KUNCHONG_STRENGTH_WINDOW];
            _loc2_.init(0,param1);
         }
      }
      
      public function get kunChongPanel() : KunChongPanel
      {
         if(API.ui.content.charWindow)
         {
            return API.ui.content.charWindow.kunChongPanel;
         }
         return null;
      }
      
      public function onUpdateKunChong(param1:ItemData) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1)
         {
            if(!this.kunChongItems)
            {
               this.kunChongItems = new Array();
            }
            _loc2_ = int(this.kunChongItems.length);
            while(_loc3_ < _loc2_)
            {
               if(EqpData(this.kunChongItems[_loc3_]).position == param1.position)
               {
                  this.kunChongItems.splice(_loc3_,1,param1);
                  break;
               }
               _loc3_++;
            }
            if(_loc3_ == _loc2_)
            {
               this.kunChongItems.push(param1);
            }
            if(Boolean(this.kunChongPanel) && this.kunChongPanel.visible)
            {
               this.kunChongPanel.onUpdateKunChong(param1);
            }
         }
      }
      
      public function onRemoveKunChong(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc2_:int = this.kunChongItems ? int(this.kunChongItems.length) : 0;
         while(_loc3_ < _loc2_)
         {
            if(EqpData(this.kunChongItems[_loc3_]).position == param1)
            {
               this.kunChongItems.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         if(Boolean(this.kunChongPanel) && this.kunChongPanel.visible)
         {
            this.kunChongPanel.onRemoveKunChong(param1);
         }
      }
      
      public function onKunChongStrength(param1:int, param2:int) : void
      {
         var _loc3_:KunChongStrengthWindow = API.ui.content.windowMap[UIConfig.KUNCHONG_STRENGTH_WINDOW];
         if(_loc3_)
         {
            _loc3_.onStengthResult(param1,param2);
         }
      }
   }
}

