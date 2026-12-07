package com.mxw.uifl.controls.mystery
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.shop.SecretShopInfo;
   import com.mxw.uifl.base.controls.MDialog;
   
   public class MysteryManager
   {
      
      public var shopInfo:SecretShopInfo;
      
      private var _refYuanBao:int = 50;
      
      public var showSureRefWindow:Boolean = true;
      
      public function MysteryManager()
      {
         super();
      }
      
      public static function getInstance() : MysteryManager
      {
         return InstanceManager.createSingletonInstance(MysteryManager);
      }
      
      public function receiveRefItem(param1:SecretShopInfo) : void
      {
         if(param1 == null)
         {
            return;
         }
         this.shopInfo = param1;
         var _loc2_:MysteryWindow = API.ui.content.windowMap[UIConfig.MYSTERY_WINDOW];
         if(_loc2_)
         {
            _loc2_.updateview(param1.items,param1.remainSecs);
         }
         else
         {
            API.ui.content.centerTwoWindow(UIConfig.MYSTERY_WINDOW,UIConfig.ITEM_WINDOW2_F);
         }
      }
      
      public function refItem() : void
      {
         var _loc1_:String = null;
         if(this.showSureRefWindow)
         {
            _loc1_ = CN.replaceString(LangUtil.get("MYSTERY_REF_ITEM_TIP"),this._refYuanBao);
            MDialog.showCheckBoxDialog(_loc1_,false,this.sureRefItem,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
         }
         else
         {
            this.sureRefItem(true);
         }
      }
      
      public function requestBuyItem(param1:int) : void
      {
         API.client.requestSecretShopBuy(param1);
      }
      
      public function requestOpenMystery() : void
      {
         API.client.requestSecretShopOpen();
      }
      
      private function sureRefItem(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         this.showSureRefWindow = !param1;
         this.requestRefItem();
      }
      
      public function requestRefItem() : void
      {
         API.client.requestSecretShopRefresh();
      }
   }
}

