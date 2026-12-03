package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.ISelectPlayerWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.SelectPlayerWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   
   public class SelectPlayerWindow extends MWindow implements ISelectPlayerWindow
   {
      
      public var cancelBtn:MButton3;
      
      private var schoolTf:MLabel;
      
      public var selectDatumBtn:MButton3;
      
      private var selectResultTf:MLabel;
      
      private var playerName:TextField;
      
      public var searchType:int;
      
      private var levelTf:MLabel;
      
      public var searchBtn:MButton3;
      
      private var cellArr:Array;
      
      private var mohuChaxunTf:MLabel;
      
      private var data:Array;
      
      public var currentPage:TextField;
      
      private const pageSize:int = 5;
      
      private var cellContainer:Sprite;
      
      public var multifunctionalBtn:MButton3;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var playerNameLabel:MLabel;
      
      private var handler:Function;
      
      private var _cruPage:int;
      
      private var playerId:int;
      
      private var btnArray:Array;
      
      private var curSelectCell:Sprite;
      
      private var curCharName:String;
      
      public var lastBtn:MButton3;
      
      private var curCharObj:Object;
      
      public var nextBtn:MButton3;
      
      private var nameTf:MLabel;
      
      private var handlerRight:Function;
      
      private var sumPage:int;
      
      public function SelectPlayerWindow()
      {
         super();
         this.init();
         this.setupMouseEvents();
      }
      
      public function destroy() : void
      {
         this.data = null;
         this.curCharName = null;
         this._cruPage = 0;
         this.playerId = 0;
         this.currentPage.text = "";
         this.curSelectCell.visible = false;
         while(this.cellContainer.numChildren > 0)
         {
            this.cellContainer.removeChildAt(this.cellContainer.numChildren - 1);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.remove();
      }
      
      public function setCancelBtnText(param1:String) : void
      {
         this.cancelBtn.text = param1;
      }
      
      public function setMultifunctionalBtnText(param1:String) : void
      {
         this.multifunctionalBtn.text = param1;
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newBtn();
         title = CN.SELCET_PLAYER_WINDOW_TITLE;
         this.playerNameLabel = BaseUtil.getLabel(CN.PLAYER_NAME,16777215,true);
         this.playerNameLabel.align = TextFieldAutoSize.RIGHT;
         this.setLabel(this.playerNameLabel,11,36,78,18);
         this.playerName = new TextField();
         this.playerName.type = TextFieldType.INPUT;
         this.playerName.x = 91;
         this.playerName.y = 37;
         this.playerName.width = 99;
         this.playerName.height = 18;
         this.playerName.textColor = 16777215;
         addChild(this.playerName);
         this.currentPage = new TextField();
         this.currentPage.x = 211;
         this.currentPage.y = 224;
         this.currentPage.width = 34;
         this.currentPage.height = 18;
         this.currentPage.textColor = 16777215;
         this.currentPage.autoSize = TextFieldAutoSize.CENTER;
         this.currentPage.mouseEnabled = this.currentPage.selectable = false;
         addChild(this.currentPage);
         this.currentPage.text = "";
         this.curSelectCell.visible = this.curSelectCell.mouseEnabled = false;
         this.selectResultTf = BaseUtil.getLabel(CN.SEARCH_RESULTS,16777215);
         this.setLabel(this.selectResultTf,11,64,263,18);
         this.nameTf = BaseUtil.getLabel(CN.GAME_PLAYER_NAME,16777215);
         this.nameTf.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.nameTf,13,85,132,18);
         this.levelTf = BaseUtil.getLabel(CN.CHARACTOR_LEVEL,16777215);
         this.levelTf.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.levelTf,150,85,51,18);
         this.schoolTf = BaseUtil.getLabel(CN.CHARACTOR_JOB,16777215);
         this.schoolTf.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.schoolTf,206,85,51,18);
         this.mohuChaxunTf = BaseUtil.getLabel(CN.SEARCH_MOHU,16748800);
         this.mohuChaxunTf.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.mohuChaxunTf,11,223,182,18);
         this.btnArray = [];
         this.data = [];
         this.cellContainer = new Sprite();
         this.cellContainer.x = 12;
         this.cellContainer.y = 108;
         addChild(this.cellContainer);
      }
      
      private function onClickCancelBtn(param1:MouseEvent) : void
      {
         if(this.curCharName != null || this.curCharName != "")
         {
            if(this.handlerRight != null)
            {
               this.handlerRight(this.playerId);
            }
            else
            {
               this.remove();
            }
         }
         else
         {
            this.remove();
         }
      }
      
      public function bactHandlerRight(param1:Function) : void
      {
         this.handlerRight = param1;
      }
      
      public function setPage(param1:int) : void
      {
         this.sumPage = Math.ceil(param1 / this.pageSize);
         this._cruPage = 1;
         this.currentPage.text = "" + this._cruPage + "/" + this.sumPage;
      }
      
      private function onClickMultifunctionalBtn(param1:MouseEvent) : void
      {
         if(this.curCharObj)
         {
            if(this.handler != null)
            {
               this.handler(this.curCharObj);
            }
         }
      }
      
      private function newBtn() : void
      {
         this.searchBtn = new MButtonF();
         this.setBtnXYWH(this.searchBtn,207,36,UIConfig.btn_width_two,CN.TROOP_SEARCH_BTN);
         this.selectDatumBtn = new MButtonF();
         this.selectDatumBtn.enabled = false;
         this.setBtnXYWH(this.selectDatumBtn,26,251,UIConfig.btn_width_four,CN.TROOP_SHOW_CHAR_INFO_BTN);
         this.multifunctionalBtn = new MButtonF();
         this.multifunctionalBtn.enabled = false;
         this.setBtnXYWH(this.multifunctionalBtn,116,251,UIConfig.btn_width_four,CN.MULTIFUNCTIONAL);
         this.cancelBtn = new MButtonF();
         this.setBtnXYWH(this.cancelBtn,201,251,UIConfig.btn_width_four,CN.COMMON_CANCEL);
         this.lastBtn = new MPagePreBtnF();
         this.lastBtn.x = 194;
         this.lastBtn.y = 223;
         addChild(this.lastBtn);
         this.nextBtn = new MPageNextBtnF();
         this.nextBtn.x = 244;
         this.nextBtn.y = 223;
         addChild(this.nextBtn);
      }
      
      private function initCellCount(param1:Array) : void
      {
         var _loc3_:SelectPlayerWindowCell = null;
         this.cellArr = [];
         var _loc2_:int = param1.length > 5 ? 5 : int(param1.length);
         while(this.cellContainer.numChildren > 0)
         {
            this.cellContainer.removeChildAt(this.cellContainer.numChildren - 1);
         }
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc3_ = new SelectPlayerWindowCell();
            _loc3_.x = 0;
            _loc3_.y = _loc3_.height * _loc4_ + _loc4_ * 2;
            _loc3_.setCellValue(param1[_loc4_]);
            this.cellContainer.addChild(_loc3_);
            _loc3_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onClickCell);
            this.cellArr.push(_loc3_);
            _loc4_++;
         }
         this.curSelectCell.x = this.cellArr[0].x;
         this.curSelectCell.y = this.cellArr[0].y;
         this.playerId = param1[0].charId;
         this.curCharName = param1[0].charName;
         this.curCharObj = param1[0];
         this.cellContainer.addChild(this.curSelectCell);
      }
      
      public function remove() : void
      {
         if(parent)
         {
            this.parent.removeChild(this);
         }
         if(isDestroy)
         {
            API.ui.content.destroyUIWindow(windowName);
         }
         if(API.ui.content.shuangxiuWindow)
         {
            API.ui.content.shuangxiuWindow.onCloseBtnClick(null);
         }
         this.playerName.text = "";
         this.handler = null;
         this.destroy();
      }
      
      protected function onClickSearchBtn(param1:MouseEvent) : void
      {
         var _loc2_:SelectPlayerWindowEvent = new SelectPlayerWindowEvent(SelectPlayerWindowEvent.SELECT_PLAYER);
         _loc2_.playerName = this.playerName.text;
         _loc2_.searchType = this.searchType;
         EventManager.dispatchEvent(_loc2_);
         this.destroy();
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function onClickNextBtn(param1:MouseEvent) : void
      {
         var _loc2_:Array = null;
         if(this.sumPage > this._cruPage)
         {
            ++this._cruPage;
            this.currentPage.text = "" + this._cruPage + "/" + this.sumPage;
            _loc2_ = this.sliceArr(this._cruPage);
            this.initCellCount(_loc2_);
         }
      }
      
      private function setBtnXYWH(param1:MButton3, param2:int, param3:int, param4:int, param5:String) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.text = param5;
         addChild(param1);
      }
      
      private function onClickInputTf(param1:MouseEvent) : void
      {
         API.stage.focus = this.playerName;
      }
      
      private function onClickSelectDatumBtn(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(this.playerId);
      }
      
      public function setData(param1:Array) : void
      {
         if(param1.length > 0)
         {
            this.curSelectCell.visible = true;
            this.multifunctionalBtn.enabled = true;
            this.selectDatumBtn.enabled = true;
            this.data = param1;
            this.initCellCount(param1);
            this.setPage(param1.length);
         }
         else
         {
            this.multifunctionalBtn.enabled = false;
            this.selectDatumBtn.enabled = false;
         }
      }
      
      public function bactHandler(param1:Function) : void
      {
         this.handler = param1;
      }
      
      private function onClickCell(param1:MSpriteEvent) : void
      {
         this.curSelectCell.x = param1.target.x;
         this.curSelectCell.y = param1.target.y;
         this.curCharObj = param1.target.getCellValue();
         this.curCharName = param1.target.getCellValue().charName;
         this.playerId = param1.target.getCellValue().charId;
      }
      
      private function newBackground() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         background = new MWindowSmall_background();
         background.width = 292;
         background.height = 279;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 30;
         this.background2.width = background.width - 12;
         this.background2.height = 215;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 10;
         this.background3.y = 83;
         this.background3.width = this.background2.width - 10;
         this.background3.height = 142;
         addChild(this.background3);
         _loc1_ = new MTextInput_background();
         _loc1_.x = 88;
         _loc1_.y = 36;
         _loc1_.width = 102;
         addChild(_loc1_);
         _loc2_ = new LineHPicF();
         _loc2_.x = 14;
         _loc2_.y = 60;
         _loc2_.width = 252;
         _loc2_.height = 2;
         addChild(_loc2_);
         _loc3_ = new TableSeparatorLineF();
         _loc3_.x = 148;
         _loc3_.y = 84;
         _loc3_.width = 2;
         _loc3_.height = 20;
         addChild(_loc3_);
         _loc4_ = new TableSeparatorLineF();
         _loc4_.x = 204;
         _loc4_.y = 84;
         _loc4_.width = 2;
         _loc4_.height = 20;
         addChild(_loc4_);
         _loc5_ = new LineHPicF();
         _loc5_.x = 14;
         _loc5_.y = 104;
         _loc5_.width = 252;
         _loc5_.height = 2;
         addChild(_loc5_);
         this.curSelectCell = new MSelected_background1();
         this.curSelectCell.x = 12;
         this.curSelectCell.y = 108;
         this.curSelectCell.width = 265;
         this.curSelectCell.height = 19;
         addChild(this.curSelectCell);
      }
      
      private function sliceArr(param1:int) : Array
      {
         var _loc2_:int = (param1 - 1) * this.pageSize;
         var _loc3_:int = this.data.length > _loc2_ + this.pageSize ? int(_loc2_ + this.pageSize) : int(this.data.length);
         return this.data.slice(_loc2_,_loc3_);
      }
      
      private function setupMouseEvents() : void
      {
         this.nextBtn.addEventListener(MouseEvent.CLICK,this.onClickNextBtn);
         this.lastBtn.addEventListener(MouseEvent.CLICK,this.onClicklastBtn);
         this.searchBtn.addEventListener(MouseEvent.CLICK,this.onClickSearchBtn);
         this.selectDatumBtn.addEventListener(MouseEvent.CLICK,this.onClickSelectDatumBtn);
         this.multifunctionalBtn.addEventListener(MouseEvent.CLICK,this.onClickMultifunctionalBtn);
         this.cancelBtn.addEventListener(MouseEvent.CLICK,this.onClickCancelBtn);
      }
      
      private function onClicklastBtn(param1:MouseEvent) : void
      {
         var _loc2_:Array = null;
         if(this._cruPage > 1)
         {
            --this._cruPage;
            this.currentPage.text = "" + this._cruPage + "/" + this.sumPage;
            _loc2_ = this.sliceArr(this._cruPage);
            this.initCellCount(_loc2_);
         }
      }
      
      public function setEnabledBtn() : void
      {
         this.multifunctionalBtn.enabled = true;
         if(this.cellContainer.numChildren > 0)
         {
            this.cancelBtn.enabled = true;
         }
         else
         {
            this.cancelBtn.enabled = false;
         }
      }
   }
}

