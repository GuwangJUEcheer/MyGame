package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.FudaiState;
   import com.mxw.data.enums.FudaiType;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.success.SuccessWindowCell;
   import com.mxw.uifl.events.TreasureBoxWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class TreasureBoxWindow extends MWindow
   {
      
      private var _gainItem:Object;
      
      private var _state:int;
      
      public var startBtn:MButton3;
      
      private var cellArr:Array;
      
      public var checkBox_take:MCheckBox;
      
      private var charBackground:Sprite;
      
      private var btnType:int;
      
      public var xunBaoLiuchengTf:TextField;
      
      public var type:int = -1;
      
      public var sayTf:TextField;
      
      private var _qinReTianTang:DisplayObject;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      public var checkBox_start:MCheckBox;
      
      private var _isClearTimeout:int = -1;
      
      private var liuchengBox:Box;
      
      private var index:int;
      
      private var time:int;
      
      private var _tyep:int;
      
      private var _liPin:DisplayObject;
      
      private var curSelectCell:SuccessWindowCell;
      
      private var sayBox:Box;
      
      public var giftIocn:SuccessWindowCell;
      
      public var baowuBtn1:MButton3;
      
      public var baowuBtn2:MButton3;
      
      public var baowuBtn3:MButton3;
      
      private var _value:Array = [];
      
      public var pineConeIocn:SuccessWindowCell;
      
      public function TreasureBoxWindow()
      {
         super();
         this.init();
         dats = [];
         this.setMouseEvetn();
      }
      
      private function onClickPineConeBtn(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         switch(param1.target)
         {
            case this.baowuBtn1:
               _loc2_ = StringTool.getBaoXiangItemIdFromType(2);
               this.type = FudaiType.SONGZI_LAN;
               break;
            case this.baowuBtn2:
               this.type = FudaiType.SONGZI_LV;
               _loc2_ = StringTool.getBaoXiangItemIdFromType(3);
               break;
            case this.baowuBtn3:
               this.type = FudaiType.SONGZI_ZI;
               _loc2_ = StringTool.getBaoXiangItemIdFromType(4);
         }
         var _loc3_:ItemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc2_,ItemType.getTypeFromId(_loc2_)));
         if(_loc3_)
         {
            this.startBtn.enabled = true;
         }
         else
         {
            this.startBtn.enabled = false;
         }
         this.pineConeIocn.setCellValue(_loc3_);
         this.pineConeIocn.setDataCount(API.dataCenter.isBagExistItem(_loc2_));
         this.setTestColor();
      }
      
      public function updateItemCount(param1:int) : void
      {
         var _loc5_:Boolean = false;
         var _loc6_:ItemData = null;
         var _loc7_:ItemData = null;
         var _loc8_:ItemData = null;
         var _loc9_:ItemData = null;
         if(this.type == -1)
         {
            this.setSongguoData();
            return;
         }
         var _loc2_:int = StringTool.getBaoXiangItemIdFromType(2);
         var _loc3_:int = StringTool.getBaoXiangItemIdFromType(3);
         var _loc4_:int = StringTool.getBaoXiangItemIdFromType(4);
         if(_loc2_ == param1 && this.type == FudaiType.SONGZI_LAN)
         {
            _loc6_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc2_,ItemType.getTypeFromId(_loc2_)));
            _loc5_ = true;
         }
         else if(_loc3_ == param1 && this.type == FudaiType.SONGZI_LV)
         {
            _loc7_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc3_,ItemType.getTypeFromId(_loc3_)));
            _loc5_ = true;
         }
         else if(_loc4_ == param1 && this.type == FudaiType.SONGZI_ZI)
         {
            _loc8_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc4_,ItemType.getTypeFromId(_loc4_)));
            _loc5_ = true;
         }
         if(_loc5_)
         {
            _loc9_ = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(param1,ItemType.getTypeFromId(param1)));
            if(_loc9_)
            {
               this.startBtn.enabled = true;
            }
            this.pineConeIocn.setCellValue(_loc9_);
            this.pineConeIocn.setDataCount(API.dataCenter.isBagExistItem(param1));
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(parent)
         {
            this.parent.removeChild(this);
         }
         if(isDestroy)
         {
            API.ui.content.destroyUIWindow(windowName);
         }
         if(this.btnType == FudaiState.GAIN_READY)
         {
            this.setAwardData();
         }
         this.removeData();
      }
      
      private function setAwardData() : void
      {
         this.startBtn.text = CN.AWARD_BTN;
         this.removeEventListener(Event.ENTER_FRAME,this.enterFrame);
         this.btnType = -1;
         this.giftIocn.setCellValue(SuccessWindowCell(this.cellArr[this.index]).getCellValue());
         if(this.curSelectCell)
         {
            this.curSelectCell.selectState = false;
         }
         this.curSelectCell = this.cellArr[this.index];
         SuccessWindowCell(this.cellArr[this.index]).selectState = true;
      }
      
      private function setBaowuBtnEanbled(param1:Boolean) : void
      {
         this.baowuBtn1.enabled = this.baowuBtn2.enabled = this.baowuBtn3.enabled = param1;
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newCell();
         title = CN.SMALL_MAP_TREASURE_BOX_BTN_TIP;
         var _loc1_:Sprite = new Sprite();
         _loc1_.x = 234;
         _loc1_.y = 141;
         addChild(_loc1_);
         var _loc2_:Object = ImgUtil.getImg(ImgType.UIBmp,"QinReTianTang");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,["renwu","origin"]);
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc2_,["renwu","value"]);
         var _loc5_:ByteArrayImage = new ByteArrayImage();
         _loc5_.origin = _loc3_;
         _loc5_.data = _loc4_;
         _loc1_.addChild(_loc5_);
         this.baowuBtn1 = new BaowuBtn1();
         this.baowuBtn1.x = 251;
         this.baowuBtn1.y = 208;
         addChild(this.baowuBtn1);
         this.baowuBtn2 = new BaowuBtn2();
         this.baowuBtn2.x = 281;
         this.baowuBtn2.y = 208;
         addChild(this.baowuBtn2);
         this.baowuBtn3 = new BaowuBtn3();
         this.baowuBtn3.x = 310;
         this.baowuBtn3.y = 208;
         addChild(this.baowuBtn3);
         this.checkBox_take = new MCheckBoxF();
         this.checkBox_take.x = 12;
         this.checkBox_take.y = 309;
         this.checkBox_take.isScale9Grid = false;
         this.checkBox_take.width = 159;
         this.checkBox_take.text = CN.DRAW_AUTOMAIDTIC_AWARD;
         this.checkBox_take.upTextColor = 65280;
         addChild(this.checkBox_take);
         this.checkBox_start = new MCheckBoxF();
         this.checkBox_start.x = 173;
         this.checkBox_start.y = 309;
         this.checkBox_start.isScale9Grid = false;
         this.checkBox_start.width = 174;
         this.checkBox_start.text = CN.AUTOMAIDTIC_START;
         this.checkBox_start.upTextColor = 65280;
         addChild(this.checkBox_start);
         this.startBtn = new MButtonF();
         this.startBtn.x = 261;
         this.startBtn.y = 257;
         this.startBtn.width = 57;
         this.startBtn.text = CN.SHOW_COWRY;
         addChild(this.startBtn);
         this.sayBox = new Box();
         this.sayBox.x = 11;
         this.sayBox.y = 47;
         this.sayBox.setSize(344,36);
         addChild(this.sayBox);
         this.liuchengBox = new Box();
         this.liuchengBox.x = 11;
         this.liuchengBox.y = 92;
         this.liuchengBox.setSize(333,36);
         addChild(this.liuchengBox);
         this.sayTf = new TextField();
         this.sayTf.width = 344;
         this.sayTf.wordWrap = this.sayTf.multiline = true;
         this.sayTf.mouseEnabled = this.sayTf.selectable = false;
         this.sayTf.textColor = UIConfig.UI_ORANGE;
         this.sayTf.height = 36;
         this.sayBox.addContentChild(this.sayTf);
         this.xunBaoLiuchengTf = new TextField();
         this.xunBaoLiuchengTf.width = 333;
         this.xunBaoLiuchengTf.wordWrap = this.sayTf.multiline = true;
         this.xunBaoLiuchengTf.mouseEnabled = this.sayTf.selectable = false;
         this.xunBaoLiuchengTf.htmlText = CN.CHANGE_FLOW;
         this.xunBaoLiuchengTf.height = this.xunBaoLiuchengTf.textHeight + 6;
         this.xunBaoLiuchengTf.textColor = UIConfig.UI_GREEN;
         this.liuchengBox.addContentChild(this.xunBaoLiuchengTf);
         this.setTestColor();
      }
      
      public function setSongguoData() : void
      {
         var _loc1_:int = StringTool.getBaoXiangItemIdFromType(2);
         var _loc2_:int = StringTool.getBaoXiangItemIdFromType(3);
         var _loc3_:int = StringTool.getBaoXiangItemIdFromType(4);
         var _loc4_:ItemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc1_,ItemType.getTypeFromId(_loc1_)));
         var _loc5_:ItemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc2_,ItemType.getTypeFromId(_loc2_)));
         var _loc6_:ItemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc3_,ItemType.getTypeFromId(_loc3_)));
         if(_loc4_)
         {
            this.pineConeIocn.setCellValue(_loc4_);
            this.pineConeIocn.setDataCount(API.dataCenter.isBagExistItem(_loc1_));
            this.type = FudaiType.SONGZI_LAN;
            this.startBtn.enabled = true;
         }
         else if(_loc5_)
         {
            this.pineConeIocn.setCellValue(_loc5_);
            this.pineConeIocn.setDataCount(API.dataCenter.isBagExistItem(_loc2_));
            this.type = FudaiType.SONGZI_LV;
            this.startBtn.enabled = true;
         }
         else if(_loc6_)
         {
            this.pineConeIocn.setCellValue(_loc6_);
            this.pineConeIocn.setDataCount(API.dataCenter.isBagExistItem(_loc3_));
            this.type = FudaiType.SONGZI_ZI;
            this.startBtn.enabled = true;
         }
         else
         {
            this.type = -1;
            this.pineConeIocn.removeData();
            this.startBtn.enabled = false;
         }
         this.setTestColor();
         if(this.checkBox_take.selected)
         {
            this.onClickStartBtn(null);
         }
      }
      
      private function newCell() : void
      {
         var _loc1_:SuccessWindowCell = null;
         this.cellArr = [];
         var _loc2_:int = 0;
         while(_loc2_ < 16)
         {
            _loc1_ = new SuccessWindowCell();
            _loc1_.x = _loc1_.width * (_loc2_ % 4) + 1 * (_loc2_ % 4) + 16;
            _loc1_.y = _loc1_.height * int(_loc2_ / 4) + 1 * int(_loc2_ / 4) + 137;
            addChild(_loc1_);
            this.cellArr.push(_loc1_);
            _loc2_++;
         }
         this.pineConeIocn = new SuccessWindowCell();
         this.pineConeIocn.x = 187;
         this.pineConeIocn.y = 159;
         addChild(this.pineConeIocn);
         this.giftIocn = new SuccessWindowCell();
         this.giftIocn.x = 187;
         this.giftIocn.y = 238;
         addChild(this.giftIocn);
      }
      
      private function setCellArrData(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            SuccessWindowCell(this.cellArr[_loc2_]).setCellValue(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      private function onClickStartBtn(param1:MouseEvent) : void
      {
         var _loc2_:TreasureBoxWindowEvent = null;
         switch(this.btnType)
         {
            case FudaiState.NONE:
               if(this.isXinshiBaowu())
               {
                  return;
               }
               _loc2_ = new TreasureBoxWindowEvent(TreasureBoxWindowEvent.XIANSHI_BAOBEI);
               _loc2_._position = this.pineConeIocn.getCellValue().position;
               this.setBaowuBtnEanbled(false);
               break;
            case FudaiState.OPENED:
               _loc2_ = new TreasureBoxWindowEvent(TreasureBoxWindowEvent.START);
               break;
            case FudaiState.GAIN_READY:
               this.setAwardData();
               if(this.checkBox_take.selected)
               {
                  if(this._isClearTimeout != -1)
                  {
                     clearTimeout(this._isClearTimeout);
                     this._isClearTimeout = -1;
                  }
                  this._isClearTimeout = setTimeout(this.lingquBaowu,500);
                  return;
               }
               break;
            default:
               this.lingquBaowu();
         }
         if(_loc2_)
         {
            _loc2_._type = this.type;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      private function setMouseEvetn() : void
      {
         this.startBtn.addEventListener(MouseEvent.CLICK,this.onClickStartBtn);
         this.baowuBtn1.addEventListener(MouseEvent.CLICK,this.onClickPineConeBtn);
         this.baowuBtn2.addEventListener(MouseEvent.CLICK,this.onClickPineConeBtn);
         this.baowuBtn3.addEventListener(MouseEvent.CLICK,this.onClickPineConeBtn);
      }
      
      public function setData(param1:int, param2:Object, param3:Array, param4:int) : void
      {
         this._state = param1;
         this._gainItem = param2;
         this._value = param3;
         this._tyep = param4;
         if(!isDatReady())
         {
            return;
         }
         this.setBtnEnabled(param1);
         this.setSongguoCount();
         if(FudaiState.GAIN_READY == param1)
         {
            this.startBtn.text = CN.AWARD_BTN;
            this.startBtn.enabled = true;
            this.btnType = -1;
         }
         if(param3.length > 0)
         {
            this.setCellArrData(param3);
         }
         if(param2)
         {
            this.giftIocn.setCellValue(param2);
         }
      }
      
      private function isXinshiBaowu() : Boolean
      {
         if(!this.pineConeIocn.getCellValue())
         {
            return true;
         }
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
            return true;
         }
         return false;
      }
      
      private function setTestColor() : void
      {
         switch(this.type)
         {
            case FudaiType.SONGZI_LAN:
               this.sayTf.htmlText = CN.SONGZI_LAN;
               break;
            case FudaiType.SONGZI_LV:
               this.sayTf.htmlText = CN.SONGZI_LV;
               break;
            case FudaiType.SONGZI_ZI:
               this.sayTf.htmlText = CN.SONGZI_ZI;
               break;
            default:
               this.sayTf.htmlText = CN.SONGZI_LAN;
         }
         this.sayBox.invalidateLayout();
      }
      
      private function setBtnEnabled(param1:int) : void
      {
         if(FudaiState.NONE == param1)
         {
            this.startBtn.text = CN.SHOW_COWRY;
         }
         else if(FudaiState.OPENED == param1)
         {
            this.startBtn.text = CN.START_BTN;
            this.startBtn.enabled = true;
         }
         else if(FudaiState.GAIN_READY == param1)
         {
            this.startBtn.text = CN.STOP_BTN;
         }
         this.btnType = param1;
      }
      
      override protected function onDatReady() : void
      {
         if(this._value.length > 0)
         {
            this.setData(this._state,this._gainItem,this._value,this._tyep);
         }
      }
      
      private function removeData() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.cellArr.length)
         {
            SuccessWindowCell(this.cellArr[_loc1_]).removeData();
            _loc1_++;
         }
      }
      
      public function setTakeData(param1:int, param2:int) : void
      {
         this.time = 0;
         this.setBtnEnabled(param1);
         this.index = param2;
         this.curSelectCell = this.cellArr[0];
         SuccessWindowCell(this.cellArr[0]).selectState = true;
         this.addEventListener(Event.ENTER_FRAME,this.enterFrame);
      }
      
      private function startMove() : void
      {
         if(this.curSelectCell)
         {
            this.curSelectCell.selectState = false;
         }
         var _loc1_:int = MathAD.rnd(0,16);
         _loc1_ %= 16;
         this.curSelectCell = this.cellArr[_loc1_];
         this.curSelectCell.selectState = true;
      }
      
      private function newBackground() : void
      {
         var _loc1_:Sprite = null;
         background = new MWindow_background();
         background.width = 357;
         background.height = 338;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = 292;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 13;
         this.background3.y = 131;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 175;
         addChild(this.background3);
         this.charBackground = new Condition_backgroundSkin();
         this.charBackground.x = 235;
         this.charBackground.y = 137;
         this.charBackground.width = 104;
         this.charBackground.height = 95;
         addChild(this.charBackground);
         _loc1_ = new LineHPicF();
         _loc1_.x = 12;
         _loc1_.y = 86;
         _loc1_.height = 2;
         _loc1_.width = 325;
         addChild(_loc1_);
         this._qinReTianTang = BaseUtil.getLabel2(LangUtilUI.get("UI_50"),56);
         this._qinReTianTang.x = 182;
         this._qinReTianTang.y = 143;
         addChild(this._qinReTianTang);
         this._liPin = BaseUtil.getLabel2(LangUtilUI.get("UI_38"),40);
         this._liPin.x = 187;
         this._liPin.y = 222;
         addChild(this._liPin);
      }
      
      private function enterFrame(param1:Event) : void
      {
         ++this.time;
         this.startMove();
         if(this.checkBox_start.selected && this.time > 10)
         {
            this.onClickStartBtn(null);
         }
      }
      
      private function lingquBaowu() : void
      {
         var _loc2_:TreasureBoxWindowEvent = null;
         var _loc3_:TreasureBoxWindowEvent = null;
         this.setBaowuBtnEanbled(true);
         this.startBtn.text = CN.SHOW_COWRY;
         this.btnType = FudaiState.NONE;
         if(!this.pineConeIocn.getCellValue())
         {
            this.startBtn.enabled = false;
         }
         var _loc1_:TreasureBoxWindowEvent = new TreasureBoxWindowEvent(TreasureBoxWindowEvent.LING_QU);
         this.giftIocn.removeData();
         if(this.curSelectCell)
         {
            this.curSelectCell.selectState = false;
         }
         this.removeData();
         _loc1_._type = this.type;
         EventManager.dispatchEvent(_loc1_);
         if(this.checkBox_start.selected)
         {
            if(this.isXinshiBaowu())
            {
               return;
            }
            _loc2_ = new TreasureBoxWindowEvent(TreasureBoxWindowEvent.XIANSHI_BAOBEI);
            _loc2_._position = this.pineConeIocn.getCellValue().position;
            _loc2_._type = this.type;
            EventManager.dispatchEvent(_loc2_);
            _loc3_ = new TreasureBoxWindowEvent(TreasureBoxWindowEvent.START);
            _loc1_._type = this.type;
            EventManager.dispatchEvent(_loc3_);
         }
      }
      
      public function setSongguoCount(param1:Boolean = false) : void
      {
         var _loc2_:int = 0;
         if(param1)
         {
            this.type = UIConfig.fudaiType;
         }
         switch(this.type)
         {
            case FudaiType.SONGZI_LAN:
               _loc2_ = StringTool.getBaoXiangItemIdFromType(2);
               break;
            case FudaiType.SONGZI_LV:
               _loc2_ = StringTool.getBaoXiangItemIdFromType(3);
               break;
            case FudaiType.SONGZI_ZI:
               _loc2_ = StringTool.getBaoXiangItemIdFromType(4);
         }
         var _loc3_:ItemData = ItemFactory.IItem2ItemData(API.dataCenter.getItemById(_loc2_,ItemType.getTypeFromId(_loc2_)));
         if(_loc3_)
         {
            this.pineConeIocn.setCellValue(_loc3_);
            this.pineConeIocn.setDataCount(API.dataCenter.isBagExistItem(_loc2_));
         }
         else
         {
            this.pineConeIocn.removeData();
         }
         this.setTestColor();
      }
   }
}

