package com.mxw.common.data.items
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.data.CharacterStats;
   import com.mxw.data.cashshop.CashItemInfo;
   import com.mxw.data.cashshop.ShoppingCarItemInfo;
   import com.mxw.data.cashshop.TradedCashItemInfo;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.utils.ByteArray;
   
   public dynamic class ItemData extends EventDispatcher
   {
      
      public static const COMPELTE:String = "compelete";
      
      public static const FIT_JOB:int = 0;
      
      public static const FIT_LEV:int = 1;
      
      public static const FIT_GENDER:int = 2;
      
      public static const FIT_ALL:int = 3;
      
      public var sellDesc:String = "";
      
      public var category:int;
      
      protected var _position:int;
      
      public var name:String;
      
      public var reqLevel:int;
      
      public var count:int;
      
      public var desc:String;
      
      public var maxCount:int;
      
      public var crashTime:int;
      
      protected var wzItem:Object;
      
      public var moneyType:int;
      
      public var cashItemSaleInfo:String = "";
      
      public var baseInfo:String = "";
      
      public var id:int;
      
      public var bundleCount:int = 0;
      
      public var isDatReady:Boolean;
      
      public var expiration:int;
      
      public var countPerBundle:int = 1;
      
      private var itemObject:Object;
      
      public var uniqueid_:Number;
      
      public var isBuyPrice:Boolean = false;
      
      protected var wzBigObject:Object;
      
      public var reqJob:int;
      
      public var cashItemInfo:CashItemInfo;
      
      public var useAll:int;
      
      public var price:int;
      
      public var shoppingCarItemInfo:ShoppingCarItemInfo;
      
      public var tradedCashItemInfo:TradedCashItemInfo;
      
      public var sn:int;
      
      public var isShowCanTrade:int = 0;
      
      public var canTrade:Boolean = true;
      
      public function ItemData(param1:int)
      {
         super();
         this.id = param1;
         this.itemObject = StringTool.getItemStringObject(this.id);
         this.name = this.itemObject ? this.itemObject.name : param1 + LangUtil.get("ITEM_DATA_NO_SLECTE");
         this.wzBigObject = PicTool.getItemObject(param1);
         if(this.wzBigObject)
         {
            this.initObjects();
         }
         else
         {
            this.isDatReady = false;
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.onDataCompelete);
         }
      }
      
      protected function getDesc() : String
      {
         var _loc1_:String = null;
         if(Boolean(this.itemObject) && Boolean(this.itemObject.desc))
         {
            _loc1_ = "";
            _loc1_ += this.itemObject.desc;
            if(this.id == 15023001 || this.id == 15023002 || this.id == 15023003 || this.id == 15023004)
            {
               if(this.id == 15023001)
               {
                  _loc1_ = _loc1_.split("+100").join("+1000");
               }
               else if(this.id == 15023002)
               {
                  _loc1_ = _loc1_.split("+50").join("+500");
               }
               else if(this.id == 15023003)
               {
                  _loc1_ = _loc1_.split("+10").join("+100");
               }
               else if(this.id == 15023004)
               {
                  _loc1_ = _loc1_.split("+20").join("+200");
               }
            }
            _loc1_ = "<font color=\"#ffffff\">" + _loc1_ + "</font>";
            return new StructuredText(_loc1_,0).getString() || "";
         }
         return "";
      }
      
      public function get itemId() : int
      {
         return this.id;
      }
      
      public function set uniqueId(param1:Number) : void
      {
         this.uniqueid_ = param1;
      }
      
      protected function getReqDesc() : String
      {
         var _loc1_:String = "";
         if(this.reqLevel > 0)
         {
            if(this.isFitMe(FIT_LEV))
            {
               _loc1_ = _loc1_.concat("<br/>",CN.replaceString(CN.EQUIPMENT_REQ_LEVEL_OK,this.reqLevel));
            }
            else
            {
               _loc1_ = _loc1_.concat("<br/>",CN.replaceString(CN.EQUIPMENT_REQ_LEVEL_NO,this.reqLevel));
            }
         }
         return _loc1_;
      }
      
      public function get quantity() : int
      {
         return this.count;
      }
      
      public function getStrengthInfo() : Object
      {
         return ObjectAccessor.getFromObject(this.wzBigObject,["info","strength"]);
      }
      
      public function get coolType() : int
      {
         var _loc1_:Object = ObjectAccessor.getFromObject(this.wzBigObject,["spec","params","hp"]);
         var _loc2_:Object = ObjectAccessor.getFromObject(this.wzBigObject,["spec","params","mp"]);
         if(_loc1_ != null)
         {
            return 1;
         }
         if(_loc2_ != null)
         {
            return 2;
         }
         return 0;
      }
      
      public function get position() : int
      {
         return this._position;
      }
      
      public function get type() : int
      {
         return this.category;
      }
      
      public function get owner() : String
      {
         return "";
      }
      
      private function onDataCompelete(param1:DatManagerEvent) : void
      {
         if(param1.datType == "Item")
         {
            this.wzBigObject = PicTool.getItemObject(this.itemId);
            if(this.wzBigObject)
            {
               DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.onDataCompelete);
               this.initObjects();
               dispatchEvent(new Event(COMPELTE));
            }
         }
      }
      
      public function set quantity(param1:int) : void
      {
         this.count = param1;
      }
      
      public function set position(param1:int) : void
      {
         this._position = param1;
      }
      
      public function get uniqueId() : Number
      {
         return this.uniqueid_;
      }
      
      protected function initVars() : void
      {
      }
      
      protected function initReqs() : void
      {
         this.isDatReady = true;
         this.maxCount = ObjectAccessor.getFromObject(this.wzBigObject,["info","slotMax"]);
         this.reqJob = ObjectAccessor.getFromObject(this.wzBigObject,["info","reqJob"]);
         this.reqLevel = ObjectAccessor.getFromObject(this.wzBigObject,["info","reqLevel"]);
         this.price = ObjectAccessor.getFromObject(this.wzBigObject,["info","price"]);
         var _loc1_:Object = ObjectAccessor.getFromObject(this.wzBigObject,["info","useAll"]);
         this.useAll = _loc1_ == null ? 0 : int(_loc1_);
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      protected function initObjects() : void
      {
         this.itemObject = StringTool.getItemStringObject(this.id);
         this.name = this.itemObject ? this.itemObject.name : this.itemId + LangUtil.get("ITEM_DATA_NO_SLECTE");
         this.initReqs();
         var _loc1_:String = CN.replaceString(LangUtil.get("ITEM_DATA_BALANCE_TF_TEXT"),this.reqLevel);
         if(Boolean(API.dataCenter.stats) && this.reqLevel > API.dataCenter.stats.level)
         {
            _loc1_ = "<font color=\"#ff0000\">" + _loc1_ + "</font>";
         }
         this.baseInfo = _loc1_;
         this.desc = this.getDesc();
      }
      
      public function clone() : *
      {
         return this;
      }
      
      public function set owner(param1:String) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
      }
      
      public function getIndentifyInfo() : Object
      {
         return ObjectAccessor.getFromObject(this.wzBigObject,["info","indentify"]);
      }
      
      public function getChangeInfo() : Object
      {
         return ObjectAccessor.getFromObject(this.wzBigObject,["info","change"]);
      }
      
      public function getStoneInfo() : Object
      {
         return ObjectAccessor.getFromObject(this.wzBigObject,["info","stone"]);
      }
      
      public function isFitMe(param1:int = 3) : Boolean
      {
         var _loc2_:CharacterStats = API.dataCenter.stats;
         if(param1 == FIT_ALL)
         {
            if(_loc2_.job != this.reqJob && this.reqJob != 0)
            {
               return false;
            }
            if(_loc2_.level < this.reqLevel)
            {
               return false;
            }
            return true;
         }
         if(param1 == FIT_JOB)
         {
            if(this.reqJob == 0)
            {
               return true;
            }
            return _loc2_.job == this.reqJob;
         }
         if(param1 == FIT_LEV)
         {
            return _loc2_.level >= this.reqLevel;
         }
         return false;
      }
   }
}

