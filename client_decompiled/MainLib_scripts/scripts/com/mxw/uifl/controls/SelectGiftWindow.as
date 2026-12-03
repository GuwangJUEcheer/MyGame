package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.events.ItemEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   
   public class SelectGiftWindow extends UIWindow
   {
      
      public static const rowCount:int = 4;
      
      private var container:Sprite;
      
      private var openYuanbaoLable1:MLabel;
      
      private var isBottomContainer:Boolean = true;
      
      private var tongqianLable:MLabel;
      
      private var icomGoldYuanbao:Sprite;
      
      private var cellArr:Array;
      
      private var vgap:int = 1;
      
      private var openYuanbaoBg:Sprite;
      
      private var icomGoldCoin:Sprite;
      
      private var data:*;
      
      private var tishi:MLabel;
      
      private var itemsCount:int;
      
      private var openBtn:MButton3;
      
      private var tongqian:MLabel;
      
      private var openYuanbaoLable:MLabel;
      
      private var openLevelBg1:Sprite;
      
      private var openLevelBg2:Sprite;
      
      private var openLevel:MLabel;
      
      private var _isCharge:Boolean = false;
      
      private var background_1:Sprite;
      
      private var background_2:Sprite;
      
      private var _czBtn:ProgramButton;
      
      private var hgap:int = 1;
      
      private var lijin:MLabel;
      
      private var lijinLable:MLabel;
      
      private var line:Sprite;
      
      private var openYuanbao:MLabel;
      
      public function SelectGiftWindow()
      {
         super(202,321);
         dats = [];
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.removeData();
         this.removeUi();
         super.onCloseBtnClick(param1);
      }
      
      private function createBottomContainer() : void
      {
         this.tongqianLable = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.tongqianLable.text = CN.MONEY;
         this.setTextFieldXYWH(this.tongqianLable,this.background_2.x,this.background_2.y + this.background_2.height + 5,38,18,UIConfig.UI_ORANGE);
         this.openLevelBg1 = new MTextInput_background();
         this.openLevelBg1.x = this.tongqianLable.x + this.tongqianLable.width + 2;
         this.openLevelBg1.y = this.background_2.y + this.background_2.height + 3;
         this.openLevelBg1.width = 115;
         this.openLevelBg1.height = 21;
         addChild(this.openLevelBg1);
         this.icomGoldCoin = new MIconGoldCoinF();
         this.icomGoldCoin.x = this.openLevelBg1.x + 2;
         this.icomGoldCoin.y = this.openLevelBg1.y + 1;
         addChild(this.icomGoldCoin);
         this.tongqian = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.tongqian.text = "0";
         this.setTextFieldXYWH(this.tongqian,this.icomGoldCoin.x + this.icomGoldCoin.width + 4,this.icomGoldCoin.y,88,18);
         this.lijinLable = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.lijinLable.text = CN.DIANJUAN;
         this.setTextFieldXYWH(this.lijinLable,this.tongqianLable.x,this.tongqianLable.y + this.tongqianLable.height + 5,38,18,UIConfig.UI_ORANGE);
         this.openLevelBg2 = new MTextInput_background();
         this.openLevelBg2.x = this.lijinLable.x + this.lijinLable.width + 2;
         this.openLevelBg2.y = this.background_2.y + this.background_2.height + 27;
         this.openLevelBg2.width = 115;
         this.openLevelBg2.height = 21;
         addChild(this.openLevelBg2);
         this.icomGoldYuanbao = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         this.icomGoldYuanbao.x = this.icomGoldCoin.x;
         this.icomGoldYuanbao.y = 5;
         addChild(this.icomGoldYuanbao);
         this.lijin = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.lijin.text = "0";
         this.setTextFieldXYWH(this.lijin,this.icomGoldYuanbao.x + this.icomGoldYuanbao.width + 2,this.icomGoldYuanbao.y,85,18);
      }
      
      private function getStrengthInfo(param1:int) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_[_loc3_] = true;
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function showIcon() : void
      {
         var _loc9_:ItemData = null;
         var _loc10_:String = null;
         var _loc11_:Object = null;
         var _loc1_:String = "";
         var _loc2_:Array = [];
         var _loc3_:Object = StringTool.getStrengthLibaoConfig(this.data.id);
         var _loc4_:int = int(_loc3_.info.reqLevel);
         var _loc5_:int = int(API.dataCenter.stats.job);
         var _loc6_:int = Math.abs(_loc3_.spec.params.money.cash);
         if(API.dataCenter.stats.level < _loc4_ || _loc6_ > API.dataCenter.cashMoney)
         {
            this.openBtn.enabled = false;
         }
         else
         {
            this.openBtn.enabled = true;
         }
         if(API.dataCenter.stats.level >= _loc4_ && _loc6_ > API.dataCenter.cashMoney)
         {
            _loc1_ = CN.SORRY_DEFICIENCY_COIN;
            this._czBtn.visible = true;
         }
         else if(_loc6_ <= API.dataCenter.cashMoney && API.dataCenter.stats.level < _loc4_)
         {
            _loc1_ = CN.SORRY_DEFICIENCY_LEVEL;
            this._czBtn.visible = false;
         }
         else if(API.dataCenter.stats.level < _loc4_ && _loc6_ > API.dataCenter.cashMoney)
         {
            _loc1_ = CN.SORRY_DEFICIENCY_COIN_AND_LEVEL;
            this._czBtn.visible = true;
         }
         this._czBtn.visible = Config.ENABLE_CZ == "1" ? true : false;
         this.tishi.visible = !this.openBtn.enabled;
         this.line.visible = !this.openBtn.enabled;
         this.tishi.text = _loc1_;
         this.openLevel.text = _loc4_.toString();
         this.openYuanbao.text = _loc6_.toString();
         if(this.openBtn.enabled)
         {
            _height = this._isCharge ? 313 : 300;
            this.updateLayout();
         }
         var _loc7_:Object = _loc3_.spec.params.items;
         var _loc8_:int = 0;
         for(_loc10_ in _loc7_)
         {
            if(_loc10_ == "0" || _loc10_ == "" + _loc5_)
            {
               for each(_loc11_ in _loc7_[_loc10_])
               {
                  if(_loc8_ < this.cellArr.length)
                  {
                     _loc9_ = ItemFactory.createSingleItem(_loc11_.id);
                     _loc9_.count = _loc11_.count;
                     if(_loc11_.hasOwnProperty("bind"))
                     {
                        if(_loc11_.bind == -1)
                        {
                           _loc9_.canTrade = this.data.canTrade;
                        }
                        else
                        {
                           _loc9_.canTrade = _loc11_.bind == 0 ? true : false;
                        }
                     }
                     if(_loc9_ is EqpData)
                     {
                        _loc9_.aptitude = _loc11_.aptitude;
                        _loc9_.strengthInfo = this.getStrengthInfo(_loc11_.star);
                     }
                     _loc2_.push(_loc9_);
                     ItemWindowCell(this.cellArr[_loc8_]).setCellValue(_loc9_);
                     _loc8_++;
                  }
               }
            }
         }
         this.itemsCount = _loc8_;
         if(this.tongqian)
         {
            this.tongqian.text = _loc3_.spec.params.money.point;
         }
         if(this.lijin)
         {
            this.lijin.text = _loc3_.spec.params.money.cashbind;
         }
      }
      
      public function chongZhiHandler(param1:MouseEvent) : void
      {
         Config.gotoAs2CZ();
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int, param6:uint = 16777215, param7:Boolean = false) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function onClickOpenBtn(param1:MouseEvent) : void
      {
         var _loc2_:ItemEvent = null;
         if(this.itemsCount + API.dataCenter.commonItems.length <= API.dataCenter.commonSlots)
         {
            _loc2_ = new ItemEvent(ItemEvent.USE);
            _loc2_.data = this.data;
            EventManager.dispatchEvent(_loc2_);
            this.openBtn.enabled = false;
            this.onCloseBtnClick(null);
         }
         else
         {
            API.ui.addNotice(CN.ITEM_GRID_NOT_SPACE);
         }
      }
      
      private function initCellCount(param1:int = 12) : void
      {
         var _loc2_:ItemWindowCell = null;
         this.cellArr = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_ = new ItemWindowCell();
            if(_loc3_ % rowCount != 0)
            {
               _loc2_.x = _loc2_.width * (_loc3_ % rowCount) + this.hgap * (_loc3_ % rowCount) + 6;
            }
            else
            {
               _loc2_.x = _loc2_.width * (_loc3_ % rowCount) + 6;
            }
            if(int(_loc3_ / rowCount) != 0)
            {
               _loc2_.y = _loc2_.height * int(_loc3_ / rowCount) + this.vgap * int(_loc3_ / rowCount) + 6;
            }
            else
            {
               _loc2_.y = _loc2_.height * int(_loc3_ / rowCount) + 6;
            }
            this.container.addChild(_loc2_);
            this.cellArr.push(_loc2_);
            _loc3_++;
         }
      }
      
      private function defaultUi() : void
      {
         var _loc1_:MLabel = null;
         var _loc2_:Sprite = null;
         this.background_1 = new MYellow_background();
         this.background_1.x = 6;
         this.background_1.y = 39;
         this.background_1.width = background.width - 12;
         this.background_1.height = background.height - 76;
         addChild(this.background_1);
         this.background_2 = new MPane_background();
         this.background_2.x = 11;
         this.background_2.y = this.background_1.y + 31;
         this.background_2.width = this.background_1.width - 10;
         this.background_2.height = 135;
         addChild(this.background_2);
         title = CN.SELECT_GIFT_WINDOW_TITLE;
         _loc1_ = BaseUtil.getLabel(CN.OPEN_LEVEL_GIFT,16777215,true);
         this.setTextFieldXYWH(_loc1_,this.background_2.x,this.background_1.y + 5,98,18);
         _loc2_ = new MTextInput_background();
         _loc2_.x = _loc1_.x + _loc1_.width + 2;
         _loc2_.y = this.background_1.y + 5;
         _loc2_.width = 40;
         _loc2_.height = 21;
         addChild(_loc2_);
         var _loc3_:MLabel = BaseUtil.getLabel("",16777215,true);
         _loc3_.text = CN.QUEST_ITEMHAND_PETCELL;
         this.setTextFieldXYWH(_loc3_,_loc2_.x + _loc2_.width + 2,_loc1_.y,36,18);
         this.openYuanbaoLable = BaseUtil.getLabel("",16777215,true);
         this.openYuanbaoLable.text = CN.OPEN_DEFRAY_GIFT;
         this.openYuanbaoLable.visible = false;
         this.setTextFieldXYWH(this.openYuanbaoLable,_loc1_.x,_loc1_.y + _loc1_.height + 4,98,18);
         this.openYuanbaoBg = new MTextInput_background();
         this.openYuanbaoBg.x = _loc1_.x + this.openYuanbaoLable.width + 2;
         this.openYuanbaoBg.y = _loc2_.y + _loc2_.height + 1;
         this.openYuanbaoBg.width = 40;
         this.openYuanbaoBg.height = 21;
         this.openYuanbaoBg.visible = false;
         addChild(this.openYuanbaoBg);
         this.openYuanbaoLable1 = BaseUtil.getLabel("",16777215,true);
         this.openYuanbaoLable1.text = CN.COIN;
         this.openYuanbaoLable1.visible = false;
         this.setTextFieldXYWH(this.openYuanbaoLable1,this.openYuanbaoBg.x + this.openYuanbaoBg.width + 2,this.openYuanbaoLable.y,36,18);
         this.openYuanbao = BaseUtil.getLabel("",16777215,true);
         this.openYuanbao.text = "0";
         this.openYuanbao.visible = false;
         this.openYuanbao.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.openYuanbao,this.openYuanbaoBg.x + 2,this.openYuanbaoBg.y + 1,this.openYuanbaoBg.width - 4,18);
         this.openLevel = BaseUtil.getLabel("",16777215,true);
         this.openLevel.text = "0";
         this.openLevel.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.openLevel,_loc2_.x + 2,_loc2_.y + 1,_loc2_.width - 4,18);
         this.container = new Sprite();
         this.container.x = this.background_2.x;
         this.container.y = this.background_2.y;
         addChild(this.container);
         this.line = new LineHPicF();
         this.line.x = this.background_2.x;
         this.line.width = this.background_2.width;
         this.line.visible = false;
         addChild(this.line);
         this.tishi = BaseUtil.getLabel("",16711680,true);
         this.tishi.text = CN.SORRY_DEFICIENCY_LEVEL;
         this.setTextFieldXYWH(this.tishi,this.line.x,this.line.y + this.line.height,this.background_2.width,18,16711680);
         this.openBtn = new MButtonF();
         this.openBtn.text = CN.OPEN_GIFT;
         this.openBtn.isScale9Grid = false;
         this.openBtn.width = UIConfig.btn_width_four;
         this.openBtn.x = background.width - this.openBtn.width >> 1;
         this.openBtn.y = this.background_1.y + this.background_1.height + 4;
         addChild(this.openBtn);
         this.openBtn.addEventListener(MouseEvent.CLICK,this.onClickOpenBtn);
         this._czBtn = new ProgramButton();
         var _loc4_:DisplayObject = new MButton_up();
         _loc4_.width = UIConfig.btn_width_two;
         this._czBtn.text = LangUtil.get("CASH_SHOP_PAY");
         this._czBtn.x = background.width - this._czBtn.width - 6;
         this._czBtn.visible = false;
         this._czBtn.addEventListener(MouseEvent.CLICK,this.chongZhiHandler,false,0,true);
         addChild(this._czBtn);
      }
      
      private function removeUi() : void
      {
         var _loc1_:DisplayObject = null;
         while(numChildren > 3)
         {
            _loc1_ = this.getChildAt(3);
            removeChild(_loc1_);
            _loc1_ = null;
         }
      }
      
      public function setData(param1:Object, param2:Boolean) : void
      {
         this.removeData();
         this.removeUi();
         this.newCreateUi();
         this.data = param1;
         this._isCharge = param2;
         this.showIcon();
      }
      
      override protected function onDatReady() : void
      {
         this.setData(API.dataCenter.selectGiftItem,API.dataCenter.selectGiftItemType);
      }
      
      public function removeData() : void
      {
         var _loc1_:ItemWindowCell = null;
         for each(_loc1_ in this.cellArr)
         {
            _loc1_.removeData();
            _loc1_ = null;
         }
      }
      
      private function updateLayout() : void
      {
         background.height = _height;
         this.background_1.width = background.width - 12;
         this.background_1.height = background.height - 76;
         var _loc1_:int = this._isCharge ? 51 : 31;
         this.background_2.y = this.background_1.y + _loc1_;
         this.container.x = this.background_2.x;
         this.container.y = this.background_2.y;
         this.background_2.height = this.container.height + 12;
         if(this.isBottomContainer)
         {
            this.tongqianLable.y = this.background_2.y + this.background_2.height + 5;
            this.openLevelBg1.y = this.background_2.y + this.background_2.height + 3;
            this.icomGoldCoin.y = this.openLevelBg1.y + 1;
            this.tongqian.y = this.icomGoldCoin.y;
            this.lijinLable.y = this.tongqianLable.y + this.tongqianLable.height + 5;
            this.openLevelBg2.y = this.background_2.y + this.background_2.height + 27;
            this.icomGoldYuanbao.x = this.icomGoldCoin.x;
            this.icomGoldYuanbao.y = this.openLevelBg2.y + 4;
            this.lijin.x = this.tongqian.x;
            this.lijin.y = this.icomGoldYuanbao.y - 2;
            this.line.y = this.icomGoldYuanbao.y + this.icomGoldYuanbao.height + 11;
         }
         else
         {
            this.line.y = this.background_2.y + this.background_2.height + 5;
         }
         this.tishi.y = this.line.y + this.line.height;
         this._czBtn.y = this.openBtn.y = this.background_1.y + this.background_1.height + 4;
      }
      
      private function newCreateUi() : void
      {
         this.defaultUi();
         _height = this._isCharge ? 334 : 321;
         this.openYuanbaoLable.visible = this._isCharge;
         this.openYuanbaoBg.visible = this._isCharge;
         this.openYuanbaoLable1.visible = this._isCharge;
         this.openYuanbao.visible = this._isCharge;
         if(this._isCharge)
         {
            this.initCellCount(16);
            this.isBottomContainer = false;
         }
         else
         {
            this.initCellCount(12);
            this.createBottomContainer();
            this.isBottomContainer = true;
         }
         this.updateLayout();
      }
   }
}

