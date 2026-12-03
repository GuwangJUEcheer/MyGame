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
   import com.mxw.data.item.CoupleRing;
   
   public class HunjieData extends ItemData
   {
      
      public var level:int;
      
      public var incSPEED:int;
      
      public var locked:int;
      
      public var incJUMP:int;
      
      public var exceptionList:Array;
      
      public var equipType:int;
      
      public var incMMP:int;
      
      public var strengthInfo:Array;
      
      public var inlayList:Array;
      
      public var baseAttrList:Array;
      
      public var aptitude:int = 0;
      
      public var endure:int = -1;
      
      public var requestJob:String;
      
      public var baseAttrValue:int;
      
      public var strengthValue:int;
      
      public var incINT:int;
      
      public var bornAttrValue:int;
      
      protected var wzEtc:Object;
      
      public var baseAttrType:int;
      
      public var help:String;
      
      public var strengthLevel:int = 0;
      
      public var incLUK:int;
      
      public var equipTypeStr:String;
      
      public var maxEndure:int = -1;
      
      public var starLevel:int;
      
      public var incPAD:int;
      
      public var equipmentPosition:int;
      
      public var isDuijie:Boolean;
      
      public var incDEX:int;
      
      public var ringPairList:Array;
      
      public var coupleName:String = null;
      
      public var nextId:int;
      
      public var createTime:int = 0;
      
      public var incSTR:int;
      
      public var incMHP:int;
      
      public var stage:int;
      
      public function HunjieData(param1:int)
      {
         super(param1);
      }
      
      private function setBaseInfo() : void
      {
         var _loc1_:int = EquipmentPosition.getItemEquipPosition(id);
         var _loc2_:String = new ItemData(id).name;
         var _loc3_:String = CN.replaceString(LangUtil.get("HUNJIE_DATA_PEIDAI_PUWEI"),_loc2_);
         var _loc4_:String = CN.replaceString(LangUtil.get("HUNJIE_DATA_EQP_JIESHU"),this.stage);
         var _loc5_:String = CN.replaceString(LangUtil.get("HUNJIE_DATA_SHIYONG_LEVEL"),reqLevel);
         this.requestJob = this.getJobDescById(0);
         baseInfo = _loc3_ + _loc4_ + _loc5_ + "<br/>" + this.requestJob;
      }
      
      private function setBaseAttrList() : void
      {
         var _loc4_:Array = null;
         this.baseAttrList = [];
         var _loc1_:String = String(wzItem.baseAttr);
         var _loc2_:Array = _loc1_.split(";");
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_].split(":");
            this.baseAttrList.push({
               "subAttrType":_loc4_[0],
               "subArrtValue":_loc4_[1]
            });
            _loc3_++;
         }
      }
      
      public function updateChangeData(param1:CoupleRing) : void
      {
         if(param1)
         {
            this.createTime = param1.createTime;
            this.coupleName = param1.coupleName;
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
         initReqs();
         this.initVars();
         this.setEqpCategory();
         this.setRequires();
      }
      
      private function setRingPairList() : void
      {
         var _loc1_:String = null;
         this.ringPairList = [];
         if(wzItem.hasOwnProperty("ringPair") && wzItem.ringPair != null)
         {
            _loc1_ = String(wzItem.ringPair);
            this.isDuijie = true;
            var _loc2_:Array = _loc1_.split(",");
            var _loc3_:int = 0;
            while(_loc3_ < _loc2_.length)
            {
               this.ringPairList.push({"itemId":_loc2_[_loc3_]});
               _loc3_++;
            }
            return;
         }
         this.isDuijie = false;
      }
      
      private function setexceptionList() : void
      {
         var _loc4_:Array = null;
         this.exceptionList = [];
         var _loc1_:String = String(wzItem.skills);
         var _loc2_:Array = _loc1_.split(";");
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_].split(":");
            this.exceptionList.push({
               "skillId":_loc4_[0],
               "skillLevel":_loc4_[1]
            });
            _loc3_++;
         }
      }
      
      override protected function initVars() : void
      {
         if(wzItem)
         {
            this.stage = int(wzItem.stage);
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
         price = parseInt(ObjectAccessor.getFromObject(wzItem,["price"]));
         desc = getDesc();
         this.setBaseInfo();
         this.setBaseAttrList();
         this.setexceptionList();
         this.setRingPairList();
      }
   }
}

