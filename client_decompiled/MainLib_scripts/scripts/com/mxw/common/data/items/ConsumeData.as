package com.mxw.common.data.items
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.CharacterStats;
   
   public dynamic class ConsumeData extends ItemData
   {
      
      public var mp:int;
      
      public var hp:int;
      
      public var hpR:int;
      
      public var mpR:int;
      
      protected var wzSpec:Object;
      
      public function ConsumeData(param1:int)
      {
         super(param1);
      }
      
      private function getMpR() : int
      {
         return int(ObjectAccessor.getFromObject(this.wzSpec,["params","mpR"])) || 0;
      }
      
      override protected function initObjects() : void
      {
         super.initObjects();
         wzItem = ObjectAccessor.getFromObject(wzBigObject,["info"]);
         this.wzSpec = ObjectAccessor.getFromObject(wzBigObject,["spec"]);
         this.initVars();
      }
      
      override protected function initVars() : void
      {
         var _loc1_:String = CN.replaceString(LangUtil.get("CONSUMEDATA_SHIYONGDENGJI"),reqLevel);
         if(reqLevel > API.dataCenter.stats.level)
         {
            _loc1_ = "<font color=\"#ff0000\">" + _loc1_ + "</font>";
         }
         baseInfo = _loc1_ + "<br/>　<br/>　<br/>　";
         price = parseInt(ObjectAccessor.getFromObject(wzItem,["price"]));
         this.hp = this.getHp();
         this.mp = this.getMp();
         this.hpR = this.getHpR();
         this.mpR = this.getMpR();
      }
      
      private function getHp() : int
      {
         return int(ObjectAccessor.getFromObject(this.wzSpec,["params","hp"])) || 0;
      }
      
      private function getMp() : int
      {
         return int(ObjectAccessor.getFromObject(this.wzSpec,["params","mp"])) || 0;
      }
      
      private function getHpR() : int
      {
         return int(ObjectAccessor.getFromObject(this.wzSpec,["params","hpR"])) || 0;
      }
      
      override public function isFitMe(param1:int = 3) : Boolean
      {
         var _loc2_:CharacterStats = API.dataCenter.stats;
         if(_loc2_.level < reqLevel)
         {
            return false;
         }
         return true;
      }
   }
}

