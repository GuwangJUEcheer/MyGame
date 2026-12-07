package com.mxw.uifl.controls.famillyshop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.UIConfig;
   
   public class FamillyShopManager
   {
      
      public function FamillyShopManager()
      {
         super();
      }
      
      public static function getInstance() : FamillyShopManager
      {
         return InstanceManager.createSingletonInstance(FamillyShopManager);
      }
      
      public function setItems(param1:Object) : void
      {
         var _loc2_:Array = null;
         var _loc3_:FamillyShopWindow = null;
         if(param1)
         {
            _loc2_ = new Array();
            _loc2_ = param1 as Array;
            _loc3_ = API.ui.content.windowMap[UIConfig.FAMILLY_SHOP_WINDOW];
            if(_loc3_)
            {
               _loc3_.setData(_loc2_);
            }
         }
      }
      
      public function openFamillyShopWindow() : void
      {
         var _loc1_:FamillyShopWindow = API.ui.content.windowMap[UIConfig.FAMILLY_SHOP_WINDOW];
         if(_loc1_)
         {
            API.ui.content.setDOShow(UIConfig.FAMILLY_SHOP_WINDOW,false);
         }
         else
         {
            API.ui.content.setDOShow(UIConfig.FAMILLY_SHOP_WINDOW,true);
         }
         API.client.requestBanghuiShopData();
      }
      
      public function onBuy(param1:int) : void
      {
         API.client.requestBuyBanghuiShopItem(param1);
      }
   }
}

