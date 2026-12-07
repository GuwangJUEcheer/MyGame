package com.mxw.uifl.controls.equip
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.uifl.utils.TraceUtil;
   
   public class EquipJinJieManager
   {
      
      public static const JIESHU:int = 6;
      
      public var jieXian:int;
      
      public var currPercent:int;
      
      public var needItemId_1:int;
      
      public var needItemId_2:int;
      
      public var upPercent_1:int;
      
      public var upPercent_2:int;
      
      public function EquipJinJieManager()
      {
         super();
      }
      
      public static function getInstance() : EquipJinJieManager
      {
         return InstanceManager.createSingletonInstance(EquipJinJieManager);
      }
      
      public function get jinJieWindow() : EquipJinJieWindow
      {
         if(API.ui.content.kuaiSuShengJieWindow)
         {
            return API.ui.content.kuaiSuShengJieWindow;
         }
         return null;
      }
      
      public function shengJie120(param1:ItemData) : void
      {
         if(param1)
         {
            this.currPercent = param1.stageup120Persent;
            this.updateInfo();
         }
      }
      
      private function updateInfo() : void
      {
         if(this.jinJieWindow)
         {
            this.jinJieWindow.updateView();
         }
      }
      
      public function loadNeedEtc() : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         if(_loc1_)
         {
            _loc2_ = ObjectAccessor.getFromObject(_loc1_,["stageup120"]);
            for each(_loc3_ in _loc2_)
            {
               TraceUtil.debugTrace(_loc3_.needItem);
               this.needItemId_1 = _loc3_.needItem.itemId;
               this.upPercent_1 = _loc3_.needItem.upPercent;
               this.jieXian = _loc3_.thresholdForUseAlternative;
               this.needItemId_2 = _loc3_.needItemAlternative.itemId;
               this.upPercent_2 = _loc3_.needItemAlternative.upPercent;
            }
         }
         this.updateInfo();
      }
   }
}

