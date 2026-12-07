package com.mxw.common.data.items
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.EquipItemType;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.ShenQi;
   
   public class ShenqiData extends ItemData
   {
      
      public static const SHENQI_NAMES:Array = ["剑","镜"];
      
      public var level:int;
      
      public var incSPEED:int;
      
      public var locked:int;
      
      public var incJUMP:int;
      
      public var equipType:int;
      
      public var incMMP:int;
      
      public var strengthInfo:Array;
      
      public var inlayList:Array;
      
      public var baseAttrList:Array;
      
      public var aptitude:int = 0;
      
      public var endure:int;
      
      public var requestJob:String;
      
      public var baseAttrValue:int;
      
      public var strengthValue:int;
      
      public var maxEndure:int;
      
      public var bornAttrValue:int;
      
      public var incINT:int;
      
      public var baseAttrType:int;
      
      public var help:String;
      
      public var strengthLevel:int;
      
      public var incLUK:int;
      
      public var equipTypeStr:String;
      
      protected var wzEtc:Object;
      
      public var incPAD:int;
      
      public var equipmentPosition:int;
      
      public var starLevel:int;
      
      public var incDEX:int;
      
      public var plusAttrList:Array;
      
      public var nextId:int;
      
      public var incSTR:int;
      
      public var incMHP:int;
      
      public var stage:int;
      
      public function ShenqiData(param1:int)
      {
         super(param1);
      }
      
      private function setBaseInfo() : void
      {
         var _loc1_:int = EquipmentPosition.getItemEquipPosition(id);
         var _loc2_:String = ItemFactory.createSingleItem(id).name;
         var _loc3_:String = CN.replaceString(LangUtil.get("HUNJIE_DATA_PEIDAI_PUWEI"),_loc2_);
         var _loc4_:String = CN.replaceString(LangUtil.get("HUNJIE_DATA_EQP_JIESHU"),this.stage);
         var _loc5_:String = "<br/>" + CN.replaceString(LangUtil.get("CONSUMEDATA_SHIYONGDENGJI"),reqLevel);
         this.requestJob = this.getJobDescById(0);
         baseInfo = _loc3_ + _loc4_ + _loc5_ + "<br/>" + this.requestJob;
      }
      
      public function updateChangeData(param1:ShenQi) : void
      {
         if(param1)
         {
            this.baseAttrList = param1.baseAttrList;
            this.plusAttrList = param1.plusAttrList;
            this.setBaseInfo();
         }
      }
      
      protected function setEqpCategory() : void
      {
         this.equipType = EquipItemType.getTypeFromId(id);
         this.equipTypeStr = EquipItemType.getTypeNameFromId(id);
      }
      
      protected function getJobDescById(param1:int) : String
      {
         var _loc2_:String = CN.ITEM_FIT_JOB;
         if(param1 != 0)
         {
            _loc2_ += JobTool.getJobName(param1);
         }
         else
         {
            _loc2_ += CN.ITEM_ANY_JOB_OK;
         }
         if(isFitMe(ItemData.FIT_JOB))
         {
            return _loc2_;
         }
         return "<font color=\'#ff0000\'>" + _loc2_ + "</font>";
      }
      
      protected function setRequires() : void
      {
         this.incPAD = ObjectAccessor.getFromObject(wzItem,["info","incPAD"]);
         this.incSTR = ObjectAccessor.getFromObject(wzItem,["info","incSTR"]);
         this.incDEX = ObjectAccessor.getFromObject(wzItem,["info","incDEX"]);
         this.incINT = ObjectAccessor.getFromObject(wzItem,["info","incINT"]);
         this.incLUK = ObjectAccessor.getFromObject(wzItem,["info","incLUK"]);
         this.incMHP = ObjectAccessor.getFromObject(wzItem,["info","incMHP"]);
         this.incMMP = ObjectAccessor.getFromObject(wzItem,["info","incMMP"]);
      }
      
      override protected function initObjects() : void
      {
         super.initObjects();
         wzItem = ObjectAccessor.getFromObject(wzBigObject,["info"]);
         this.initVars();
         this.setEqpCategory();
         this.setRequires();
      }
      
      override protected function initVars() : void
      {
         if(wzItem)
         {
            this.stage = int(wzItem.stage);
            this.nextId = int(wzItem.next);
            reqLevel = int(wzItem.reqLevel);
            reqJob = int(wzItem.reqJob);
         }
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         this.wzEtc = ObjectAccessor.getFromObject(_loc1_,["basic",this.equipTypeStr]);
         if(this.wzEtc)
         {
            this.baseAttrType = ItemFactory.SUB_ATTR_TYPES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(this.wzEtc.type)];
            if(this.wzEtc["stage" + this.stage])
            {
               this.endure = this.maxEndure = int(this.wzEtc["stage" + this.stage].endure);
               this.baseAttrValue = int(this.wzEtc["stage" + this.stage].attribute);
            }
         }
         desc = getDesc();
         this.setBaseInfo();
      }
   }
}

