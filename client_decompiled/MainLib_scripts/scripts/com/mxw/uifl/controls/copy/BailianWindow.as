package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.pve.PveEnterItem;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class BailianWindow extends UIWindow
   {
      
      private var maxLevel:int;
      
      private var cellContaier:Sprite;
      
      private var bg2:Sprite;
      
      private var bg3:Sprite;
      
      private var pointLable:MLabel;
      
      private var _pveDat:Object;
      
      private var yulizhiSayTf:MLabel;
      
      private var cellArr:Array;
      
      private var pointTf:TextField;
      
      private var data:*;
      
      private var _promptLabel:MLabel;
      
      private var _pveLevelArr:Array;
      
      private var sayTf:MLabel;
      
      private var _yizhiBtn:MButton3;
      
      private var _line:Sprite;
      
      private var rowCount:int = 5;
      
      private var scrollPaneCell:ScrollPane;
      
      private var hgap:int = 10;
      
      private var selectState:Sprite;
      
      public function BailianWindow()
      {
         super(500,426);
         this.init();
      }
      
      private function onClickYizhiBtn(param1:MouseEvent) : void
      {
         if(!SwitchController.showYiZhiPackWindow())
         {
            this.onCloseBtnClick(null);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc3_:DisplayObject = null;
         var _loc2_:int = 0;
         while(_loc2_ < this.cellArr.length)
         {
            this.cellArr[_loc2_].removeData();
            _loc2_++;
         }
         while(this.cellContaier.numChildren > 0)
         {
            _loc3_ = this.cellContaier.getChildAt(0);
            this.cellContaier.removeChild(_loc3_);
            _loc3_ = null;
         }
         super.onCloseBtnClick(param1);
      }
      
      private function onDoubleClickItem(param1:MSpriteEvent) : void
      {
         this.onClickItem(param1);
      }
      
      private function init() : void
      {
         this.bg2 = new MYellow_background();
         this.bg2.x = 5;
         this.bg2.y = 39;
         this.bg2.width = background.width - 12;
         this.bg2.height = background.height - 45;
         addChild(this.bg2);
         title = CN.BAILIAN_WINDOW_TITLE;
         this.cellArr = [];
         this._pveLevelArr = [];
         this.sayTf = BaseUtil.getLabel(LangUtil.get("BAILIAN_WINDOW_XIAOHAO_JINGHUA"),16777215,true);
         this.sayTf.adjustContent = false;
         this.sayTf.x = 11;
         this.sayTf.y = this.bg2.y;
         this.sayTf.width = this.bg2.width - 10;
         this.sayTf.height = 18;
         addChild(this.sayTf);
         this.bg3 = new MPane_background();
         this.bg3.x = 11;
         this.bg3.y = this.sayTf.y + this.sayTf.height + 1;
         this.bg3.width = this.bg2.width - 10;
         this.bg3.height = 336;
         addChild(this.bg3);
         this.cellContaier = new Sprite();
         this.scrollPaneCell = new ScrollPane();
         this.scrollPaneCell.x = this.bg3.x;
         this.scrollPaneCell.y = this.bg3.y;
         this.scrollPaneCell.width = this.bg3.width;
         this.scrollPaneCell.height = this.bg3.height;
         this.scrollPaneCell.source = this.cellContaier;
         this.scrollPaneCell.verticalScrollPolicy = ScrollPolicy.ON;
         this.scrollPaneCell.horizontalScrollPolicy = ScrollPolicy.OFF;
         addChild(this.scrollPaneCell);
         this.pointLable = BaseUtil.getLabel(LangUtil.get("BAILIAN_WINDOW_YUELI"),16773120);
         this.pointLable.adjustContent = false;
         this.pointLable.x = 11;
         this.pointLable.y = this.scrollPaneCell.y + this.scrollPaneCell.height - 1;
         this.pointLable.width = 37;
         this.pointLable.height = 18;
         this.pointLable.align = TextFieldAutoSize.LEFT;
         addChild(this.pointLable);
         var _loc1_:DisplayObject = new UISwfMovieClipAgent("UISwf_yizhi_yuli",true).mcIgnoreLoading;
         _loc1_.x = this.pointLable.x + this.pointLable.textWidth + 2;
         _loc1_.y = this.pointLable.y + 5;
         addChild(_loc1_);
         this.pointTf = new TextField();
         this.pointTf.x = _loc1_.x + 20;
         this.pointTf.y = this.pointLable.y + 2;
         this.pointTf.width = 80;
         this.pointTf.height = 18;
         this.pointTf.autoSize = TextFieldAutoSize.LEFT;
         this.pointTf.mouseEnabled = this.pointTf.selectable = false;
         this.pointTf.filters = BaseUtil.getGlowFilter();
         this.pointTf.htmlText = "<font color=\"#ffffff\"></font>";
         addChild(this.pointTf);
         this._yizhiBtn = new MButtonF();
         this._yizhiBtn.text = LangUtil.get("BAILIANWINDOW_YIAHI_BTN_TEXT");
         this._yizhiBtn.isScale9Grid = false;
         this._yizhiBtn.width = UIConfig.btn_width_four;
         this._yizhiBtn.addEventListener(MouseEvent.CLICK,this.onClickYizhiBtn);
         this._yizhiBtn.isDelay = true;
         this._yizhiBtn.x = this.bg3.x + this.bg3.width - this._yizhiBtn.width - 20;
         this._yizhiBtn.y = this.bg3.y + this.bg3.height;
         addChild(this._yizhiBtn);
         this.yulizhiSayTf = BaseUtil.getLabel("",16777215,true);
         this.yulizhiSayTf.width = 150;
         this.yulizhiSayTf.height = 18;
         this.yulizhiSayTf.mouseEnabled = false;
         this.yulizhiSayTf.adjustContent = false;
         addChild(this.yulizhiSayTf);
         this.selectState = new MSelected_background1();
         this.selectState.width = 159;
         this.selectState.height = 68;
         this.selectState.mouseEnabled = false;
         this.selectState.visible = false;
         this._promptLabel = BaseUtil.getLabel("",UIConfig.UI_RED);
         this._promptLabel.adjustContent = false;
         this._promptLabel.width = _width;
         this._promptLabel.align = "center";
         this._promptLabel.fontSize = 14;
         this._promptLabel.bold = true;
         addChild(this._promptLabel);
         this._promptLabel.visible = false;
      }
      
      private function setYizhiSayTf() : void
      {
         if(this._yizhiBtn.visible)
         {
            this.yulizhiSayTf.htmlText = LangUtil.get("BAILIANWINDOW_YIZHITF_TEXT_1");
         }
         else
         {
            this.yulizhiSayTf.htmlText = CN.replaceString(LangUtil.get("BAILIANWINDOW_YIZHITF_TEXT_2"),YiZhiManager.LIMIT_LEVEL);
         }
         this.yulizhiSayTf.x = this._yizhiBtn.visible ? this._yizhiBtn.x - this.yulizhiSayTf.textWidth - 10 : this.bg2.x + this.bg2.width - this.yulizhiSayTf.textWidth - 15;
         this.yulizhiSayTf.y = this.pointLable.y;
      }
      
      private function initCell() : void
      {
         var _loc4_:Object = null;
         var _loc5_:BailianCell = null;
         var _loc1_:int = 0;
         var _loc2_:int = 5;
         var _loc3_:Object = ImgUtil.getImg(ImgType.Pve,"level");
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = new BailianCell();
            _loc5_.x = 84 * (_loc1_ % this.rowCount) + this.hgap * (_loc1_ % this.rowCount);
            if(int(_loc1_ % this.rowCount) == 0)
            {
               if(_loc1_ > 0)
               {
                  this._line = new LineHPicF();
                  this._line.x = 0;
                  this._line.y = _loc2_ + 96 + 8;
                  this._line.width = this.scrollPaneCell.width;
                  this._line.height = 2;
                  this.cellContaier.addChild(this._line);
                  _loc2_ = this._line.y + this._line.height + 8;
               }
            }
            _loc5_.y = _loc2_;
            _loc5_.doubleClickEnabled = true;
            _loc5_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onClickItem);
            _loc5_.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onDoubleClickItem);
            this.cellContaier.addChild(_loc5_);
            this.cellArr.push(_loc5_);
            _loc1_++;
         }
         this.scrollPaneCell.verticalScrollPosition = 0;
         this.scrollPaneCell.update();
      }
      
      private function onClickItem(param1:MSpriteEvent) : void
      {
         var _loc2_:BailianCell = param1.target as BailianCell;
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToClickItem,_loc2_);
         }
         else
         {
            this.sureToClickItem(_loc2_);
         }
      }
      
      override public function initWindow() : void
      {
         this.getPveData();
         this.initCell();
         this.cellContaier.addChild(this.selectState);
         this.updateYiZhiButtonVisible();
         this.setData();
      }
      
      public function sureToClickItem(param1:BailianCell) : void
      {
         if(!param1.lack)
         {
            API.client.requestPveEnter(param1.level);
         }
      }
      
      private function setCellData() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this.data)
         {
            this.maxLevel = this.data.maxLevel;
            _loc2_ = 0;
            while(_loc2_ < this._pveLevelArr.length)
            {
               if(API.dataCenter.stats.level >= this._pveDat.common.reqLevel)
               {
                  if(this.maxLevel == 0)
                  {
                     BailianCell(this.cellArr[0]).lack = false;
                  }
                  else if(this.maxLevel + 1 > _loc2_)
                  {
                     BailianCell(this.cellArr[_loc2_]).lack = false;
                  }
               }
               _loc1_ = _loc2_ + 1;
               BailianCell(this.cellArr[_loc2_]).setValue(this._pveLevelArr[_loc2_],_loc1_);
               _loc2_++;
            }
            this.pointTf.htmlText = "<font color=\"#ffffff\">" + this.data.point + "</font>";
         }
         this.scrollPaneCell.verticalScrollPosition = 0;
         this.scrollPaneCell.update();
      }
      
      public function updatePveEnterInfo() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(this.data)
         {
            _loc1_ = UIConfig.bailianEnterInfoList;
            _loc2_ = int(_loc1_.length);
            _loc3_ = int(this.cellArr.length);
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               _loc5_ = 0;
               while(_loc5_ < _loc3_)
               {
                  if(BailianCell(this.cellArr[_loc5_]).level == PveEnterItem(_loc1_[_loc4_]).level)
                  {
                     BailianCell(this.cellArr[_loc5_]).setFilters(PveEnterItem(_loc1_[_loc4_]).canEnter);
                  }
                  _loc5_++;
               }
               _loc4_++;
            }
         }
      }
      
      private function getPveData() : void
      {
         var _loc1_:Object = null;
         this._pveDat = StringTool.getPveData();
         for each(_loc1_ in this._pveDat.level)
         {
            this._pveLevelArr.push(_loc1_);
         }
      }
      
      public function setData(param1:Object = null) : void
      {
         var _loc2_:TextField = null;
         if(API.dataCenter.stats.level < YiZhiManager.LIMIT_LEVEL)
         {
            _loc2_ = new TextField();
            _loc2_.htmlText = CN.replaceString(LangUtil.get("BAILIANWINDOW_YIZHITF_TEXT_2"),YiZhiManager.LIMIT_LEVEL);
            this._promptLabel.text = _loc2_.text;
            this._promptLabel.setPosition(0,(_height - 20) / 2);
            this._promptLabel.visible = true;
            this.scrollPaneCell.visible = false;
            return;
         }
         this._promptLabel.visible = false;
         this.scrollPaneCell.visible = true;
         this.data = param1;
         this.setCellData();
         this.updatePveEnterInfo();
      }
      
      public function updateYiZhiButtonVisible() : void
      {
         if(API.dataCenter.stats.level < YiZhiManager.LIMIT_LEVEL)
         {
            this._yizhiBtn.visible = false;
         }
         else
         {
            this._yizhiBtn.visible = true;
         }
         this.setYizhiSayTf();
      }
   }
}

