package com.mxw.uifl.controls.smallMap
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.api.IChangeChannelFrame;
   import com.mxw.uifl.api.ISmallMapWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.SwitchController;
   import com.mxw.uifl.controls.acticon.CueManageIcon;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.controls.worldMap.WorldMap2;
   import com.mxw.uifl.events.ActivityWindowEvent;
   import com.mxw.uifl.events.MenuEvent;
   import com.mxw.uifl.utils.KeyUtil;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.GradientType;
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import flash.utils.clearTimeout;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class SmallMapWindow extends MWindow implements ISmallMapWindow, IChangeChannelFrame
   {
      
      private static const MAX_WIDTH:int = 143;
      
      private static const MIN_WIDTH:int = 143;
      
      private static const MAX_HEIGHT:int = 124;
      
      private static const MIN_HEIGHT:int = 124;
      
      private static const CUSTOM_ACTIVITY_ICON_MIN_LEVEL:int = 1;
      
      private var voiceTip:MToolTipText;
      
      public var dicBuddyIdToObj:Dictionary = new Dictionary();
      
      private var _positionInput:MGlowLabel;
      
      private var _huoyueduBtn:ProgramButton;
      
      public var shieldBtn:MButton3;
      
      private var _activityIconBtn:MButton3;
      
      private var _permanentActivityIconContainer:Sprite;
      
      private var _timer:Timer;
      
      public var channelBtn:MButton3;
      
      private var _oldTime:Number;
      
      private var _mapContainer:Sprite;
      
      public var flagContainer:Sprite;
      
      private var shieldTip:MToolTipText;
      
      private var _activityIconTip:MToolTipText;
      
      private var _kuaFuBtn:MButton3;
      
      private var _ninja3v3Btn:MButton3;
      
      public var _npcValue_arr:Array = [];
      
      public var npcContainer:Sprite;
      
      private var dicNpcIdToTip:Dictionary = new Dictionary();
      
      private var _jingJiBtn:MButton3;
      
      private var _tooltip:SmallMapTooltip = null;
      
      private var _mapName:MGlowLabel;
      
      private var mapTrueHeight:int;
      
      private var _leftTime:int;
      
      private var mapTrueWidth:int;
      
      public var prizeBtn:MButton3;
      
      public var portContainer:Sprite;
      
      private var _endTime:Date;
      
      private var _activityPrizeLabel:MGlowLabel;
      
      public var _status:int;
      
      public var _mapObj:Object;
      
      public var msgBtn:MButton3;
      
      private var _jingJiTip:MToolTipText;
      
      public var largeBtn:MButton3;
      
      private var _mapMask:Sprite;
      
      private var _blue:int = 6;
      
      private var _speed:int = 1;
      
      public var dicBuddyIdToHelper:Dictionary = new Dictionary();
      
      private var _curSpeed:int = 1;
      
      public var mobContainer:Sprite;
      
      public var expandBtn:MButton3;
      
      private var _mapPanel:Sprite;
      
      private var _crtOverHelper:SmallMapHelper;
      
      public var lickBtnArr:Array = [];
      
      public var smallMapTopBox:SmallMapTopBox;
      
      private var _chenMiView:Sprite;
      
      private var _activityPrizeBtn:ProgramButton;
      
      private var _curBlue:int = 6;
      
      public var mapName_bg:DisplayObject;
      
      private var _activityTimer:Timer;
      
      public var title_bg:DisplayObject;
      
      public var _doors:Array = [];
      
      private var _channelData:Array;
      
      public var charElseContainer:Sprite;
      
      public var _funcType:int;
      
      public var searchBtn:MButton3;
      
      private var mapTip:MToolTipText;
      
      private var expandTip:MToolTipText;
      
      private var mapHeight:int;
      
      public var _id:int;
      
      private var dicMobIdToTip:Dictionary = new Dictionary();
      
      public var voiceBtn:MButton3;
      
      public var charContainer:Sprite;
      
      private var mapWidth:int;
      
      public var content_bg:DisplayObject;
      
      public var smallMapButtonBox:SmallMapButtonBox;
      
      private var _timeId:int;
      
      public var playerHelper:SmallMapHelper;
      
      public var huoBtn:MButton3;
      
      private var _channelId:int = -1;
      
      private var _activityIconsEnabled:Boolean = true;
      
      private var _mapButtonBoxVisible:Boolean = true;
      
      public function SmallMapWindow()
      {
         var _loc2_:MButton3 = null;
         super();
         this._permanentActivityIconContainer = new Sprite();
         addChild(this._permanentActivityIconContainer);
         this._activityIconBtn = new SmallMapShieldBtnF();
         this._activityIconBtn.x = this.shieldBtn.x - this.shieldBtn.width;
         this._activityIconBtn.y = this.shieldBtn.y;
         addChild(this._activityIconBtn);
         this.prizeBtn = BaseUtil.getButtonBySkin(CN.PRIZEBTN_UP_SKIN);
         this.prizeBtn.x = 250;
         this.prizeBtn.y = 52;
         addChild(this.prizeBtn);
         this.msgBtn = BaseUtil.getButtonBySkin(CN.DAI_UP_SKIN);
         this.msgBtn.x = 250;
         this.msgBtn.y = 75;
         addChild(this.msgBtn);
         this.huoBtn = BaseUtil.getButtonBySkin(CN.CHANG_UP_SKIN);
         this.huoBtn.x = 246;
         this.huoBtn.y = 25;
         addChild(this.huoBtn);
         var _loc1_:int = Config.linkButtonsArr == null ? 0 : int(Config.linkButtonsArr.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = BaseUtil.getButton("",null,SmallMapWindow_MTabButton2F);
            _loc2_.isScale9Grid = false;
            _loc2_.width = UIConfig.btn_width_two;
            _loc2_.text = Config.linkButtonsArr[_loc3_][0];
            _loc2_.hideFlicker();
            if(Config.linkButtonsArr[_loc3_][3] == 1)
            {
               _loc2_.filters = [StyleUtil.getHueFilter(-38)];
            }
            _loc2_.textColor = 16777215;
            _loc2_.addEventListener(MouseEvent.CLICK,this.onClickLickBtn,false,0,true);
            this._permanentActivityIconContainer.addChild(_loc2_);
            this.lickBtnArr.push(_loc2_);
            _loc3_++;
         }
         this.setLickBtnPosition();
         this.smallMapButtonBox = new SmallMapButtonBox();
         this.smallMapButtonBox.x = 247;
         this.smallMapButtonBox.y = 23;
         this._permanentActivityIconContainer.addChild(this.smallMapButtonBox);
         this._huoyueduBtn = new ProgramButton();
         this._huoyueduBtn.width = 34;
         this._huoyueduBtn.visible = !SwitchController.HUOYUEDU_OFF;
         this._huoyueduBtn.x = -26;
         this._huoyueduBtn.y = 75;
         this._huoyueduBtn.style = {"upSkin":"UISwf_ActivityTask_ActivityTask"};
         this._huoyueduBtn.addEventListener(MouseEvent.CLICK,this.enterHuoyueduHandler,false,0,true);
         this.setHuoyueduBtn(true);
         MToolTipText.createToolTip(API.stage,this._huoyueduBtn,LangUtil.get("ACTIVITY"));
         this._permanentActivityIconContainer.addChild(this._huoyueduBtn);
         this.init();
      }
      
      public function removeChar(param1:SmallMapHelper) : void
      {
         if(this.charElseContainer.contains(param1))
         {
            this.charElseContainer.removeChild(param1);
            this.removeMouseListener(param1);
         }
      }
      
      public function onCooperatorItem(param1:int) : void
      {
         this.smallMapButtonBox.onCooperatorItem(param1);
         this.smallMapButtonBox.invalidateLayout();
      }
      
      public function showActivityPrizeView(param1:Object) : void
      {
         if(Config.FORBID_XIAOFEI)
         {
            return;
         }
         if(this._activityPrizeBtn)
         {
            this._activityPrizeBtn.removeEventListener(MouseEvent.CLICK,this.activityPrizeHandler);
            if(this._activityPrizeBtn.parent)
            {
               this._activityPrizeBtn.parent.removeChild(this._activityPrizeBtn);
            }
            this._activityPrizeBtn = null;
         }
         if(!param1.hasOwnProperty("style"))
         {
            param1.style = 0;
         }
         this._activityPrizeBtn = new ProgramButton();
         this._activityPrizeBtn.width = 73;
         this._activityPrizeBtn.height = 52;
         this._activityPrizeBtn.paddingLeft = 10;
         this._activityPrizeBtn.paddingRight = 5;
         this._activityPrizeBtn.tf.x = 12;
         if(param1.style >= 0 && param1.style < 5)
         {
            this._activityPrizeBtn.style = {"upSkin":"UISwf_PrizeButton" + (param1.style + 1) + "_UpSkin"};
         }
         else
         {
            this._activityPrizeBtn.style = {"upSkin":"UISwf_PrizeButton1_UpSkin"};
         }
         this._activityPrizeBtn.tf.y = 34;
         this._activityPrizeBtn.text = LangUtilUI.get("UI_3");
         this._activityPrizeBtn.y = this._activityPrizeLabel.y;
         this._activityPrizeBtn.x = this._activityPrizeLabel.x;
         this._permanentActivityIconContainer.addChild(this._activityPrizeBtn);
         this._activityPrizeBtn.addEventListener(MouseEvent.CLICK,this.activityPrizeHandler);
         this._activityPrizeBtn.visible = false;
         if(param1.hasOwnProperty("active") && param1.active == 0)
         {
            this._activityPrizeLabel.visible = this._activityPrizeBtn.visible = false;
            this.destroyActivityTimer();
            this.updateHuoDongIconByPrizeBtn(this.activePrizeBtn.visible,this.activePrizeBtn.y);
            return;
         }
         this._endTime = param1.endTime;
         this._activityPrizeBtn.visible = true;
         if(!this._activityTimer)
         {
            this._activityTimer = new Timer(60000);
            this._activityTimer.addEventListener(TimerEvent.TIMER,this.activityTimeTimerHandler);
            this._activityTimer.start();
         }
         this.activityTimeTimerHandler(null);
      }
      
      public function onLevelChanged() : void
      {
         this.smallMapButtonBox.onLevelChanged();
         this.updateNinja3v3IconVisibility();
         if(API.dataCenter.stats.level < KuaFuManager.KUA_FU_LEVEL)
         {
            this._kuaFuBtn.visible = false;
         }
         else
         {
            this._kuaFuBtn.visible = true;
         }
      }
      
      public function removeFlag(param1:SmallMapHelper) : void
      {
         if(this.flagContainer.contains(param1))
         {
            this.flagContainer.removeChild(param1);
         }
      }
      
      public function get activePrizeBtn() : ProgramButton
      {
         return this._activityPrizeBtn;
      }
      
      private function onMoveWhileTip(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(Boolean(this._tooltip) && Boolean(stage))
         {
            this._tooltip.x = stage.mouseX + 8;
            this._tooltip.y = stage.mouseY + 12;
            _loc2_ = Config.STAGE_WIDTH - this._tooltip.width;
            _loc3_ = Config.STAGE_HEIGHT - this._tooltip.height;
            this._tooltip.x = this._tooltip.x > _loc2_ ? _loc2_ : this._tooltip.x;
            this._tooltip.y = this._tooltip.y > _loc3_ ? _loc3_ : this._tooltip.y;
         }
      }
      
      private function mouseOverHelper(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(API.map.nowInMuVsXiao)
         {
            return;
         }
         if(null == this._tooltip)
         {
            this._tooltip = new SmallMapTooltip(16777215,12,2104381);
         }
         var _loc2_:SmallMapHelper = param1.currentTarget as SmallMapHelper;
         this._crtOverHelper = _loc2_;
         this._tooltip.text = _loc2_.helperName;
         if(stage)
         {
            this._tooltip.x = stage.mouseX + 8;
            this._tooltip.y = stage.mouseY + 12;
            _loc3_ = Config.STAGE_WIDTH - this._tooltip.width;
            _loc4_ = Config.STAGE_HEIGHT - this._tooltip.height;
            this._tooltip.x = this._tooltip.x > _loc3_ ? _loc3_ : this._tooltip.x;
            this._tooltip.y = this._tooltip.y > _loc4_ ? _loc4_ : this._tooltip.y;
            stage.addChild(this._tooltip);
            stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onMoveWhileTip);
         }
      }
      
      public function setHuoyueduBtn(param1:Boolean) : void
      {
         if(param1)
         {
            if(!this._huoyueduBtn.hasEventListener(Event.ENTER_FRAME))
            {
               this._huoyueduBtn.addEventListener(Event.ENTER_FRAME,this.onHuoyueduSD,false,0,true);
            }
         }
         else if(this._huoyueduBtn.hasEventListener(Event.ENTER_FRAME))
         {
            this._huoyueduBtn.filters = null;
            this._huoyueduBtn.removeEventListener(Event.ENTER_FRAME,this.onHuoyueduSD);
         }
      }
      
      public function setPlayerPosition(param1:Number, param2:Number) : void
      {
         if(!parent)
         {
            return;
         }
         this._positionInput.text = "[" + Math.floor(param1 / 100) + ", " + Math.floor(param2 / 100) + "]";
         this.setMcPosition(this.playerHelper,param1,param2);
         var _loc3_:Number = this._mapPanel.x + this.playerHelper.x;
         var _loc4_:Number = this._mapPanel.y + this.playerHelper.y;
         if(this.mapTrueWidth > this.mapWidth)
         {
            if(_loc3_ > this.mapWidth * 4 / 5)
            {
               this._mapPanel.x -= _loc3_ - this.mapWidth * 4 / 5;
               this._mapPanel.x = Math.max(this.mapWidth - this._mapPanel.width,this._mapPanel.x);
            }
            if(_loc3_ < this.mapWidth / 5)
            {
               this._mapPanel.x += this.mapWidth / 5 - _loc3_;
               this._mapPanel.x = Math.min(0,this._mapPanel.x);
            }
         }
         if(this.mapTrueHeight > this.mapHeight)
         {
            if(_loc4_ > this.mapHeight * 4 / 5)
            {
               this._mapPanel.y -= _loc4_ - this.mapHeight * 4 / 5;
            }
            if(_loc4_ < this.mapHeight / 5)
            {
               this._mapPanel.y += this.mapHeight / 5 - _loc4_;
            }
         }
         this._mapPanel.x = Math.round(this._mapPanel.x);
         this._mapPanel.y = Math.round(this._mapPanel.y);
      }
      
      public function setPlayerData(param1:Object) : void
      {
      }
      
      private function layoutActvityPrizeView(param1:Boolean = true) : void
      {
         if(!this._activityPrizeLabel || !this._activityPrizeBtn)
         {
            return;
         }
         if(this._chenMiView)
         {
            this._activityPrizeLabel.y = 103;
         }
         else
         {
            this._activityPrizeLabel.y = 72;
         }
         if(param1)
         {
            this._activityPrizeBtn.y = this._activityPrizeLabel.y + 20;
         }
         else
         {
            this._activityPrizeBtn.y = this._activityPrizeLabel.y;
         }
         this.updateHuoDongIconByPrizeBtn(this.activePrizeBtn.visible,this.activePrizeBtn.y);
      }
      
      public function removeMap() : void
      {
         this._mapName.text = " ";
         this._npcValue_arr = [];
         while(this._mapContainer.numChildren > 0)
         {
            this._mapContainer.removeChildAt(0);
         }
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.removeMap();
         }
         this._crtOverHelper = null;
      }
      
      public function setChannel(param1:int) : void
      {
         this._channelId = param1;
         this.channelBtn.text = this._channelId + CN.LINE;
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         var _loc2_:int = (getTimer() - this._oldTime) / 1000;
         if(_loc2_ >= this._leftTime)
         {
            this._jingJiTip.text = CN.replaceString(LangUtil.get("KUAFU_JINGJI_PIPEI_INFO"),0);
            this._timer.stop();
            if(!KuaFuManager.getInstance().isInKuaFuBattle)
            {
               this._oldTime = getTimer();
               this._timeId = setTimeout(this.reStartTimer,5000);
            }
         }
         else
         {
            this._jingJiTip.text = CN.replaceString(LangUtil.get("KUAFU_JINGJI_PIPEI_INFO"),this._leftTime - _loc2_);
         }
      }
      
      public function setShortcutKeyText(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         for(_loc2_ in param1)
         {
            if(_loc2_ != 0 && Boolean(param1[_loc2_]))
            {
               switch(param1[_loc2_].action)
               {
                  case KeyDef.KEY_ID_5:
                     this.mapTip.text = CN.KEYBOARD_SHORTCUT_KEY_MAP + "(" + CN.SYSTEM_CONFIG_SHORTCUT_KEY_SET_BTN + "：" + KeyUtil.getKeyboardCellValue(int(_loc2_)).name + ")";
               }
            }
         }
      }
      
      private function onClickLickBtn(param1:MouseEvent) : void
      {
         var _loc2_:int = this.lickBtnArr.indexOf(param1.target);
         Config.goUrl(_loc2_);
      }
      
      public function onEnterBattle() : void
      {
         this.setMapButtonBoxVisible(false);
         if(Boolean(this._activityPrizeBtn) && Boolean(this._activityPrizeBtn.parent))
         {
            this._activityPrizeBtn.parent.removeChild(this._activityPrizeBtn);
         }
         if(Boolean(this._activityPrizeLabel) && Boolean(this._activityPrizeLabel.parent))
         {
            this._activityPrizeLabel.parent.removeChild(this._activityPrizeLabel);
         }
      }
      
      private function removeMouseListener(param1:SmallMapHelper) : void
      {
         if(Boolean(param1) && param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.removeEventListener(MouseEvent.MOUSE_OVER,this.mouseOverHelper);
            param1.removeEventListener(MouseEvent.MOUSE_OUT,this.mouseOutHelper);
            this.removeOneHelper(param1);
         }
      }
      
      public function get hideMob() : int
      {
         return this._mapObj.hideMob;
      }
      
      private function openKuaFuActivityHandler(param1:MouseEvent) : void
      {
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         SwitchController.onAndOffKuaFuActivityWindow();
      }
      
      private function openNinja3v3Handler(param1:MouseEvent) : void
      {
         try
         {
            API.ui.content.setDOShow(UIConfig.NINJA_3V3_WINDOW,true);
            API.client.requestNinja3v3Snapshot();
         }
         catch(error:Error)
         {
            API.ui.addNotice("3v3窗口打开失败：" + error.message);
            trace("[Ninja3v3] open window failed: " + error.getStackTrace());
         }
      }
      
      public function udpatedMobPos(param1:int, param2:Number, param3:Number) : void
      {
         var _loc4_:SmallMapHelper = null;
         if(this.dicMobIdToTip[param1])
         {
            _loc4_ = this.dicMobIdToTip[param1];
            this.setMcPosition(_loc4_,param2,param3);
         }
      }
      
      private function updateJingJiStatusTip(param1:int) : void
      {
         this._leftTime = param1;
         clearTimeout(this._timeId);
         if(param1 > 0)
         {
            this.destroyJingJiTip();
            this._jingJiTip = MToolTipText.createToolTip(API.stage,this._jingJiBtn,CN.replaceString(LangUtil.get("KUAFU_JINGJI_PIPEI_INFO"),param1));
            this._oldTime = getTimer();
            if(!this._timer)
            {
               this._timer = new Timer(1000);
               this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler);
            }
            this._timer.reset();
            this._timer.start();
         }
         else
         {
            this.destroyTimer();
            this._jingJiTip = MToolTipText.createToolTip(API.stage,this._jingJiBtn,CN.replaceString(LangUtil.get("KUAFU_JINGJI_PIPEI_INFO"),param1));
         }
      }
      
      public function get activityPrizeLabel() : MGlowLabel
      {
         return this._activityPrizeLabel;
      }
      
      public function addNpc(param1:Object) : void
      {
         var _loc2_:SmallMapHelper = null;
         if(!parent)
         {
            return;
         }
         if(!this.dicNpcIdToTip[param1.id])
         {
            _loc2_ = SmallMapHelper.getNPCMC(param1.name,0,param1.funcType);
            this.dicNpcIdToTip[param1.id] = _loc2_;
            this.npcContainer.addChild(_loc2_);
            this.setMcPosition(_loc2_,param1.x,param1.y);
            this.addMouseListener(_loc2_);
         }
         this._npcValue_arr.push(param1);
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.addNpc(param1);
         }
      }
      
      private function drawMapMask() : void
      {
         var _loc1_:Graphics = this._mapMask.graphics;
         _loc1_.clear();
         _loc1_.beginFill(16777215,0);
         _loc1_.drawRect(0,0,MAX_WIDTH,MAX_HEIGHT);
         _loc1_.endFill();
      }
      
      private function msgHandler(param1:MouseEvent) : void
      {
         API.ui.content.showSelectInfoWindow();
      }
      
      private function openKuaFuPackageHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      private function __onEnterFrame(param1:Event) : void
      {
         this.prizeBtn.filters = [new GlowFilter(16711680,1,this._curBlue,this._curBlue,4,1,false,false)];
         this._curBlue += this._curSpeed * 1;
         if(this._curBlue >= 20)
         {
            this._curSpeed *= -1;
         }
         if(this._curBlue <= 6)
         {
            this._curSpeed *= -1;
         }
      }
      
      private function reStartTimer() : void
      {
         var _loc1_:Object = null;
         clearTimeout(this._timeId);
         if(!KuaFuManager.getInstance().isInKuaFuBattle && Boolean(this._timer))
         {
            _loc1_ = ImgUtil.getImg(ImgType.War3V3,"time");
            if(_loc1_)
            {
               this._leftTime = _loc1_.maxWaitingTime;
            }
            else
            {
               this._leftTime = 60;
            }
            this._timer.reset();
            this._timer.start();
         }
      }
      
      private function gotoChengMePage(param1:MouseEvent) : void
      {
         Config.gotoChenMi();
      }
      
      public function addMob(param1:Object) : void
      {
         var _loc2_:SmallMapHelper = null;
         if(!this.dicMobIdToTip[param1.id])
         {
            _loc2_ = SmallMapHelper.getMobMC(param1.name,param1.type);
            this.setMcPosition(_loc2_,param1.x,param1.y);
            this.mobContainer.addChild(_loc2_);
            this.dicMobIdToTip[param1.id] = _loc2_;
            this.addMouseListener(_loc2_);
         }
      }
      
      public function addBuddy(param1:int, param2:String, param3:int) : void
      {
         if(!this.dicBuddyIdToObj[param1])
         {
            this.dicBuddyIdToObj[param1] = {
               "id":param1,
               "name":param2,
               "channel":param3
            };
         }
      }
      
      public function onCzHuodong_updateXfStatus(param1:Object) : void
      {
         this.smallMapButtonBox.onCzHuodong_updateXfStatus(param1);
      }
      
      public function setMapButtonBoxVisible(param1:Boolean) : void
      {
         this._mapButtonBoxVisible = param1;
         this._permanentActivityIconContainer.visible = param1 && this._activityIconsEnabled;
         this.smallMapButtonBox.visible = this._kuaFuBtn.visible = this._huoyueduBtn.visible = param1;
         this.updateNinja3v3IconVisibility();
         CueManageIcon.getInstance().setIconVisible(param1 && this._activityIconsEnabled);
      }
      
      public function onExitBattle() : void
      {
         this.setMapButtonBoxVisible(true);
         if(this._activityPrizeBtn)
         {
            this._permanentActivityIconContainer.addChild(this._activityPrizeBtn);
         }
         if(this._activityPrizeLabel)
         {
            this._permanentActivityIconContainer.addChild(this._activityPrizeLabel);
         }
      }
      
      public function onShandong(param1:Boolean = true) : void
      {
         if(param1)
         {
            addEventListener(Event.ENTER_FRAME,this.__onEnterFrame,false,0,true);
         }
         else
         {
            this.prizeBtn.filters = null;
            removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
         }
      }
      
      private function prizeHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.PRIZE_WINDOW_F);
         if(Boolean(API.ui.content.prizeWindow) && Boolean(API.ui.content.prizeWindow.parent))
         {
            if(UIConfig.isActivityItemData)
            {
               API.ui.content.prizeWindow.changeUpdateHuodongTab();
            }
            else
            {
               API.ui.content.prizeWindow.changeUpdateLevelTab();
            }
         }
      }
      
      private function enterHuoyueduHandler(param1:MouseEvent) : void
      {
         API.ui.content.showActivityTaskWindow();
      }
      
      public function updateYuelishenfuData(param1:int) : void
      {
         this.smallMapButtonBox.updateYuelishenfuData(param1);
      }
      
      private function showChannelWindow(param1:MouseEvent) : void
      {
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         var _loc2_:MenuEvent = new MenuEvent(MenuEvent.UI_SET_WINDOW_VISIBLE);
         _loc2_.windowName = UIConfig.CHANGE_CHANNEL_FRAME;
         MenuEvent.dispatcher.dispatchEvent(_loc2_);
      }
      
      public function setBuddyChannel(param1:int, param2:int) : void
      {
         if(this.dicBuddyIdToObj[param1])
         {
            this.dicBuddyIdToObj[param1].channel = param2;
         }
      }
      
      public function setMcPosition(param1:DisplayObject, param2:Number, param3:Number) : void
      {
         var _loc4_:Number = Number(NaN);
         var _loc5_:Number = Number(NaN);
         if(!parent)
         {
            return;
         }
         if(param1)
         {
            _loc4_ = (param2 + this._mapObj.centerX) / 16;
            _loc5_ = (param3 + this._mapObj.centerY) / 16;
            if(param1.x != _loc4_ || param1.y != _loc5_)
            {
               param1.x = _loc4_;
               param1.y = _loc5_;
            }
         }
      }
      
      public function setCharsData(param1:Array) : void
      {
      }
      
      private function onHuoyueduSD(param1:Event) : void
      {
         this._huoyueduBtn.filters = [new GlowFilter(16773120,1,this._blue,this._blue,4)];
         this._blue += this._speed * 1;
         if(this._blue >= 20)
         {
            this._speed *= -1;
         }
         if(this._blue <= 6)
         {
            this._speed *= -1;
         }
      }
      
      public function getMapHeight() : int
      {
         return this.mapHeight;
      }
      
      public function setNpcsData(param1:Object) : void
      {
      }
      
      private function activityTimeTimerHandler(param1:TimerEvent) : void
      {
         var _loc4_:Number = Number(NaN);
         var _loc5_:int = 0;
         var _loc6_:Number = Number(NaN);
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc2_:Date = new Date();
         var _loc3_:Number = this._endTime.getTime() - _loc2_.getTime();
         if(_loc3_ <= 0)
         {
            this.destroyActivityTimer();
            this._activityPrizeLabel.text = CN.END_PRESET_TIMER_ACTIVITY;
         }
         else
         {
            _loc4_ = _loc3_ / 1000 / 60 / 60 / 24;
            if(_loc4_ <= 2)
            {
               _loc5_ = Math.floor(_loc4_);
               _loc6_ = (_loc4_ - _loc5_) * 24;
               _loc7_ = Math.floor(_loc6_);
               _loc8_ = Math.ceil((_loc6_ - _loc7_) * 60);
               this._activityPrizeLabel.text = CN.replaceString(CN.PRESET_TIMER_COUNTDOWN_ACTIVITY,_loc5_,_loc7_,_loc8_);
               this._activityPrizeLabel.visible = true;
            }
            else
            {
               this._activityPrizeLabel.visible = false;
            }
         }
         this.layoutActvityPrizeView(this._activityPrizeLabel.visible);
      }
      
      public function setVoiceBtnSelected(param1:Boolean) : void
      {
         this.voiceBtn.selected = param1;
      }
      
      public function updateYuelishenfuVisible() : void
      {
         this.smallMapButtonBox.updateYuelishenfuVisible();
      }
      
      public function updateMyPlayerStat(param1:String) : void
      {
         this.playerHelper.className = param1;
      }
      
      private function setLickBtnPosition() : void
      {
         var _loc3_:int = 0;
         var _loc1_:Array = [];
         var _loc2_:int = int(this.lickBtnArr.length);
         var _loc4_:int = this.title_bg.x - UIConfig.btn_width_two;
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            this.lickBtnArr[_loc3_].y = this.title_bg.y;
            this.lickBtnArr[_loc3_].x = _loc4_;
            _loc4_ -= UIConfig.btn_width_two;
            _loc3_++;
         }
      }
      
      private function mapLoadCompleteHandler(param1:Event) : void
      {
         if(param1)
         {
            this._mapObj.image.removeEventListener(Event.COMPLETE,this.mapLoadCompleteHandler);
         }
         this.mapTrueWidth = this._mapPanel.width;
         this.mapTrueHeight = this._mapPanel.height;
         this.updateMapView();
      }
      
      public function onPiPeiFail() : void
      {
         this._jingJiBtn.visible = false;
         this.destroyJingJiTip();
      }
      
      public function onEnterJingJiChang() : void
      {
         this._jingJiBtn.visible = false;
         this.destroyJingJiTip();
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = null;
         this._kuaFuBtn = BaseUtil.getButtonBySkin(CN.ZHAN_SKIN);
         this._kuaFuBtn.y = this.voiceBtn.y + this.voiceBtn.height;
         this._kuaFuBtn.x = this.content_bg.x - 23;
         this._kuaFuBtn.addEventListener(MouseEvent.CLICK,this.openKuaFuActivityHandler);
         addChild(this._kuaFuBtn);
         this._ninja3v3Btn = BaseUtil.getButton("羁",null,SwitchChannelButtonF);
         this._ninja3v3Btn.tf.width = 20;
         this._ninja3v3Btn.width = 24;
         this._ninja3v3Btn.isScale9Grid = false;
         this._ninja3v3Btn.x = this._kuaFuBtn.x - this._ninja3v3Btn.width;
         this._ninja3v3Btn.y = this._kuaFuBtn.y;
         this._ninja3v3Btn.addEventListener(MouseEvent.CLICK,this.openNinja3v3Handler);
         addChild(this._ninja3v3Btn);
         this.updateNinja3v3IconVisibility();
         this._jingJiBtn = BaseUtil.getButton(LangUtil.get("SMALLMAP_WINDOW_JING"),null,SwitchChannelButtonF);
         this._jingJiBtn.tf.width = 20;
         this._jingJiBtn.width = 24;
         this._jingJiBtn.isScale9Grid = false;
         this._jingJiBtn.x = this._ninja3v3Btn.x - this._jingJiBtn.width;
         this._jingJiBtn.y = this._kuaFuBtn.y;
         addChild(this._jingJiBtn);
         this._jingJiBtn.addEventListener(MouseEvent.CLICK,this.openKuaFuPackageHandler);
         this._jingJiBtn.visible = false;
         this.largeBtn.text = CN.SMALL_MAP_MAP_BTN_NAME;
         this.searchBtn.text = CN.SMALL_MAP_RANK_BTN_NAME;
         this.channelBtn.isScale9Grid = this.largeBtn.isScale9Grid = this.searchBtn.isScale9Grid = false;
         this.channelBtn.width = this.largeBtn.width = this.searchBtn.width = 41;
         this.channelBtn.tf.wordWrap = this.searchBtn.tf.wordWrap = this.largeBtn.tf.wordWrap = false;
         this.channelBtn.tf.multiline = this.searchBtn.tf.multiline = this.largeBtn.tf.multiline = false;
         this._mapName = new MGlowLabel();
         this._mapName.align = "center";
         this._mapName.adjustContent = false;
         this._mapName.color = 16777215;
         this._mapName.setSize(this.mapName_bg.width - 4,this.mapName_bg.height - 4);
         this._mapName.setPosition(this.mapName_bg.x + 2,this.mapName_bg.y);
         addChild(this._mapName);
         this._positionInput = new MGlowLabel();
         this._positionInput.adjustContent = false;
         this._positionInput.color = 16747008;
         this._positionInput.setSize(80,18);
         this._positionInput.setPosition(this.huoBtn.x,0);
         addChild(this._positionInput);
         this._mapPanel = new Sprite();
         this.portContainer = new Sprite();
         this.npcContainer = new Sprite();
         this.charElseContainer = new Sprite();
         this.mobContainer = new Sprite();
         this.charContainer = new Sprite();
         this._mapContainer = new Sprite();
         this.flagContainer = new Sprite();
         _loc1_ = new Sprite();
         _loc1_.x = this.content_bg.x + 4;
         _loc1_.y = this.content_bg.y + 4;
         addChild(_loc1_);
         _loc1_.addChild(this._mapPanel);
         this._mapMask = new Sprite();
         _loc1_.addChild(this._mapMask);
         this.drawMapMask();
         this._mapPanel.addChild(this._mapContainer);
         this._mapPanel.addChild(this.npcContainer);
         this._mapPanel.addChild(this.charElseContainer);
         this._mapPanel.addChild(this.mobContainer);
         this._mapPanel.addChild(this.portContainer);
         this._mapPanel.addChild(this.portContainer);
         this._mapPanel.addChild(this.flagContainer);
         this._mapPanel.addChild(this.charContainer);
         this._mapPanel.mask = this._mapMask;
         this.playerHelper = SmallMapHelper.getCharMC();
         this.charContainer.addChild(this.playerHelper);
         this.expandTip = MToolTipText.createToolTip(PopUpMananger.stage,this.expandBtn,CN.COMMON_COLLAPSED);
         MToolTipText.createToolTip(PopUpMananger.stage,this.prizeBtn,CN.SMALL_MAP_PRIZE_BTN_TIP);
         this.mapTip = MToolTipText.createToolTip(PopUpMananger.stage,this.largeBtn,CN.KEYBOARD_SHORTCUT_KEY_MAP);
         MToolTipText.createToolTip(PopUpMananger.stage,this.channelBtn,CN.SMALL_MAP_CHANNEL_BTN_TIP);
         this.shieldTip = MToolTipText.createToolTip(PopUpMananger.stage,this.shieldBtn,CN.SMALL_MAP_SHIELD_TIP);
         this._activityIconTip = MToolTipText.createToolTip(PopUpMananger.stage,this._activityIconBtn,LangUtil.get("SMALL_MAP_ACTIVITY_ICON_TIP"));
         this.voiceTip = MToolTipText.createToolTip(PopUpMananger.stage,this.voiceBtn,CN.SMALL_MAP_VOICE_TIP);
         this.prizeBtn.addEventListener(MouseEvent.CLICK,this.prizeHandler,false,0,true);
         this.huoBtn.addEventListener(MouseEvent.CLICK,this.huoHandler,false,0,true);
         this.msgBtn.addEventListener(MouseEvent.CLICK,this.msgHandler,false,0,true);
         this.shieldBtn.addEventListener(MouseEvent.CLICK,this.shieldHandler,false,0,true);
         this._activityIconBtn.addEventListener(MouseEvent.CLICK,this.activityIconHandler,false,0,true);
         this.voiceBtn.addEventListener(MouseEvent.CLICK,this.voiceHandler,false,0,true);
         this.expandBtn.addEventListener(MouseEvent.CLICK,this.expandHandler,false,0,true);
         this.largeBtn.addEventListener(MouseEvent.CLICK,this.largeHandler,false,0,true);
         this.searchBtn.addEventListener(MouseEvent.CLICK,this.sortHandler,false,0,true);
         this.channelBtn.addEventListener(MouseEvent.CLICK,this.showChannelWindow,false,0,true);
         this.isDrag = false;
         startDragY = 30;
         this.forbidXiaoFei();
      }
      
      private function updateMapView() : void
      {
         this.mapWidth = Math.max(MIN_WIDTH,Math.min(MAX_WIDTH,this.mapTrueWidth));
         this.mapHeight = Math.max(MIN_HEIGHT,Math.min(MAX_HEIGHT,this.mapTrueHeight));
         if(!this._mapPanel.hasEventListener(MouseEvent.CLICK))
         {
            this._mapPanel.addEventListener(MouseEvent.CLICK,this.onClickMapToFindPath);
         }
         this._mapPanel.x = 0;
         if(this.mapTrueWidth < MIN_WIDTH)
         {
            this._mapPanel.x += (MIN_WIDTH - this.mapTrueWidth) / 2;
            this.mapWidth = this.mapTrueWidth;
         }
         this._mapPanel.y = 0;
         if(this.mapTrueHeight < MIN_HEIGHT)
         {
            this._mapPanel.y += (MIN_HEIGHT - this.mapTrueHeight) / 2;
            this.mapHeight = this.mapTrueHeight;
         }
         this._mapPanel.visible = !this.expandBtn.selected;
      }
      
      override public function initWindow() : void
      {
         this.updateYuelishenfuVisible();
      }
      
      override public function get height() : Number
      {
         return this.content_bg.y + this.content_bg.height;
      }
      
      public function removeAllNpc() : void
      {
         var _loc1_:SmallMapHelper = null;
         while(this.npcContainer.numChildren > 0)
         {
            _loc1_ = this.npcContainer.getChildAt(0) as SmallMapHelper;
            this.removeMouseListener(_loc1_);
            this.npcContainer.removeChildAt(0);
         }
         this.dicNpcIdToTip = new Dictionary();
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.removeAllNpc();
         }
      }
      
      private function onClickMapToFindPath(param1:MouseEvent) : void
      {
         if(!API.gameKey.playerKeyEnable)
         {
            return;
         }
         API.targetHandler.toAttackAnemy = false;
         API.targetHandler.cancelCapture();
         API.dropItemHandler.stopCaptureSword();
         API.dropItemHandler.resetCurItemGotoPickup();
         API.healHandler.cancelGoToDoubleHeal();
         API.guajiHandler.isStart = false;
         API.characterHandler.pathFind(this._mapPanel.mouseX * 16 - this._mapObj.centerX,this._mapPanel.mouseY * 16 - this._mapObj.centerY,0,true);
      }
      
      public function onExitJingJiChang() : void
      {
         this._jingJiBtn.visible = false;
         this.destroyJingJiTip();
      }
      
      public function setData(param1:Object = null, param2:Array = null, param3:Array = null) : void
      {
      }
      
      public function removeAllMob() : void
      {
         var _loc1_:SmallMapHelper = null;
         while(this.mobContainer.numChildren > 0)
         {
            _loc1_ = this.mobContainer.getChildAt(0) as SmallMapHelper;
            this.removeMouseListener(_loc1_);
            this.mobContainer.removeChildAt(0);
         }
         this.dicMobIdToTip = new Dictionary();
      }
      
      public function getMapWidth() : int
      {
         return this.mapWidth;
      }
      
      public function removeAllPortal() : void
      {
         var _loc1_:SmallMapHelper = null;
         while(this.portContainer.numChildren > 0)
         {
            _loc1_ = this.portContainer.getChildAt(0) as SmallMapHelper;
            this.removeMouseListener(_loc1_);
            this.portContainer.removeChildAt(0);
         }
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.removeAllPortal();
         }
      }
      
      private function expandHandler(param1:MouseEvent) : void
      {
         if(this.expandBtn.selected)
         {
            this.expandTip.text = CN.COMMON_COLLAPSED;
         }
         else
         {
            this.expandTip.text = CN.COMMON_EXPAND;
         }
         this._mapPanel.visible = this.expandBtn.selected;
         this.content_bg.visible = this.expandBtn.selected;
         this.prizeBtn.visible = this.expandBtn.selected;
         this.huoBtn.visible = this.expandBtn.selected;
         this.msgBtn.visible = this.expandBtn.selected;
         this.shieldBtn.visible = this.expandBtn.selected;
         this._activityIconBtn.visible = this.expandBtn.selected;
         this.voiceBtn.visible = this.expandBtn.selected;
         this.largeBtn.visible = this.expandBtn.selected;
         this.searchBtn.visible = this.expandBtn.selected;
         this.channelBtn.visible = this.expandBtn.selected;
         this._kuaFuBtn.visible = this.expandBtn.selected;
         this._ninja3v3Btn.visible = this.expandBtn.selected && this.canShowCustomActivityIcons();
         this.expandBtn.selected = !this.expandBtn.selected;
      }
      
      private function canShowCustomActivityIcons() : Boolean
      {
         return Boolean(API.dataCenter) && Boolean(API.dataCenter.stats) && API.dataCenter.stats.level >= CUSTOM_ACTIVITY_ICON_MIN_LEVEL;
      }
      
      private function updateNinja3v3IconVisibility() : void
      {
         if(this._ninja3v3Btn)
         {
            this._ninja3v3Btn.visible = this._mapButtonBoxVisible && Boolean(this.expandBtn) && !this.expandBtn.selected && this.canShowCustomActivityIcons();
         }
      }
      
      private function addMouseListener(param1:SmallMapHelper) : void
      {
         if(Boolean(param1) && !param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.addEventListener(MouseEvent.MOUSE_OVER,this.mouseOverHelper);
            param1.addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutHelper);
         }
      }
      
      public function piPeiDuiWu(param1:int) : void
      {
         this._jingJiBtn.visible = true;
         this.updateJingJiStatusTip(param1);
      }
      
      private function testPrizeView() : Object
      {
         var _loc1_:Date = new Date();
         var _loc2_:Date = new Date();
         _loc2_.date = _loc1_.date + 5;
         var _loc3_:Object = {};
         _loc3_["active"] = 1;
         _loc3_["path"] = "CzHuodong.dat";
         _loc3_["huodongId"] = "111";
         _loc3_["chargeTotal"] = 100;
         _loc3_["beginTime"] = _loc1_;
         _loc3_["endTime"] = _loc2_;
         _loc3_["statusTotal"] = {
            "0":1,
            "1":1,
            "2":1
         };
         _loc3_["statusEach"] = {"0":1};
         _loc3_["detailTotal"] = {};
         _loc3_["detailEach"] = {};
         _loc3_[""] = {};
         return _loc3_;
      }
      
      public function destroyChenMiView() : void
      {
         if(this._chenMiView)
         {
            this._chenMiView.removeEventListener(MouseEvent.CLICK,this.gotoChengMePage);
            while(this._chenMiView.numChildren > 0)
            {
               this._chenMiView.removeChildAt(0);
            }
            if(this._chenMiView.parent)
            {
               removeChild(this._chenMiView);
            }
            this._chenMiView = null;
            this.layoutActvityPrizeView();
         }
      }
      
      private function destroyTimer() : void
      {
         if(this._timer)
         {
            this._timer.stop();
            this._timer.removeEventListener(TimerEvent.TIMER,this.timerHandler);
            this._timer = null;
         }
      }
      
      public function removeAllChar() : void
      {
         var _loc1_:SmallMapHelper = null;
         while(this.charElseContainer.numChildren > 0)
         {
            _loc1_ = this.charElseContainer.getChildAt(0) as SmallMapHelper;
            this.removeMouseListener(_loc1_);
            this.charElseContainer.removeChildAt(0);
         }
      }
      
      private function mouseOutHelper(param1:MouseEvent) : void
      {
         this._crtOverHelper = null;
         if(Boolean(stage) && Boolean(this._tooltip))
         {
            stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMoveWhileTip);
            if(stage.contains(this._tooltip))
            {
               stage.removeChild(this._tooltip);
            }
         }
      }
      
      public function updateChenMiView(param1:String) : void
      {
         var _loc2_:TextField = null;
         var _loc7_:TextFormat = null;
         if(!this._chenMiView)
         {
            this._chenMiView = new Sprite();
            this._chenMiView.useHandCursor = this._chenMiView.buttonMode = true;
            _loc2_ = new TextField();
            _loc2_.mouseEnabled = false;
            _loc2_.height = 20;
            _loc2_.wordWrap = _loc2_.multiline = _loc2_.selectable = false;
            _loc7_ = new TextFormat();
            _loc2_.y = 5;
            _loc2_.x = 2;
            _loc7_.size = 14;
            _loc7_.bold = true;
            _loc7_.color = 16768512;
            _loc2_.defaultTextFormat = _loc7_;
            _loc2_.filters = BaseUtil.getGlowFilter();
            this._chenMiView.addChild(_loc2_);
            this._chenMiView.y = 72;
            this._chenMiView.x = this._activityPrizeLabel.x;
            this._chenMiView.addEventListener(MouseEvent.CLICK,this.gotoChengMePage);
            addChild(this._chenMiView);
            MToolTipText.createToolTip(stage,this._chenMiView,CN.CHEMMI_VIEW);
            this.layoutActvityPrizeView();
         }
         else
         {
            _loc2_ = this._chenMiView.getChildAt(1) as TextField;
            this._chenMiView.removeChildAt(0);
         }
         _loc2_.text = param1;
         _loc2_.width = _loc2_.textWidth + 6;
         var _loc3_:Shape = new Shape();
         var _loc4_:Graphics = _loc3_.graphics;
         _loc4_.beginGradientFill(GradientType.LINEAR,[0,0],[0,0.5],[0,255]);
         _loc4_.drawRect(0,0,_loc2_.width + 2,30);
         _loc4_.endFill();
         var _loc5_:BitmapData = new BitmapData(_loc2_.width + 2,30,true,16777215);
         _loc5_.draw(_loc3_);
         var _loc6_:Bitmap = new Bitmap(_loc5_);
         this._chenMiView.addChildAt(_loc6_,0);
      }
      
      private function activityPrizeHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.PRIZE_WINDOW_F);
         if(Boolean(API.ui.content.prizeWindow) && Boolean(API.ui.content.prizeWindow.parent))
         {
            API.ui.content.prizeWindow.changeUpdateActivityTab();
         }
      }
      
      public function removeAllFlag() : void
      {
         var _loc1_:SmallMapHelper = null;
         while(this.flagContainer.numChildren > 0)
         {
            _loc1_ = this.flagContainer.getChildAt(0) as SmallMapHelper;
            this.flagContainer.removeChildAt(0);
         }
      }
      
      public function setChannelData(param1:Array) : void
      {
         this._channelData = param1 ? param1 : [];
         if(this._channelId != -1)
         {
            this.setChannel(this._channelId);
         }
      }
      
      public function largeHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(!WorldMap2.PANNEL_IS_CLOSE)
         {
            API.ui.content.showWorldMap();
            if(API.ui.content.worldMap)
            {
               API.ui.content.worldMap.setData();
               API.ui.content.worldMap.updateTabBtn();
            }
         }
      }
      
      private function removeOneHelper(param1:SmallMapHelper) : void
      {
         if(param1 == this._crtOverHelper)
         {
            if(Boolean(stage) && Boolean(this._tooltip))
            {
               stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMoveWhileTip);
               if(stage.contains(this._tooltip))
               {
                  stage.removeChild(this._tooltip);
               }
            }
            this._crtOverHelper = null;
         }
      }
      
      public function setMap(param1:Object, param2:Array = null) : void
      {
         var _loc3_:Object = null;
         if(param1 != null)
         {
            this._mapObj = param1;
            this._doors = param2;
            if(param1.zone)
            {
               this._mapName.text = param1.zone + "-" + param1.name;
            }
            else
            {
               this._mapName.text = param1.name;
            }
            this._mapPanel.visible = false;
            this._mapContainer.addChild(param1.image);
            if(param1.image is ByteArrayImage)
            {
               param1.image.scaleX = param1.image.scaleY = param1.scale * 1 / 16;
               if(param1.image.imgReady)
               {
                  this.mapLoadCompleteHandler(null);
               }
               else
               {
                  param1.image.addEventListener(Event.COMPLETE,this.mapLoadCompleteHandler);
               }
            }
            else
            {
               this.mapTrueWidth = param1.width / 16;
               this.mapTrueHeight = param1.height / 16;
               this.updateMapView();
            }
            if(Boolean(param2) && param2.length > 0)
            {
               for each(_loc3_ in param2)
               {
                  this.adddoor(_loc3_);
               }
            }
         }
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.setMap(param1,param2);
         }
      }
      
      private function destroyActivityTimer() : void
      {
         if(this._activityTimer)
         {
            this._activityTimer.removeEventListener(TimerEvent.TIMER,this.activityTimeTimerHandler);
            this._activityTimer.stop();
            this._activityTimer = null;
         }
      }
      
      public function addChar(param1:SmallMapHelper) : void
      {
         if(!this.charElseContainer.contains(param1))
         {
            this.charElseContainer.addChild(param1);
            this.addMouseListener(param1);
         }
      }
      
      public function createCzButton() : void
      {
      }
      
      private function shieldHandler(param1:MouseEvent) : void
      {
         this.setShieldBtnSelected(!this.shieldBtn.selected);
         SysCfg.getInstance().hideCharAnimation = this.shieldBtn.selected;
         SysCfg.getInstance().hideCharName = this.shieldBtn.selected;
         SysCfg.getInstance().hideOthersSkillEffect = this.shieldBtn.selected;
      }
      
      private function activityIconHandler(param1:MouseEvent) : void
      {
         this._activityIconBtn.selected = !this._activityIconBtn.selected;
         this._activityIconsEnabled = !this._activityIconBtn.selected;
         this._permanentActivityIconContainer.visible = this._mapButtonBoxVisible && this._activityIconsEnabled;
         CueManageIcon.getInstance().setIconVisible(this._mapButtonBoxVisible && this._activityIconsEnabled);
      }
      
      private function destroyJingJiTip() : void
      {
         if(this._jingJiTip)
         {
            this._jingJiTip.removeTip();
            this._jingJiTip = null;
         }
         this.destroyTimer();
      }
      
      public function addFlag(param1:SmallMapHelper) : void
      {
         if(!this.flagContainer.contains(param1))
         {
            this.flagContainer.addChild(param1);
         }
      }
      
      public function setShieldBtnSelected(param1:Boolean) : void
      {
         this.shieldBtn.selected = param1;
      }
      
      private function updateHuoDongIconByPrizeBtn(param1:Boolean, param2:int) : void
      {
         var _loc3_:Boolean = param1 || this._huoyueduBtn != null && this._huoyueduBtn.visible;
         CueManageIcon.getInstance().initTargetY(_loc3_,param2);
         this._huoyueduBtn.y = param2;
      }
      
      public function removeNPC(param1:int) : void
      {
         if(!this.dicNpcIdToTip[param1])
         {
            return;
         }
         var _loc2_:SmallMapHelper = this.dicNpcIdToTip[param1] as SmallMapHelper;
         delete this.dicNpcIdToTip[param1];
         if(this.npcContainer.contains(_loc2_))
         {
            this.npcContainer.removeChild(_loc2_);
         }
         this.removeMouseListener(_loc2_);
         var _loc3_:int = 0;
         while(_loc3_ < this._npcValue_arr.length)
         {
            if(this._npcValue_arr[_loc3_].id == param1)
            {
               this._npcValue_arr.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.removeNPC(param1);
         }
      }
      
      private function voiceHandler(param1:MouseEvent) : void
      {
         this.setVoiceBtnSelected(!this.voiceBtn.selected);
         SysCfg.getInstance().forbidMapBackgoundMusic = this.voiceBtn.selected;
         SysCfg.getInstance().forbidActionVoice = this.voiceBtn.selected;
      }
      
      override public function get width() : Number
      {
         return 425;
      }
      
      private function sortHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.RANK_WINDOW_2);
      }
      
      private function adddoor(param1:Object) : void
      {
         if(!parent)
         {
            return;
         }
         var _loc2_:SmallMapHelper = SmallMapHelper.getDoorMC(param1.name);
         this.portContainer.addChild(_loc2_);
         this.addMouseListener(_loc2_);
         this.setMcPosition(_loc2_,param1.x,param1.y);
      }
      
      public function removeMob(param1:int) : void
      {
         var _loc2_:SmallMapHelper = null;
         if(this.dicMobIdToTip[param1])
         {
            _loc2_ = this.dicMobIdToTip[param1];
            this.removeMouseListener(_loc2_);
            this.mobContainer.removeChild(_loc2_);
            delete this.dicMobIdToTip[param1];
         }
      }
      
      private function huoHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(API.ui.content.activityWindow)
         {
            API.ui.content.activityWindow.onCloseBtnClick(null);
            return;
         }
         var _loc2_:ActivityWindowEvent = new ActivityWindowEvent(ActivityWindowEvent.REQUEST_DATA);
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function get huoyueduBtn() : ProgramButton
      {
         return this._huoyueduBtn;
      }
      
      public function setNpcStatus(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:SmallMapHelper = null;
         var _loc5_:SmallMapHelper = null;
         if(this.dicNpcIdToTip[param1])
         {
            _loc4_ = this.dicNpcIdToTip[param1] as SmallMapHelper;
            _loc5_ = SmallMapHelper.getNPCMC(_loc4_.helperName,param2,param3);
            _loc5_.x = _loc4_.x;
            _loc5_.y = _loc4_.y;
            this.removeMouseListener(_loc4_);
            this.npcContainer.removeChild(_loc4_);
            this.npcContainer.addChild(_loc5_);
            this.dicNpcIdToTip[param1] = _loc5_;
            this.addMouseListener(_loc5_);
         }
         this._id = param1;
         this._status = param2;
         this._funcType = param3;
         if(API.ui.content.worldMap)
         {
            API.ui.content.worldMap.setNpcStatus(param1,param2,param3);
         }
      }
      
      private function forbidXiaoFei() : void
      {
         if(!Config.FORBID_XIAOFEI)
         {
            this._activityPrizeLabel = new MGlowLabel();
            this._activityPrizeLabel.color = 16768512;
            this._activityPrizeLabel.enableScrollText = true;
            this._activityPrizeLabel.align = "left";
            this._activityPrizeLabel.adjustContent = false;
            this._activityPrizeLabel.setSize(230,20);
            this._activityPrizeLabel.setPosition(14,73);
            this._permanentActivityIconContainer.addChild(this._activityPrizeLabel);
            this._activityPrizeLabel.visible = false;
         }
      }
   }
}

