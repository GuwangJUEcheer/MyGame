package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.CopyWindowEvent;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Timer;
   
   public class RemitCopyWindow extends MWindow
   {
      
      private var jingliInfo:MLabel;
      
      private var jiazuLable:MLabel;
      
      private var copyLevel:MLabel;
      
      private var agreeBtn:MButton3;
      
      private var charId:int;
      
      private var menpaiTf:MLabel;
      
      private var levelTf:MLabel;
      
      private var background3_right:Sprite;
      
      private var copyNameTf:MLabel;
      
      private var duizhangLable:MLabel;
      
      private var _stat:int;
      
      private var background3_left:Sprite;
      
      private var copyObj:Object;
      
      private var timer:Timer;
      
      private var isTongyi:MLabel;
      
      private var starContainer:Sprite;
      
      private var duiwuNameTitle:MLabel;
      
      private var duizhangBg:Sprite;
      
      private var _say3v3:TextField;
      
      private var _typeWindow:int = 0;
      
      private var copyId:int;
      
      private var duizhangTf:MLabel;
      
      private var duiwuJobTitle:MLabel;
      
      private var copyCount:MLabel;
      
      private var background2_left:Sprite;
      
      private var list:List;
      
      private var refuseBtn:MButton3;
      
      private var levelLable:MLabel;
      
      private var data:Array;
      
      private var duiwuLevelTitle:MLabel;
      
      private var line1:Sprite;
      
      private var line2:Sprite;
      
      private var line3:Sprite;
      
      private var zhiyeLable:MLabel;
      
      public var titleTextField_1:TextField;
      
      private var familyBg:Sprite;
      
      private var listDp:DataProvider;
      
      private var background_right:Sprite;
      
      private var duiwuStateTitle:MLabel;
      
      private var time:int;
      
      private var starCount:Number;
      
      private var background2_right:Sprite;
      
      private var jobBg:Sprite;
      
      private var _say3v3Box:Box;
      
      private var levelBg:Sprite;
      
      private var count_down:MLabel;
      
      private var bangpaiTf:MLabel;
      
      private var playerIcon:Sprite;
      
      public function RemitCopyWindow()
      {
         super();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(null);
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
      }
      
      public function init(param1:int = 0) : void
      {
         this._typeWindow = param1;
         this.newBackground();
         var _loc2_:String = this._typeWindow == 0 ? CN.REMITCOPY_WINDOW_TITLE : LangUtil.get("KUAFU3V3_BAOMING_TITLE");
         title = _loc2_;
         this.newMLabel();
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.bold = true;
         _loc3_.size = 12;
         _loc3_.color = 15725823;
         _loc3_.letterSpacing = 0;
         this.titleTextField_1 = new TextField();
         this.titleTextField_1.x = 374;
         this.titleTextField_1.width = 205;
         this.titleTextField_1.height = 18;
         this.titleTextField_1.autoSize = TextFieldAutoSize.CENTER;
         this.titleTextField_1.mouseEnabled = this.titleTextField_1.selectable = false;
         this.titleTextField_1.setTextFormat(_loc3_);
         this.titleTextField_1.defaultTextFormat = _loc3_;
         this.titleTextField_1.text = CN.REMITCOPY_TROOP_LIST;
         this.titleTextField_1.filters = BaseUtil.getGlowFilter();
         addChild(this.titleTextField_1);
         this.titleTextField_1.y = titleTextField.y;
         if(this._typeWindow == 1)
         {
            this._say3v3Box = new Box();
            this._say3v3Box.x = this.background3_left.x + 4;
            this._say3v3Box.y = this.copyNameTf.y + this.copyNameTf.height;
            this._say3v3Box.setSize(this.background3_left.width - 4,82);
            addChild(this._say3v3Box);
            this._say3v3 = new TextField();
            this._say3v3.mouseEnabled = this._say3v3.selectable = false;
            this._say3v3.wordWrap = this._say3v3.multiline = true;
            this._say3v3.filters = BaseUtil.getGlowFilter();
            this._say3v3.width = this.background3_left.width - 8;
            this._say3v3.htmlText = LangUtil.get("REMIT_KUAFU_3V3_SAY");
            this._say3v3.height = this._say3v3.textHeight + 6;
            this._say3v3Box.addContentChild(this._say3v3);
         }
         this.list = new List();
         this.list.x = this.background3_right.x + 6;
         this.list.y = 77;
         this.list.setStyle("cellRenderer",RemitCopyWindowCell);
         this.list.setSize(258,178);
         this.list.verticalScrollPosition = 0;
         this.list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.list.verticalScrollPolicy = ScrollPolicy.ON;
         addChild(this.list);
         this.agreeBtn = new MButtonF();
         this.agreeBtn.x = 55;
         this.agreeBtn.y = 241;
         this.agreeBtn.width = UIConfig.btn_width_two;
         this.agreeBtn.text = CN.REMITCOPY_ACCEDE;
         this.agreeBtn.addEventListener(MouseEvent.CLICK,this.onClickAgreeBtn);
         addChild(this.agreeBtn);
         this.refuseBtn = new MButtonF();
         this.refuseBtn.x = 214;
         this.refuseBtn.y = 241;
         this.refuseBtn.width = UIConfig.btn_width_two;
         this.refuseBtn.text = CN.REMITCOPY_DECLINE;
         this.refuseBtn.addEventListener(MouseEvent.CLICK,this.onClickRefuseBtnn);
         addChild(this.refuseBtn);
         this.starContainer = new Sprite();
         this.starContainer.x = this.jingliInfo.x + this.jingliInfo.width;
         this.starContainer.y = this.jingliInfo.y + 5;
         addChild(this.starContainer);
         this.dolayout();
      }
      
      private function onClickAgreeBtn(param1:MouseEvent) : void
      {
         var _loc2_:CopyWindowEvent = null;
         this.agreeBtn.enabled = false;
         this.stopCountDown();
         if(this._typeWindow == 0)
         {
            _loc2_ = new CopyWindowEvent(CopyWindowEvent.AGREE_COPY);
            _loc2_.agree = true;
            EventManager.dispatchEvent(_loc2_);
         }
         else
         {
            API.client.requestWar3V3Panel_registerTeam_conform();
         }
      }
      
      override public function get height() : Number
      {
         return 271;
      }
      
      private function setPlayerInfo(param1:Object) : void
      {
         this.setPic(param1.face);
         this.agreeBtn.enabled = this.refuseBtn.enabled = API.dataCenter.stats.id != param1.charId;
         var _loc2_:String = JobTool.getJobName(param1.jobId);
         this.duizhangTf.htmlText = "<font color=\"#00ff00\">" + param1.name + "</font>";
         this.bangpaiTf.htmlText = "<font color=\"#1e90ff\">" + param1.familyName + "</font>";
         this.levelTf.htmlText = "<font color=\"#ffffff\">" + param1.level + "</font>";
         this.menpaiTf.htmlText = "<font color=\"#ffffff\">" + _loc2_ + "</font>";
      }
      
      public function setData(param1:int, param2:int, param3:Object, param4:Array) : void
      {
         this.data = param4;
         this.time = param2;
         this.copyId = param1;
         this.copyObj = StringTool.getFuBenObj(param1);
         this.setPlayerInfo(param3);
         this.setListData();
         this.setCopuInfo();
         this.startCountdown();
      }
      
      private function newMLabel() : void
      {
         this.duizhangLable = BaseUtil.getLabel(CN.REMITCOPY_DUIZHANG,UIConfig.UI_WHITE,true);
         this.setLabel(this.duizhangLable,65,52,42,18);
         this.jiazuLable = BaseUtil.getLabel(CN.REMITCOPY_JIAZU,UIConfig.UI_WHITE,true);
         this.setLabel(this.jiazuLable,65,79,42,18);
         this.levelLable = BaseUtil.getLabel(CN.REMITCOPY_LEVEL,UIConfig.UI_WHITE,true);
         this.setLabel(this.levelLable,222,52,42,18);
         this.zhiyeLable = BaseUtil.getLabel(CN.REMITCOPY_JOB,UIConfig.UI_WHITE,true);
         this.setLabel(this.zhiyeLable,222,79,42,18);
         this.duiwuNameTitle = BaseUtil.getLabel(LangUtil.get("TROOP_NEAR_MEMBER_NAME"),UIConfig.UI_WHITE,true);
         this.duiwuNameTitle.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.duiwuNameTitle,376,49,62,18);
         this.duiwuLevelTitle = BaseUtil.getLabel(LangUtil.get("CHARACTOR_LEVEL"),UIConfig.UI_WHITE,true);
         this.duiwuLevelTitle.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.duiwuLevelTitle,462,49,31,18);
         this.duiwuJobTitle = BaseUtil.getLabel(LangUtil.get("CHARACTOR_JOB"),UIConfig.UI_WHITE,true);
         this.duiwuJobTitle.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.duiwuJobTitle,512,49,34,18);
         this.duiwuStateTitle = BaseUtil.getLabel(LangUtil.get("REMITCOPY_WINDOW_STATE"),UIConfig.UI_WHITE,true);
         this.duiwuStateTitle.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.duiwuStateTitle,560,49,34,18);
         this.duizhangTf = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.setLabel(this.duizhangTf,103,53,111,18);
         this.bangpaiTf = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.setLabel(this.bangpaiTf,103,80,111,18);
         this.levelTf = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.setLabel(this.levelTf,260,53,53,18);
         this.menpaiTf = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.setLabel(this.menpaiTf,260,80,53,18);
         this.copyNameTf = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.copyNameTf.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.copyNameTf,8,110,this.background3_left.width,18);
         this.copyLevel = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.copyLevel.align = TextFieldAutoSize.LEFT;
         this.setLabel(this.copyLevel,20,142,292,18);
         this.copyCount = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.copyCount.align = TextFieldAutoSize.LEFT;
         this.setLabel(this.copyCount,20,164,292,18);
         this.jingliInfo = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.jingliInfo.align = TextFieldAutoSize.LEFT;
         this.setLabel(this.jingliInfo,20,185,93,18);
         this.count_down = BaseUtil.getLabel("",UIConfig.UI_GREEN,true);
         this.setLabel(this.count_down,210,210,130,18);
         this.isTongyi = BaseUtil.getLabel(CN.REMITCOPY_ACCEDE,UIConfig.UI_GREEN,true);
         this.setLabel(this.isTongyi,13,210,112,18);
      }
      
      private function setCopuInfo() : void
      {
         if(this.typeWindow == 0)
         {
            this.starCount = this.copyObj.stars;
            this.copyNameTf.htmlText = CN.replaceString(CN.REMITCOPY_COPY_NAME,this.copyObj.name,this.copyObj.prizeDesc);
            this.copyLevel.htmlText = CN.replaceString(CN.REMITCOPY_REQ_LEVEL,this.copyObj.reqLevel);
            this.copyCount.htmlText = CN.replaceString(CN.REMITCOPY_EVERY_DAY_COUNT,this.copyObj.enter.free);
            this.jingliInfo.htmlText = CN.REMITCOPY_COPY_REWARD;
            this.newStars();
         }
         else
         {
            this.copyNameTf.htmlText = LangUtil.get("YAOQING_JINRU_3V3");
         }
      }
      
      private function stopCountDown() : void
      {
         if(this.timer)
         {
            this.timer.removeEventListener(TimerEvent.TIMER,this.onTimer);
            this.timer = null;
         }
      }
      
      private function dolayout() : void
      {
         var _loc1_:int = this.playerIcon.x + this.playerIcon.width + 4;
         this.duizhangLable.x = _loc1_;
         this.jiazuLable.x = this.duizhangLable.x;
         this.duizhangBg.x = this.duizhangLable.x + this.duizhangLable.textWidth + 2;
         this.familyBg.x = this.duizhangBg.x;
         this.levelLable.x = this.duizhangBg.x + this.duizhangBg.width + 4;
         this.zhiyeLable.x = this.levelLable.x;
         this.levelBg.x = this.levelLable.x + this.levelLable.textWidth + 2;
         this.jobBg.x = this.levelBg.x;
         this.duizhangTf.x = this.duizhangBg.x + 2;
         this.bangpaiTf.x = this.duizhangTf.x;
         this.levelTf.x = this.levelBg.x + 2;
         this.menpaiTf.x = this.levelTf.x;
      }
      
      private function getCharName(param1:int) : String
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.data.length)
         {
            if(this.data[_loc2_].charId == param1)
            {
               return this.data[_loc2_].name;
            }
            _loc2_++;
         }
         return null;
      }
      
      private function onClickRefuseBtnn(param1:MouseEvent) : void
      {
         var _loc2_:CopyWindowEvent = null;
         this.refuseBtn.enabled = false;
         this.stopCountDown();
         if(this._typeWindow == 0)
         {
            _loc2_ = new CopyWindowEvent(CopyWindowEvent.AGREE_COPY);
            _loc2_.agree = false;
            EventManager.dispatchEvent(_loc2_);
         }
         else
         {
            API.client.requestWar3V3Panel_registerTeam_refuse();
         }
      }
      
      public function set typeWindow(param1:int) : void
      {
         this._typeWindow = param1;
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         if(this.time > 0)
         {
            this.count_down.htmlText = CN.replaceString(CN.REMITCOPY_COUNTDOWN_TIMER,this.time--);
         }
         else
         {
            this.stopCountDown();
            this.count_down.htmlText = CN.replaceString(CN.REMITCOPY_COUNTDOWN_TIMER,"0");
            if(this._stat == 3 && this._typeWindow == 0)
            {
               this.onCopy_inviteFail(this.copyId,this.charId);
            }
         }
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
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function setPic(param1:int) : void
      {
         while(this.playerIcon.numChildren > 1)
         {
            this.playerIcon.removeChildAt(this.playerIcon.numChildren - 1);
         }
         var _loc2_:PortraitHead = new PortraitHead(true,62,62,PortraitHead.TYPE_CHAR);
         _loc2_.skin = param1;
         _loc2_.x = this.playerIcon.width >> 1;
         _loc2_.y = this.playerIcon.height >> 1;
         this.playerIcon.addChild(_loc2_);
      }
      
      public function get typeWindow() : int
      {
         return this._typeWindow;
      }
      
      override public function get width() : Number
      {
         return 632;
      }
      
      private function get playerId() : int
      {
         return API.dataCenter.stats.id;
      }
      
      private function newBackground() : void
      {
         var _loc1_:Sprite = null;
         background = new MWindow_background();
         background.width = 340;
         background.height = 271;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2_left = new MYellow_background();
         this.background2_left.x = background.x + 6;
         this.background2_left.y = 39;
         this.background2_left.width = background.width - 12;
         this.background2_left.height = 195;
         addChild(this.background2_left);
         this.background3_left = new MPane_background();
         this.background3_left.x = this.background2_left.x + 5;
         this.background3_left.y = 106;
         this.background3_left.width = this.background2_left.width - 10;
         this.background3_left.height = 105;
         addChild(this.background3_left);
         this.background_right = new MWindow_background();
         this.background_right.x = background.width;
         this.background_right.y = 0;
         this.background_right.width = 292;
         this.background_right.height = 271;
         addChild(this.background_right);
         this.background2_right = new MYellow_background();
         this.background2_right.x = this.background_right.x + 6;
         this.background2_right.y = 39;
         this.background2_right.width = this.background_right.width - 12;
         this.background2_right.height = 226;
         addChild(this.background2_right);
         this.background3_right = new MPane_background();
         this.background3_right.x = this.background2_right.x + 5;
         this.background3_right.y = 46;
         this.background3_right.width = this.background2_right.width - 10;
         this.background3_right.height = 214;
         addChild(this.background3_right);
         this.playerIcon = new MGrid_background();
         this.playerIcon.x = this.background3_left.x;
         this.playerIcon.y = 50;
         this.playerIcon.width = 54;
         this.playerIcon.height = 54;
         addChild(this.playerIcon);
         _loc1_ = new ListSeparator_background();
         _loc1_.x = this.background3_right.x + 4;
         _loc1_.y = 47;
         _loc1_.width = 261;
         _loc1_.height = 26;
         addChild(_loc1_);
         this.line1 = new TableSeparatorLineF();
         this.line1.x = 457;
         this.line1.y = 52;
         this.line1.width = 2;
         this.line1.height = 20;
         addChild(this.line1);
         this.line2 = new TableSeparatorLineF();
         this.line2.x = 499;
         this.line2.y = 52;
         this.line2.width = 2;
         this.line2.height = 20;
         addChild(this.line2);
         this.line3 = new TableSeparatorLineF();
         this.line3.x = 551;
         this.line3.y = 52;
         this.line3.width = 2;
         this.line3.height = 20;
         addChild(this.line3);
         this.duizhangBg = new MTextInput_background();
         this.duizhangBg.x = 101;
         this.duizhangBg.y = 53;
         this.duizhangBg.width = 116;
         this.duizhangBg.height = 21;
         addChild(this.duizhangBg);
         this.levelBg = new MTextInput_background();
         this.levelBg.x = 257;
         this.levelBg.y = this.duizhangBg.y;
         this.levelBg.width = 62;
         this.levelBg.height = this.duizhangBg.height;
         addChild(this.levelBg);
         this.familyBg = new MTextInput_background();
         this.familyBg.x = this.duizhangBg.x;
         this.familyBg.y = 80;
         this.familyBg.width = this.duizhangBg.width;
         this.familyBg.height = this.duizhangBg.height;
         addChild(this.familyBg);
         this.jobBg = new MTextInput_background();
         this.jobBg.x = this.levelBg.x;
         this.jobBg.y = this.familyBg.y;
         this.jobBg.width = this.levelBg.width;
         this.jobBg.height = this.duizhangBg.height;
         addChild(this.jobBg);
      }
      
      private function startCountdown() : void
      {
         this.timer = new Timer(1000);
         this.timer.addEventListener(TimerEvent.TIMER,this.onTimer);
         this.timer.start();
      }
      
      private function setListData() : void
      {
         var _loc4_:Object = null;
         var _loc1_:int = int(this.data.length);
         if(this.listDp)
         {
            this.listDp = null;
         }
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc4_ = {
               "name":this.data[_loc3_].name,
               "level":this.data[_loc3_].level,
               "jobId":this.data[_loc3_].jobId,
               "stat":this.data[_loc3_].stat
            };
            _loc2_.push(_loc4_);
            _loc3_++;
         }
         this.listDp = new DataProvider(_loc2_);
         this.list.dataProvider = this.listDp;
         this.list.selectedIndex = 0;
         this.list.verticalScrollPosition = 0;
      }
      
      public function updateEnteringStat(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:uint = 0;
         var _loc5_:int = int(this.data.length);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_)
         {
            if(this.data[_loc6_].charId == param2)
            {
               _loc4_ = uint(_loc6_);
            }
            _loc6_++;
         }
         this._stat = param3;
         this.charId = param2;
         var _loc7_:Object = this.list.getItemAt(_loc4_);
         _loc7_.stat = param3;
         if(param3 == 2)
         {
            this.stopCountDown();
         }
         this.listDp.replaceItemAt(_loc7_,_loc4_);
         this.list.dataProvider = this.listDp;
      }
      
      public function onCopy_inviteFail(param1:int, param2:int) : void
      {
         var _loc3_:String = this.getCharName(param2);
         API.ui.addNotice(CN.replaceString(CN.REMITCOPY_FAIL_COMEIN_COPY_,_loc3_));
      }
   }
}

