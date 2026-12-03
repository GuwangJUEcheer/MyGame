package com.mxw.common.data.items
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.data.item.RenJu;
   
   public class RenJuData extends ItemData
   {
      
      public var baseAttrList:Array = [];
      
      public var specialAttrList:Array = [];
      
      public var plusAttrList:Array = [];
      
      public var maxPlusAttr:int;
      
      private var itemDescObj:Object;
      
      public var equipmentPosition:int;
      
      public var baseAttrType:int;
      
      public function RenJuData(param1:int)
      {
         super(param1);
      }
      
      private function setBaseInfo() : void
      {
         var _loc3_:String = "忍具";
         if(this.itemDescObj)
         {
            desc = this.itemDescObj.desc;
            _loc3_ = CN.replaceString(LangUtil.get("HUNJIE_DATA_PEIDAI_PUWEI"),"忍具");
         }
         var _loc1_:String = CN.replaceString(LangUtil.get("CONSUMEDATA_SHIYONGDENGJI"),reqLevel);
         var _loc2_:String = this.getJobDescById(reqJob);
         baseInfo = _loc3_ + "<br/>" + _loc1_ + "<br/>" + _loc2_;
      }
      
      override protected function initVars() : void
      {
         if(wzItem)
         {
            isDatReady = true;
            reqLevel = int(wzItem.reqLevel);
            reqJob = int(wzItem.reqJob);
            price = int(wzItem.price);
            this.getBaseAttr();
            this.getSpecialAttr();
            this.getMaxPlusAttr();
         }
         this.setBaseInfo();
      }
      
      override protected function initObjects() : void
      {
         wzItem = ObjectAccessor.getFromObject(wzBigObject,["info"]);
         this.itemDescObj = StringTool.getRenJuStringObject(itemId);
         this.initVars();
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
      
      private function getSpecialAttr() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = null;
         var _loc3_:uint = 0;
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         if(wzItem.hasOwnProperty("specialAttr"))
         {
            _loc1_ = wzItem.specialAttr;
            _loc2_ = _loc1_.split(";");
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc4_ = _loc2_[_loc3_].split(":");
               _loc5_ = {};
               switch(_loc4_[0])
               {
                  case "JOB_SKILL_LEVEL":
                     _loc5_.type = "JOB_SKILL_LEVEL";
                     _loc5_.value = _loc4_[1];
                     this.specialAttrList.push(_loc5_);
                     break;
                  case "WORLD_SKILL_LEVEL":
                     _loc5_.type = "WORLD_SKILL_LEVEL";
                     _loc5_.value = _loc4_[1];
                     this.specialAttrList.push(_loc5_);
                     break;
                  case "ANTI_SEAL_PET_SHOW":
                     _loc5_.type = "ANTI_SEAL_PET";
                     _loc5_.value = _loc4_[1];
                     this.specialAttrList.push(_loc5_);
               }
               _loc3_++;
            }
         }
      }
      
      private function getMaxPlusAttr() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = null;
         if(Boolean(wzItem) && wzItem.hasOwnProperty("addAttr"))
         {
            _loc1_ = wzItem.addAttr;
            _loc2_ = _loc1_.split(":");
            this.maxPlusAttr = _loc2_[1];
         }
      }
      
      public function updateChangeData(param1:RenJu) : void
      {
         if(param1)
         {
            this.plusAttrList = param1.plusAttrList;
         }
      }
      
      private function getBaseAttr() : void
      {
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         if(!wzItem || !wzItem.hasOwnProperty("baseAttr"))
         {
            return;
         }
         var _loc1_:String = wzItem.baseAttr;
         var _loc2_:Array = _loc1_.split(";");
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_].split(":");
            this.baseAttrType = ItemFactory.SUB_ATTR_TYPES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(_loc4_[0])];
            _loc5_ = {};
            _loc5_.subAttrType = this.baseAttrType;
            _loc5_.subArrtValue = _loc4_[1];
            this.baseAttrList.push(_loc5_);
            _loc3_++;
         }
      }
   }
}

