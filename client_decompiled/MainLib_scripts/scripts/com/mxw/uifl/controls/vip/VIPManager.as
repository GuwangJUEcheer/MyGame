package com.mxw.uifl.controls.vip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   
   public class VIPManager
   {
      
      public static const GUI_BING_LEVEL:int = 6;
      
      public static const CANG_KU_LEVEL:int = 1;
      
      public static const GUAJI_AUTO_SELL_EQUIP_LEVEL:int = 5;
      
      public var vipLevel:int;
      
      public var totalYuanBao:int;
      
      public function VIPManager()
      {
         super();
      }
      
      public static function getInstance() : VIPManager
      {
         return InstanceManager.createSingletonInstance(VIPManager);
      }
      
      public function getVipInfo(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Vip,"info");
         return ObjectAccessor.getFromObject(_loc2_,["config",param1 + ""]);
      }
      
      public function onYuanBaoTotalChanged(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         this.totalYuanBao = param1.charge;
         this.vipLevel = param1.vipLevel;
         API.ui.content.itemFrame.updateDisplayList();
         API.ui.content.charactorInfoPane.setVipLevel(this.vipLevel);
         if(this.vipWindow)
         {
            this.vipWindow.updateView();
         }
      }
      
      public function get vipWindow() : VIPWindow
      {
         return API.ui.content.windowMap[UIConfig.VIP_WINDOW];
      }
   }
}

