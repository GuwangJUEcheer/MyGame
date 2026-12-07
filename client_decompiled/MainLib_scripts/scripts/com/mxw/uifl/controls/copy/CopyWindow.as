package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.chat.NoticeMidWindow;
   import com.mxw.uifl.controls.GuideTipPane;
   import com.mxw.uifl.events.CopyWindowEvent;
   import fl.containers.ScrollPane;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class CopyWindow extends UIWindow
   {
      
      private var container:Sprite;
      
      private var data_dat:Array;
      
      private var mcheckBox:MCheckBox;
      
      public var fubenLingWindow:FubenLingWindow;
      
      private var _arrTime:Array = [];
      
      private var list:List;
      
      private var tipPane:GuideTipPane;
      
      private var data:Array;
      
      private var singleModeCopyWindow:SingleModeCopyWindow;
      
      private var copySay:TextField;
      
      private var tongGuanJiangli:TextField;
      
      private var _totalCount:int;
      
      private var starContainer:Sprite;
      
      private var come_in_fubenlingBtn:MButton3;
      
      private var starCount:Number = 3.5;
      
      private var scrollPaneShop:ScrollPane;
      
      private var copyId:int = -1;
      
      private var copyFinishWindow:CopyFinishWindow;
      
      public function CopyWindow()
      {
         super(570,283);
         this.init();
      }
      
      private function getSingleData(param1:int) : Object
      {
         var _loc2_:int = int(this.data_dat.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this.data_dat[_loc3_].id == param1)
            {
               return this.data_dat[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
      
      public function destroyWindow() : void
      {
         if(this.singleModeCopyWindow)
         {
            if(this.singleModeCopyWindow.parent)
            {
               this.singleModeCopyWindow.parent.removeChild(this.singleModeCopyWindow);
               this.singleModeCopyWindow = null;
            }
         }
         if(this.tipPane)
         {
            if(this.tipPane.parent)
            {
               this.tipPane.parent.removeChild(this.tipPane);
               this.tipPane = null;
            }
         }
      }
      
      public function startSingleMode(param1:int, param2:int, param3:int) : void
      {
      }
      
      private function get copyLevel() : int
      {
         var _loc1_:Object = StringTool.getFuBenObj(this.copyId);
         return _loc1_.reqLevel;
      }
      
      public function showCopyFinishWindow(param1:int) : void
      {
      }
      
      private function init() : void
      {
         var _loc3_:Sprite = null;
         var _loc13_:Sprite = null;
         var _loc1_:Sprite = new MYellow_background();
         this.setChildXYHW(_loc1_,6,39,background.width - 12,background.height - 43);
         addChild(_loc1_);
         var _loc2_:Sprite = new MPane_background();
         this.setChildXYHW(_loc2_,11,43,313,204);
         addChild(_loc2_);
         _loc3_ = new MPane_background();
         this.setChildXYHW(_loc3_,_loc2_.x + _loc2_.width + 1,43,235,229);
         addChild(_loc3_);
         var _loc4_:Sprite = new ListSeparator_background();
         this.setChildXYHW(_loc4_,13,43,305,24);
         addChild(_loc4_);
         title = CN.COPY_WINDOW_TITLE;
         var _loc5_:MLabel = BaseUtil.getLabel(CN.COPY_NAME,16565145);
         _loc5_.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(_loc5_,12,45,124,18);
         var _loc6_:MLabel = BaseUtil.getLabel(LangUtil.get("PETWINDOW_LEVEL"),16565145);
         _loc6_.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(_loc6_,147,45,36,18);
         var _loc7_:MLabel = BaseUtil.getLabel(LangUtil.get("TROOP_TITLE"),16565145);
         _loc7_.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(_loc7_,202,45,36,18);
         var _loc8_:MLabel = BaseUtil.getLabel(LangUtil.get("COPYWINDOW_COUNT"),16565145);
         _loc8_.align = TextFieldAutoSize.CENTER;
         this.setTextFieldXYWH(_loc8_,257,45,36,18);
         var _loc9_:TableSeparatorLineF = new TableSeparatorLineF();
         this.setChildXYHW(_loc9_,140,45,2,20);
         var _loc10_:TableSeparatorLineF = new TableSeparatorLineF();
         this.setChildXYHW(_loc10_,191,45,2,20);
         var _loc11_:TableSeparatorLineF = new TableSeparatorLineF();
         this.setChildXYHW(_loc11_,242,45,2,20);
         var _loc12_:MLabel = BaseUtil.getLabel(CN.COPY_MEED,UIConfig.UI_ORANGE);
         _loc12_.mouseEnabled = false;
         _loc12_.adjustContent = false;
         _loc12_.align = TextFieldAutoSize.LEFT;
         _loc12_.x = _loc3_.x + 3;
         _loc12_.y = 43;
         _loc12_.width = _loc3_.width;
         _loc12_.height = 18;
         addChild(_loc12_);
         _loc13_ = new LineHPicF();
         _loc13_.x = _loc3_.x + 3;
         _loc13_.y = 90;
         _loc13_.width = 225;
         addChild(_loc13_);
         this.starContainer = new Sprite();
         this.starContainer.x = _loc3_.x + 34;
         this.starContainer.y = 67;
         addChild(this.starContainer);
         this.container = new Sprite();
         this.scrollPaneShop = new ScrollPane();
         this.scrollPaneShop.x = _loc3_.x + 3;
         this.scrollPaneShop.y = 96;
         this.scrollPaneShop.width = 224;
         this.scrollPaneShop.height = 142;
         this.scrollPaneShop.source = this.container;
         this.scrollPaneShop.verticalScrollPolicy = ScrollPolicy.ON;
         this.scrollPaneShop.horizontalScrollPolicy = ScrollPolicy.OFF;
         addChild(this.scrollPaneShop);
         this.scrollPaneShop.update();
         var _loc14_:MLabel = BaseUtil.getLabel(CN.COPY_TONGGUAN_JIANGLI,UIConfig.UI_ORANGE);
         _loc14_.mouseEnabled = false;
         _loc14_.adjustContent = false;
         _loc14_.x = 3;
         _loc14_.y = -2;
         _loc14_.width = 76;
         _loc14_.height = 18;
         _loc14_.align = TextFieldAutoSize.LEFT;
         this.container.addChild(_loc14_);
         this.tongGuanJiangli = new TextField();
         this.tongGuanJiangli.x = 20;
         this.tongGuanJiangli.y = 17;
         this.tongGuanJiangli.width = 170;
         this.tongGuanJiangli.height = 35;
         this.tongGuanJiangli.mouseEnabled = false;
         this.tongGuanJiangli.wordWrap = true;
         this.tongGuanJiangli.multiline = true;
         this.tongGuanJiangli.htmlText = CN.COPY_TONGGUAN_JIANGLI_TEXT;
         this.tongGuanJiangli.textColor = UIConfig.UI_GREEN;
         this.tongGuanJiangli.filters = BaseUtil.getGlowFilter();
         this.tongGuanJiangli.autoSize = TextFieldAutoSize.LEFT;
         this.container.addChild(this.tongGuanJiangli);
         this.copySay = new TextField();
         this.copySay.x = 3;
         this.copySay.y = 53;
         this.copySay.width = 200;
         this.copySay.mouseEnabled = false;
         this.copySay.wordWrap = true;
         this.copySay.multiline = true;
         this.copySay.htmlText = CN.COPY_SAY;
         this.copySay.filters = BaseUtil.getGlowFilter();
         this.copySay.autoSize = TextFieldAutoSize.LEFT;
         this.container.addChild(this.copySay);
         this.mcheckBox = new MCheckBoxF();
         this.mcheckBox.x = 15;
         this.mcheckBox.y = 249;
         this.mcheckBox.text = CN.COPY_MCHECK;
         this.mcheckBox.textColor = UIConfig.UI_YELLOW;
         this.mcheckBox.addEventListener(MouseEvent.CLICK,this.onClickCheckBox);
         addChild(this.mcheckBox);
         var _loc15_:MButton3 = new MButtonF();
         _loc15_.x = 190;
         _loc15_.y = 249;
         _loc15_.isScale9Grid = false;
         _loc15_.width = UIConfig.btn_width_seven;
         _loc15_.text = CN.COPY_PAIHANG;
         _loc15_.visible = false;
         addChild(_loc15_);
         var _loc16_:MButton3 = new MButtonF();
         _loc16_.x = 330;
         _loc16_.y = 242;
         _loc16_.isScale9Grid = false;
         _loc16_.width = UIConfig.btn_width_two;
         _loc16_.text = CN.COPY_JINRU;
         _loc16_.addEventListener(MouseEvent.CLICK,this.onClickComeInBtn);
         addChild(_loc16_);
         this.come_in_fubenlingBtn = new MButtonF();
         this.come_in_fubenlingBtn.x = 410;
         this.come_in_fubenlingBtn.y = 242;
         this.come_in_fubenlingBtn.isScale9Grid = false;
         this.come_in_fubenlingBtn.width = UIConfig.btn_width_six;
         this.come_in_fubenlingBtn.text = CN.COPY_MIJUAN_JINRU;
         this.come_in_fubenlingBtn.addEventListener(MouseEvent.CLICK,this.onClickFubenlingBtn);
         addChild(this.come_in_fubenlingBtn);
         this.list = new List();
         this.list.x = 14;
         this.list.y = 65;
         this.list.setStyle("cellRenderer",CopyWindowCell);
         this.list.setSize(302,167);
         this.list.verticalScrollPosition = 0;
         this.list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.list.verticalScrollPolicy = ScrollPolicy.ON;
         this.list.addEventListener(ListEvent.ITEM_CLICK,this.onClickList);
         addChild(this.list);
         this.data = [];
         this.data_dat = [];
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function isCopyCount() : Boolean
      {
         return this.curCopycount < this.maxCopycount;
      }
      
      private function newStars() : void
      {
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         while(this.starContainer.numChildren)
         {
            this.starContainer.removeChildAt(0);
         }
         var _loc1_:Number = Math.ceil(this.starCount);
         var _loc4_:int = 0;
         while(_loc4_ < _loc1_)
         {
            if(_loc4_ == _loc1_ - 1)
            {
               if(this.starCount == _loc1_)
               {
                  _loc2_ = new StarLevelIconF();
                  _loc2_.x = this.starContainer.width;
                  this.starContainer.addChild(_loc2_);
               }
               else
               {
                  _loc3_ = new StarHollowF();
                  _loc3_.x = this.starContainer.width;
                  this.starContainer.addChild(_loc3_);
               }
            }
            else
            {
               _loc2_ = new StarLevelIconF();
               _loc2_.x = this.starContainer.width;
               this.starContainer.addChild(_loc2_);
            }
            _loc4_++;
         }
      }
      
      private function onClickList(param1:ListEvent) : void
      {
         this.setRightTextFieldData(param1.index);
      }
      
      private function onClickCheckBox(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:DataProvider = null;
         if(this.mcheckBox.selected)
         {
            _loc2_ = int(this.data_dat.length);
            _loc3_ = new Array();
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               if(this.data_dat[_loc4_].hasOwnProperty("data"))
               {
                  if(this.data_dat[_loc4_].data.reqLevel <= this.playerLevel)
                  {
                     if(this.data_dat[_loc4_].curCount < this.maxCopycount)
                     {
                        _loc3_.push(this.data_dat[_loc4_]);
                     }
                  }
               }
               else if(this.data_dat[_loc4_].reqLevel <= this.playerLevel)
               {
                  _loc3_.push(this.data_dat[_loc4_]);
               }
               _loc4_++;
            }
            _loc5_ = new DataProvider(_loc3_);
            this.list.dataProvider = _loc5_;
            if(_loc3_.length > 0)
            {
               this.list.selectedIndex = 0;
               this.list.verticalScrollPosition = 0;
               this.setRightTextFieldData(0);
            }
         }
         else
         {
            this.setListData();
            this.setRightTextFieldData(0);
         }
      }
      
      private function setChildXYHW(param1:Sprite, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function get playerLevel() : int
      {
         return API.dataCenter.stats.level;
      }
      
      private function onClickFubenlingBtn(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         if(!this.isCopyCount())
         {
            if(this.playerLevel >= this.copyLevel)
            {
               if(this.curCopyObj.enter.needItemId > 0)
               {
                  this.fubenLingWindow = FubenLingWindow.getInstance();
                  this.fubenLingWindow.isDrag = false;
                  _loc2_ = this.curCopycount - this.maxCopycount + 1;
                  this.fubenLingWindow.setData(_loc2_,this.copyId);
                  PopUpMananger.centerWindow(this.fubenLingWindow,true);
               }
               else
               {
                  API.ui.addNotice(CN.COPY_BUNENG_MIJUAN_JINRU);
               }
            }
            else
            {
               API.ui.addNotice(CN.COPY_DENGJI_TAIDI);
            }
         }
         else
         {
            API.ui.addNotice(CN.COPY_SHIYONG_WANMIJUAN_JINRU);
         }
      }
      
      public function setData(param1:Array, param2:int) : void
      {
         this.data = param1;
         this._totalCount = param2;
         this.setListData();
         this.setRightTextFieldData(0);
      }
      
      private function get maxCopycount() : int
      {
         return this._totalCount;
      }
      
      private function filterData() : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc1_:* = int(this.data_dat.length);
         var _loc2_:* = 0;
         while(_loc2_ < _loc1_)
         {
            if(Boolean(this.data_dat[_loc2_].hasOwnProperty("show")) && this.data_dat[_loc2_].show == 0)
            {
               _loc3_ = this.data ? int(this.data.length) : 0;
               _loc4_ = 0;
               while(_loc4_ < _loc3_)
               {
                  if(this.data_dat[_loc2_].id == this.data[_loc4_].copyId)
                  {
                     this.data.splice(_loc4_,1);
                     break;
                  }
                  _loc4_++;
               }
               this.data_dat.splice(_loc2_,1);
               _loc2_--;
               _loc1_--;
            }
            _loc2_++;
         }
      }
      
      public function showEnterEffect(param1:int) : void
      {
         var _loc2_:Object = StringTool.getFuBenObj(param1);
         var _loc3_:NoticeMidWindow = NoticeMidWindow.getInstance();
         _loc3_.addNotice(_loc2_.string.copyTitle);
      }
      
      public function stopTimerSingleMode() : void
      {
         if(this.singleModeCopyWindow)
         {
            this.singleModeCopyWindow.stopTimer();
            this._arrTime = this.singleModeCopyWindow.getTimer();
         }
      }
      
      private function get curCopycount() : int
      {
         var _loc2_:int = 0;
         var _loc1_:int = int(this.data.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            if(this.data[_loc3_].copyId == this.copyId)
            {
               _loc2_ = int(this.data[_loc3_].count);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function get playerId() : int
      {
         return API.dataCenter.stats.id;
      }
      
      private function get curCopyObj() : Object
      {
         return StringTool.getFuBenObj(this.copyId);
      }
      
      private function setRightTextFieldData(param1:int = 0) : void
      {
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc8_:Object = null;
         this.copyId = param1;
         this.tongGuanJiangli.htmlText = "";
         this.copySay.htmlText = "";
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc6_:Object = this.list.getItemAt(param1);
         if(_loc6_.hasOwnProperty("data"))
         {
            this.starCount = _loc6_.data.stars;
            _loc4_ = _loc6_.data.prize;
            _loc5_ = _loc6_.data.desc;
            this.copyId = _loc6_.data.id;
         }
         else
         {
            this.starCount = _loc6_.stars;
            _loc4_ = _loc6_.prize;
            _loc5_ = _loc6_.desc;
            this.copyId = _loc6_.id;
         }
         var _loc7_:String = LangUtil.get("FAMILLY_MANAGER_WU");
         for each(_loc8_ in _loc4_)
         {
            _loc2_.push(StringTool.getItemString(_loc8_.itemid));
            _loc3_.push(_loc8_.quantity);
         }
         if(_loc2_.length > 0)
         {
            _loc7_ = "";
         }
         var _loc9_:int = 0;
         while(_loc9_ < _loc2_.length)
         {
            if(_loc9_ == _loc2_.length - 1)
            {
               _loc7_ += "【" + _loc2_[_loc9_] + "×" + _loc3_[_loc9_] + "】";
            }
            else
            {
               _loc7_ += "【" + _loc2_[_loc9_] + "×" + _loc3_[_loc9_] + "】<br/>";
            }
            _loc9_++;
         }
         this.tongGuanJiangli.htmlText = "<font color=\"#00ff00\">" + _loc7_ + "</font>";
         this.copySay.y = this.tongGuanJiangli.y + this.tongGuanJiangli.textHeight + 1;
         this.copySay.htmlText = "<font color=\"#ff9100\">" + BaseUtil.formatStr(_loc5_) + "</font>";
         if(this.curCopyObj.hasOwnProperty("enter") && this.curCopyObj.enter.needItemId > 0)
         {
            this.come_in_fubenlingBtn.visible = true;
         }
         else
         {
            this.come_in_fubenlingBtn.visible = false;
         }
         this.newStars();
         this.scrollPaneShop.update();
      }
      
      private function onClickComeInBtn(param1:MouseEvent) : void
      {
         var _loc2_:CopyWindowEvent = null;
         if(this.playerLevel >= this.copyLevel)
         {
            if(this.isCopyCount())
            {
               _loc2_ = new CopyWindowEvent(CopyWindowEvent.COMEIN_COPY);
               _loc2_.copyId = this.copyId;
               EventManager.dispatchEvent(_loc2_);
               onCloseBtnClick(null);
            }
            else
            {
               API.ui.addNotice(CN.COPY_MINGTIAN_JIXU);
            }
         }
         else
         {
            API.ui.addNotice(CN.COPY_DENGJI_TAIDI);
         }
      }
      
      private function setListData() : void
      {
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         this.data_dat = [];
         this.data_dat = StringTool.getAllFuBenObj();
         this.filterData();
         var _loc1_:int = int(this.data.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc5_ = new Object();
            _loc5_.data = this.getSingleData(this.data[_loc2_].copyId);
            _loc5_.curCount = this.data[_loc2_].count;
            _loc6_ = this.data_dat.indexOf(this.getSingleData(this.data[_loc2_].copyId));
            this.data_dat.splice(_loc6_,1,_loc5_);
            _loc2_++;
         }
         var _loc3_:int = 0;
         while(_loc3_ < this.data_dat.length)
         {
            this.data_dat[_loc3_].totalCount = this._totalCount;
            _loc3_++;
         }
         var _loc4_:DataProvider = new DataProvider(this.data_dat);
         this.list.dataProvider = _loc4_;
         this.list.selectedIndex = 0;
         this.list.verticalScrollPosition = 0;
      }
      
      public function __removeCopyFinishWindow() : void
      {
         if(Boolean(this.copyFinishWindow) && Boolean(this.copyFinishWindow.parent))
         {
            API.ui.content.removeChild(this.copyFinishWindow);
            this.copyFinishWindow = null;
         }
      }
   }
}

