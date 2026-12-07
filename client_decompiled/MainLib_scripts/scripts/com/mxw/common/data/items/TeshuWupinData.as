package com.mxw.common.data.items
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   
   public class TeshuWupinData extends ItemData
   {
      
      private var taskSite:String = "";
      
      public function TeshuWupinData(param1:int)
      {
         super(param1);
      }
      
      override protected function initVars() : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc1_:String = CN.replaceString(LangUtil.get("CONSUMEDATA_SHIYONGDENGJI"),reqLevel);
         if(ItemType.isTeshuItemRenwujuanzhou(id) || ItemType.isTeshuBossjuanzhou(id))
         {
            _loc2_ = StringTool.getRenwuJuanzhouMapId(id);
            _loc3_ = StringTool.getMapString(_loc2_);
            this.taskSite = CN.replaceString(LangUtil.get("TESHUWUPIN_TASKSITE"),_loc3_);
         }
         if(Boolean(API.dataCenter.stats) && reqLevel > API.dataCenter.stats.level)
         {
            _loc1_ = "<font color=\"#ff0000\">" + _loc1_ + "</font>";
            this.taskSite = "<font color=\"#ff0000\">" + this.taskSite + "</font>";
         }
         else
         {
            this.taskSite = "<font color=\"#00ff00\">" + this.taskSite + "</font>";
         }
         baseInfo = _loc1_ + "<br/>" + this.taskSite + "　<br/>　<br/> ";
         price = parseInt(ObjectAccessor.getFromObject(wzItem,["price"]));
      }
      
      override protected function initObjects() : void
      {
         super.initObjects();
         wzItem = ObjectAccessor.getFromObject(wzBigObject,["info"]);
         initReqs();
         this.initVars();
      }
   }
}

