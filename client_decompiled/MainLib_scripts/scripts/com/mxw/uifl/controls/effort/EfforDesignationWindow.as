package com.mxw.uifl.controls.effort
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.EfforDesignationWindowEvent;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class EfforDesignationWindow extends UIWindow
   {
      
      private static var curTabBtn:MButton3;
      
      private static var totalPage:int;
      
      public static var efforName:String;
      
      private static var curIndex:int = 1;
      
      private static var startIndex:int = 0;
      
      private static var endIndex:int = 3;
      
      private static var type:int = 0;
      
      private static var curPageCount:int = 1;
      
      private var curDesigantion:MLabel;
      
      private var len:int;
      
      private var leftElementBg:Sprite;
      
      private var effor_hp:TextField;
      
      private var winDesigantionCount:MLabel;
      
      private var curDesigantionLable:MLabel;
      
      private var curDesigantionBg:Sprite;
      
      private var typeBtnArr:Array;
      
      private var total:int;
      
      private var useBtn:MButton3;
      
      private var showTypeComboBox:MComboBox;
      
      private var arr:Array;
      
      private var winEfforCount:MLabel;
      
      private var winEfforCountContainer:Sprite;
      
      private var searchList:Array;
      
      private var background_1:Sprite;
      
      private var efforBar:MBar;
      
      private var nextBtn:MPageNextBtnF;
      
      private var winDesigantionComboBox:MComboBox;
      
      private var refurbishBtn:MButton3;
      
      private var winDesignationCountContainer:Sprite;
      
      private var point:int;
      
      private var list:List;
      
      private var perPageShowCountComboBox:MComboBox;
      
      private var beginIndex:int;
      
      private var data:Array;
      
      private var typeBtn1:MButton3;
      
      private var yihuoList:Array;
      
      private var typeBtn3:MButton3;
      
      private var typeBtn4:MButton3;
      
      private var typeBtn5:MButton3;
      
      private var typeBtn2:MButton3;
      
      private var hideBtn:MButton3;
      
      private var line1:Sprite;
      
      private var line2:Sprite;
      
      private var showLable:MLabel;
      
      private var perPageLable:MLabel;
      
      private var desigantionBar:MBar;
      
      private var cellContainerBg:Sprite;
      
      private var everyPageCount:int = 3;
      
      private var previousBtn:MButton3;
      
      private var curPage:MLabel;
      
      private var effor_lijin:TextField;
      
      private var winDesigantionLabel:MLabel;
      
      public function EfforDesignationWindow()
      {
         super(595,417);
         this.init();
         this.newBtn();
         this.initComboBox();
      }
      
      public function getMaxPoint() : int
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc1_:int = 0;
         var _loc2_:Object = this.data;
         var _loc3_:int = 0;
         while(_loc3_ < this.data.length)
         {
            _loc4_ = int(this.data[_loc3_].nodes.length);
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               _loc1_ += this.data[_loc3_].nodes[_loc5_].point;
               _loc5_++;
            }
            _loc3_++;
         }
         return _loc1_;
      }
      
      private function onClickPreBtn(param1:MouseEvent) : void
      {
         if(curPageCount > 1)
         {
            var _loc3_:int = int(curPageCount - 1);
            curPageCount = _loc3_;
            this.requestChengJiuSearch();
         }
      }
      
      private function init() : void
      {
         this.background_1 = new MYellow_background();
         this.background_1.x = 6;
         this.background_1.y = 39;
         this.background_1.width = background.width - 12;
         this.background_1.height = background.height - 43;
         addChild(this.background_1);
         this.leftElementBg = new MPane_background();
         this.leftElementBg.x = 12;
         this.leftElementBg.y = 69;
         this.leftElementBg.width = 123;
         this.leftElementBg.height = 337;
         addChild(this.leftElementBg);
         this.cellContainerBg = new MPane_background();
         this.cellContainerBg.x = 134;
         this.cellContainerBg.y = 69;
         this.cellContainerBg.width = this.background_1.width - this.leftElementBg.width - 10;
         this.cellContainerBg.height = 337;
         addChild(this.cellContainerBg);
         this.curDesigantionBg = new MTextInput_background();
         this.curDesigantionBg.x = 116;
         this.curDesigantionBg.y = 44;
         this.curDesigantionBg.width = 87;
         this.curDesigantionBg.height = 21;
         addChild(this.curDesigantionBg);
         this.curDesigantionLable = BaseUtil.getLabel(CN.DEFFOR_DESINATION_CURRENT,16777215);
         this.setTextFieldXYWH(this.curDesigantionLable,52,46,66,18);
         this.curDesigantion = BaseUtil.getLabel(CN.DEFFOR_DESINATION_CURRENT,16777215);
         this.setTextFieldXYWH(this.curDesigantion,117,46,85,18);
         this.winDesigantionLabel = BaseUtil.getLabel(CN.DEFFOR_DESINATION_WIN,16777215);
         this.setTextFieldXYWH(this.winDesigantionLabel,230,46,66,18);
         this.winDesigantionComboBox = new MComboBox();
         this.winDesigantionComboBox.x = 294;
         this.winDesigantionComboBox.y = this.curDesigantionBg.y;
         this.winDesigantionComboBox.width = 108;
         addChild(this.winDesigantionComboBox);
         this.perPageShowCountComboBox = new MComboBox();
         this.perPageShowCountComboBox.width = 67;
         this.perPageShowCountComboBox.x = this.cellContainerBg.x + 40;
         this.perPageShowCountComboBox.y = this.cellContainerBg.y + this.cellContainerBg.height - this.perPageShowCountComboBox.height - 3;
         addChild(this.perPageShowCountComboBox);
         this.showTypeComboBox = new MComboBox();
         this.showTypeComboBox.width = 77;
         this.showTypeComboBox.x = this.cellContainerBg.x + 161;
         this.showTypeComboBox.y = this.cellContainerBg.y + this.cellContainerBg.height - this.perPageShowCountComboBox.height - 3;
         addChild(this.showTypeComboBox);
         this.line1 = new LineHPicF();
         this.line1.x = 14;
         this.line1.y = 193;
         this.line1.width = 111;
         addChild(this.line1);
         this.line2 = new LineHPicF();
         this.line2.x = 14;
         this.line2.y = 268;
         this.line2.width = 111;
         addChild(this.line2);
         this.winDesigantionCount = BaseUtil.getLabel(CN.DEFFOR_DESINATION_WIN_COUNT,UIConfig.UI_ORANGE);
         this.setTextFieldXYWH(this.winDesigantionCount,25,196,88,18);
         this.winEfforCount = BaseUtil.getLabel(CN.DEFFOR_DESINATION_DEFFOR_WIN_COUNT,UIConfig.UI_ORANGE);
         this.setTextFieldXYWH(this.winEfforCount,25,231,88,18);
         var _loc1_:Box = new Box();
         _loc1_.x = 17;
         _loc1_.y = 271;
         _loc1_.setSize(113,36);
         addChild(_loc1_);
         this.effor_hp = new TextField();
         this.effor_hp.multiline = true;
         this.effor_hp.autoSize = TextFieldAutoSize.LEFT;
         this.effor_hp.filters = BaseUtil.getGlowFilter();
         this.effor_hp.htmlText = CN.DEFFOR_DESINATION_EFFOR_HP;
         this.effor_hp.textColor = 16711680;
         this.effor_hp.width = 113;
         this.effor_hp.height = this.effor_hp.textHeight + 6;
         _loc1_.addContentChild(this.effor_hp);
         var _loc2_:Box = new Box();
         _loc2_.x = 17;
         _loc2_.y = 324;
         _loc2_.setSize(113,36);
         addChild(_loc2_);
         this.effor_lijin = new TextField();
         this.effor_lijin.multiline = true;
         this.effor_lijin.autoSize = TextFieldAutoSize.LEFT;
         this.effor_lijin.filters = BaseUtil.getGlowFilter();
         this.effor_lijin.htmlText = CN.DEFFOR_DESINATION_EFFOR_LIJIN;
         this.effor_lijin.textColor = 16711680;
         this.effor_lijin.width = 113;
         this.effor_lijin.height = this.effor_lijin.textHeight + 6;
         _loc2_.addContentChild(this.effor_lijin);
         this.perPageLable = BaseUtil.getLabel(CN.DEFFOR_DESINATION_PER_PAGE,16777215);
         this.setTextFieldXYWH(this.perPageLable,138,382,38,18);
         this.showLable = BaseUtil.getLabel(CN.DEFFOR_DESINATION_SHOW,16777215);
         this.setTextFieldXYWH(this.showLable,258,382,38,18);
         this.curPage = BaseUtil.getLabel("",16777215);
         this.curPage.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(this.curPage,452,384,45,18);
         var _loc3_:MLabel = BaseUtil.getLabel(CN.DEFFOR_DESINATION_ZIDONG_HUODE,16777215,true);
         this.setTextFieldXYWH(_loc3_,13,378,120,18);
         title = CN.DEFFOR_DESINATION_WINDOW_TITLE;
         this.list = new List();
         this.list.x = 138;
         this.list.y = 74;
         this.list.setStyle("cellRenderer",EffortWindowCell);
         this.list.rowCount = 3;
         this.list.rowHeight = 100;
         this.list.setSize(435,300);
         this.list.verticalScrollPosition = 0;
         this.list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.list.verticalScrollPolicy = ScrollPolicy.ON;
         addChild(this.list);
         this.efforBar = new MBarExpF();
         this.efforBar.label.text = "";
         this.efforBar.width = 107;
         this.efforBar.x = 18;
         this.efforBar.y = 307;
         this.efforBar.setBarStartXToZero();
         addChild(this.efforBar);
         this.desigantionBar = new MBarExpF();
         this.desigantionBar.width = 107;
         this.desigantionBar.x = 18;
         this.desigantionBar.y = 358;
         this.desigantionBar.label.text = "";
         this.desigantionBar.setBarStartXToZero();
         addChild(this.desigantionBar);
         this.winDesignationCountContainer = new Sprite();
         this.winDesignationCountContainer.x = 35;
         this.winDesignationCountContainer.y = 215;
         addChild(this.winDesignationCountContainer);
         this.winEfforCountContainer = new Sprite();
         this.winEfforCountContainer.x = 35;
         this.winEfforCountContainer.y = 250;
         addChild(this.winEfforCountContainer);
         this.yihuoList = [];
         this.searchList = [];
         this.arr = [];
      }
      
      public function setData(param1:int, param2:int, param3:int, param4:Array) : void
      {
         curIndex = param1;
         this.total = param2;
         this.beginIndex = param3;
         this.searchList = param4;
         this.setListData();
      }
      
      private function onClickNextBtn(param1:MouseEvent) : void
      {
         if(curPageCount < totalPage)
         {
            var _loc3_:int = int(curPageCount + 1);
            curPageCount = _loc3_;
            this.requestChengJiuSearch();
         }
      }
      
      private function initComboBox1() : void
      {
         this.winDesigantionComboBox.dataProvider = new DataProvider(this.yihuoList);
         this.winDesigantionComboBox.addEventListener(ListEvent.ITEM_CLICK,this.winComboBoxHandler);
      }
      
      public function setYiwanchengData(param1:Array) : void
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = StringTool.getChengJiuObj(param1[_loc2_].tabid,param1[_loc2_].index);
            if(_loc3_.title != null && _loc3_.title != "" && this.yihuoList.indexOf(_loc3_.title) == -1)
            {
               this.yihuoList.push(_loc3_.title);
               this.arr.push({
                  "tabid":param1[_loc2_].tabid,
                  "index":param1[_loc2_].index
               });
            }
            this.point += _loc3_.point;
            _loc2_++;
         }
         this.len = this.yihuoList.length;
         this.initComboBox1();
         this.setChengHaoCountAndPoint(this.len,this.point);
      }
      
      private function showTypeComboBoxHandler(param1:Event) : void
      {
         var _loc2_:MComboBox = param1.currentTarget as MComboBox;
         type = _loc2_.selectedIndex;
         this.requestChengJiuSearch();
      }
      
      private function setChengHaoCountAndPoint(param1:int, param2:int) : void
      {
         var _loc3_:String = param1.toString();
         var _loc4_:Array = _loc3_.split("");
         while(this.winDesignationCountContainer.numChildren > 0)
         {
            this.winDesignationCountContainer.removeChildAt(0);
         }
         this.winDesignationCountContainer.addChild(this.newSprite(_loc4_));
         var _loc5_:String = param2.toString();
         var _loc6_:Array = _loc5_.split("");
         while(this.winEfforCountContainer.numChildren > 0)
         {
            this.winEfforCountContainer.removeChildAt(0);
         }
         this.winEfforCountContainer.addChild(this.newSprite(_loc6_));
         this.efforBar.setData(param2,this.getMaxPoint());
         this.desigantionBar.setData(param2,this.getMaxPoint());
      }
      
      private function boxChangeHandler(param1:Event) : void
      {
         var _loc2_:MComboBox = param1.currentTarget as MComboBox;
         this.everyPageCount = int(_loc2_.selectedItem.data);
         this.requestChengJiuSearch();
      }
      
      public function requestChengJiuSearch() : void
      {
         this.data = StringTool.getChengJiuTotalObj();
         var _loc1_:int = int(this.data[curIndex - 1].nodes.length);
         startIndex = (curPageCount - 1) * this.everyPageCount;
         endIndex = curPageCount * this.everyPageCount > _loc1_ ? _loc1_ : int(curPageCount * this.everyPageCount);
         var _loc2_:EfforDesignationWindowEvent = new EfforDesignationWindowEvent(EfforDesignationWindowEvent.SEARCH_EFFOR);
         _loc2_.tabid = curIndex;
         _loc2_.startIndex = startIndex + 1;
         _loc2_.endIndex = endIndex + 1;
         _loc2_._tyep = type;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function newSprite(param1:Array) : Sprite
      {
         var _loc5_:Sprite = null;
         var _loc6_:Sprite = null;
         var _loc2_:Sprite = new Sprite();
         var _loc3_:int = 0;
         while(_loc3_ < 5 - param1.length)
         {
            _loc5_ = this.newNum("0");
            _loc5_.x = _loc2_.width;
            _loc2_.addChild(_loc5_);
            _loc3_++;
         }
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc6_ = this.newNum(param1[_loc4_]);
            _loc6_.x = _loc2_.width;
            _loc2_.addChild(_loc6_);
            _loc4_++;
         }
         return _loc2_;
      }
      
      private function onClickHideBtn(param1:MouseEvent) : void
      {
         this.curDesigantion.text = "";
         var _loc2_:EfforDesignationWindowEvent = new EfforDesignationWindowEvent(EfforDesignationWindowEvent.HIDE_DESIGNATION);
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function initComboBox() : void
      {
         this.perPageShowCountComboBox.dataProvider = new DataProvider([3,6,9,12]);
         this.perPageShowCountComboBox.addEventListener(Event.CHANGE,this.boxChangeHandler);
         this.showTypeComboBox.dataProvider = new DataProvider([CN.DEFFOR_DESINATION_SHOW_HAVING,CN.DEFFOR_DESINATION_YIHUO_CHENGJIU,CN.DEFFOR_DESINATION_WEIHUO_CHENGJIU]);
         this.showTypeComboBox.addEventListener(Event.CHANGE,this.showTypeComboBoxHandler);
      }
      
      private function setBtnXYT(param1:MButton3, param2:int, param3:int, param4:String = "Button") : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.text = param4;
         addChild(param1);
      }
      
      private function newBtn() : void
      {
         this.typeBtn1 = new MButtonF();
         this.typeBtn1.width = UIConfig.btn_width_four;
         this.setBtnXYT(this.typeBtn1,39,73,CN.DEFFOR_DESINATION_TYPE_BTN1);
         this.typeBtn1.addEventListener(MouseEvent.CLICK,this.onClickTypeBtn);
         this.typeBtn2 = new MButtonF();
         this.typeBtn2.width = UIConfig.btn_width_four;
         this.setBtnXYT(this.typeBtn2,this.typeBtn1.x,this.typeBtn1.y + this.typeBtn1.height + 2,CN.DEFFOR_DESINATION_TYPE_BTN2);
         this.typeBtn2.addEventListener(MouseEvent.CLICK,this.onClickTypeBtn);
         this.typeBtn3 = new MButtonF();
         this.typeBtn3.width = UIConfig.btn_width_four;
         this.setBtnXYT(this.typeBtn3,this.typeBtn2.x,this.typeBtn2.y + this.typeBtn2.height + 2,CN.DEFFOR_DESINATION_TYPE_BTN3);
         this.typeBtn3.addEventListener(MouseEvent.CLICK,this.onClickTypeBtn);
         this.typeBtn4 = new MButtonF();
         this.typeBtn4.width = UIConfig.btn_width_four;
         this.setBtnXYT(this.typeBtn4,this.typeBtn1.x,this.typeBtn3.y + this.typeBtn3.height + 2,CN.DEFFOR_DESINATION_TYPE_BTN4);
         this.typeBtn4.addEventListener(MouseEvent.CLICK,this.onClickTypeBtn);
         this.typeBtn5 = new MButtonF();
         this.typeBtn5.width = UIConfig.btn_width_four;
         this.setBtnXYT(this.typeBtn5,this.typeBtn1.x,this.typeBtn4.y + this.typeBtn4.height + 2,CN.DEFFOR_DESINATION_TYPE_BTN5);
         this.typeBtn5.addEventListener(MouseEvent.CLICK,this.onClickTypeBtn);
         this.typeBtn1.isScale9Grid = this.typeBtn2.isScale9Grid = this.typeBtn3.isScale9Grid = this.typeBtn4.isScale9Grid = this.typeBtn5.isScale9Grid = false;
         this.typeBtnArr = [this.typeBtn1,this.typeBtn2,this.typeBtn3,this.typeBtn4,this.typeBtn5];
         this.useBtn = new MButtonF();
         this.useBtn.width = UIConfig.btn_width_two;
         this.setBtnXYT(this.useBtn,this.winDesigantionComboBox.x + this.winDesigantionComboBox.width + 25,this.winDesigantionComboBox.y,CN.DEFFOR_DESINATION_USE);
         this.useBtn.addEventListener(MouseEvent.CLICK,this.onClickUseBtn);
         this.hideBtn = new MButtonF();
         this.hideBtn.width = UIConfig.btn_width_two;
         this.setBtnXYT(this.hideBtn,this.useBtn.x + this.useBtn.y + 15,this.useBtn.y,CN.DEFFOR_DESINATION_HIDE);
         this.hideBtn.addEventListener(MouseEvent.CLICK,this.onClickHideBtn);
         this.refurbishBtn = new MButtonF();
         this.refurbishBtn.width = UIConfig.btn_width_two;
         this.setBtnXYT(this.refurbishBtn,380,379,CN.DEFFOR_DESINATION_REFURBISH);
         this.refurbishBtn.addEventListener(MouseEvent.CLICK,this.onClickRefurbishBtn);
         this.previousBtn = new MPagePreBtnF();
         this.previousBtn.x = this.refurbishBtn.x + this.refurbishBtn.width + 24;
         this.previousBtn.y = this.refurbishBtn.y + 5;
         this.previousBtn.addEventListener(MouseEvent.CLICK,this.onClickPreBtn);
         addChild(this.previousBtn);
         this.nextBtn = new MPageNextBtnF();
         this.nextBtn.x = this.previousBtn.x + this.previousBtn.width + 45;
         this.nextBtn.y = this.previousBtn.y;
         this.nextBtn.addEventListener(MouseEvent.CLICK,this.onClickNextBtn);
         addChild(this.nextBtn);
         if(curTabBtn == null)
         {
            curTabBtn = this.typeBtn1;
            this.typeBtn1.selected = true;
         }
         else
         {
            curTabBtn.selected = true;
         }
         efforName = API.dataCenter.curEfforName;
         var _loc1_:String = efforName == null ? "" : efforName;
         this.curDesigantion.text = _loc1_;
         this.data = StringTool.getChengJiuTotalObj();
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int, param6:Boolean = false) : void
      {
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         param1.adjustContent = false;
         param1.mouseEnabled = param6;
         addChild(param1);
      }
      
      private function onClickTypeBtn(param1:MouseEvent) : void
      {
         if(curTabBtn)
         {
            curTabBtn.selected = false;
         }
         var _loc2_:MButton3 = param1.target as MButton3;
         _loc2_.selected = true;
         curTabBtn = _loc2_;
         curPageCount = 1;
         switch(param1.target)
         {
            case this.typeBtn1:
               curIndex = 1;
               break;
            case this.typeBtn2:
               curIndex = 2;
               break;
            case this.typeBtn3:
               curIndex = 3;
               break;
            case this.typeBtn4:
               curIndex = 4;
               break;
            case this.typeBtn5:
               curIndex = 5;
         }
         this.requestChengJiuSearch();
      }
      
      private function onClickUseBtn(param1:MouseEvent) : void
      {
         var _loc3_:EfforDesignationWindowEvent = null;
         var _loc2_:Object = StringTool.getChengJiuObj(this.arr[this.yihuoList.indexOf(this.winDesigantionComboBox.selectedItem.data)].tabid,this.arr[this.yihuoList.indexOf(this.winDesigantionComboBox.selectedItem.data)].index);
         if(this.curDesigantion.text != _loc2_.title && Boolean(_loc2_.title))
         {
            _loc3_ = new EfforDesignationWindowEvent(EfforDesignationWindowEvent.USE_DESIGNATION);
            _loc3_.tabid = this.arr[this.yihuoList.indexOf(this.winDesigantionComboBox.selectedItem.data)].tabid;
            _loc3_.startIndex = this.arr[this.yihuoList.indexOf(this.winDesigantionComboBox.selectedItem.data)].index;
            EventManager.dispatchEvent(_loc3_);
         }
      }
      
      private function winComboBoxHandler(param1:Event) : void
      {
         this.useBtn.enabled = true;
      }
      
      public function setYiwanchengEffor(param1:int, param2:int) : void
      {
         var _loc3_:Object = StringTool.getChengJiuObj(param1,param2);
         if(_loc3_.title != null && _loc3_.title != "" && this.yihuoList.indexOf(_loc3_.title) == -1)
         {
            this.yihuoList.push(_loc3_.title);
            this.arr.push({
               "tabid":param1,
               "index":param2
            });
            this.len += 1;
         }
         this.point += _loc3_.point;
         this.initComboBox1();
         this.setChengHaoCountAndPoint(this.len,this.point);
      }
      
      private function newNum(param1:String) : Sprite
      {
         var _loc2_:Sprite = null;
         switch(param1)
         {
            case "0":
               _loc2_ = new Number0F();
               break;
            case "1":
               _loc2_ = new Number1F();
               break;
            case "2":
               _loc2_ = new Number2F();
               break;
            case "3":
               _loc2_ = new Number3F();
               break;
            case "4":
               _loc2_ = new Number4F();
               break;
            case "5":
               _loc2_ = new Number5F();
               break;
            case "6":
               _loc2_ = new Number6F();
               break;
            case "7":
               _loc2_ = new Number7F();
               break;
            case "8":
               _loc2_ = new Number8F();
               break;
            case "9":
               _loc2_ = new Number9F();
         }
         return _loc2_;
      }
      
      private function currentPage() : void
      {
         var _loc1_:int = 0;
         if(type == 0)
         {
            _loc1_ = int(this.data[curIndex - 1].nodes.length);
         }
         else
         {
            _loc1_ = int(this.searchList.length);
         }
         totalPage = Math.ceil(this.total / this.everyPageCount);
         curPageCount = Math.ceil(this.beginIndex / this.everyPageCount);
         if(totalPage > 0)
         {
            this.curPage.text = curPageCount + "/" + totalPage;
         }
         else
         {
            this.curPage.text = "";
         }
      }
      
      public function requestChengJiuGainedList() : void
      {
         this.winDesigantionComboBox.selectedIndex = -1;
         var _loc1_:EfforDesignationWindowEvent = new EfforDesignationWindowEvent(EfforDesignationWindowEvent.YIWANCHENG_EFFOR);
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function setListData() : void
      {
         var _loc5_:Object = null;
         this.currentPage();
         var _loc1_:int = int(this.searchList.length);
         var _loc2_:Array = new Array();
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc5_ = new Object();
            _loc5_.data = StringTool.getChengJiuObj(curIndex,this.searchList[_loc3_].index);
            _loc5_.curJindu = this.searchList[_loc3_].value;
            _loc2_.push(_loc5_);
            _loc3_++;
         }
         var _loc4_:DataProvider = new DataProvider(_loc2_);
         this.list.dataProvider = _loc4_;
         this.list.selectedIndex = 0;
         this.list.verticalScrollPosition = 0;
      }
      
      public function setUseEfforName(param1:String) : void
      {
         efforName = param1;
         this.curDesigantion.text = efforName;
      }
      
      private function onClickRefurbishBtn(param1:MouseEvent) : void
      {
         this.requestChengJiuSearch();
      }
   }
}

