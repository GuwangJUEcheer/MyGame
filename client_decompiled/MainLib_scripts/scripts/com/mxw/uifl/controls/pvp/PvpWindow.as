package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.TimerManager;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.chat.ChatMessage;
   import com.mxw.data.pk.PkCharInfo;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.ProgressView;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.utils.getTimer;
   
   public class PvpWindow extends UIWindow
   {
      
      private var _panel:Sprite;
      
      private var _pkLevel:int;
      
      private var _prize:Object;
      
      private var _panelSkin:MovieClip;
      
      private var _facePanel:Sprite;
      
      private var _zhanBaoPanel:PvpZhanBaoPanel;
      
      private var _nameLanel:MGlowLabel;
      
      private var _viewBtn:MLabel;
      
      private var _lianShengField:FormItem2;
      
      private var _reportsList:Array;
      
      private var _gongGaoLabel:MLabel;
      
      private var _candidateList:Array;
      
      private var _paiMingLabel:MLabel;
      
      private var _paiMingField:FormItem2;
      
      private var _playerPanel:PvpPlayerPanel;
      
      private var _pkInfo:PkCharInfo;
      
      public function PvpWindow()
      {
         super(770,567,false);
      }
      
      public function onPk_panelInfo(param1:int, param2:Array, param3:Array, param4:PkCharInfo) : void
      {
         this._pkLevel = param1;
         this._candidateList = param2;
         this._reportsList = param3;
         this._pkInfo = param4;
         if(this._gongGaoLabel)
         {
            this.updateView();
         }
      }
      
      private function updateView() : void
      {
         ProgressView.hideProgress(this);
         this._panel.visible = true;
         this.updatePkLevel();
         this.updateCandidates();
         this.updateBattleReports();
         this.updatePkInfo();
      }
      
      public function onPk_updateBattleReports(param1:Array) : void
      {
         this._reportsList = param1;
         this.updateBattleReports();
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("PVP_JINGJICHANG");
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         addChild(_contentBg);
         this._panel = new Sprite();
         this._panel.x = _contentBg.x + 2;
         this._panel.y = _contentBg.y + 2;
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_PvpUI_JingJiChang",true);
         this._panelSkin = new UISwfMovieClipAgent("UISwf_PvpBg_Skin",true).mcIgnoreLoading;
         this._panelSkin.x = this._panel.x;
         this._panelSkin.y = this._panel.y;
         addChild(this._panelSkin);
         addChild(this._panel);
         if(_loc1_.content)
         {
            this.onLoadComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            this._panelSkin.addEventListener(Event.COMPLETE,this.onLoadComplete);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this._playerPanel.destroy();
         TimerManager.getInstance().remove(this.tickPrizeTime);
         super.onCloseBtnClick(param1);
      }
      
      private function updateBattleReports() : void
      {
         this._zhanBaoPanel.setData(this._reportsList);
      }
      
      private function updatePrizeTime() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:int = 0;
         this._prize = ImgUtil.getImg(ImgType.Pk,"paihangPrize");
         this._prize = ObjectAccessor.getFromObject(this._prize,[this._pkLevel]);
         if(!this._prize)
         {
            this._paiMingLabel.text = CN.replaceString(LangUtil.get("PVP_PAIMING_NOENOUGH"),this._pkLevel);
            TimerManager.getInstance().remove(this.tickPrizeTime);
         }
         else
         {
            _loc1_ = this._pkInfo.awardRemainSeconds - (getTimer() - PvpManager.getInstance().pvpAppStartTime) / 1000;
            _loc2_ = _loc1_ / (60 * 60 * 24);
            if(_loc2_ < 1)
            {
               TimerManager.getInstance().add(this.tickPrizeTime);
            }
            else
            {
               this._paiMingLabel.text = CN.replaceString(LangUtil.get("PVP_PAIMING_PRIZE"),this._pkLevel,this._prize.yueli) + CN.replaceString(LangUtil.get("PVP_TIANHOU"),_loc2_);
               TimerManager.getInstance().remove(this.tickPrizeTime);
            }
         }
      }
      
      private function updatePkLevel() : void
      {
         this._paiMingField.contentText = this._pkLevel + "";
         this._playerPanel.updatePaiMing(this._pkLevel);
         this.updatePrizeTime();
      }
      
      private function drawFace() : void
      {
         var _loc1_:int = int(API.dataCenter.stats.job);
         switch(_loc1_)
         {
            case 100:
               this._facePanel = new UISwfMovieClipAgent("UISwf_PvpHuo_Skin",true).mcIgnoreLoading;
               break;
            case 200:
               this._facePanel = new UISwfMovieClipAgent("UISwf_PvpShui_Skin",true).mcIgnoreLoading;
               break;
            case 300:
               this._facePanel = new UISwfMovieClipAgent("UISwf_PvpLei_Skin",true).mcIgnoreLoading;
               break;
            case 400:
               this._facePanel = new UISwfMovieClipAgent("UISwf_PvpFeng_Skin",true).mcIgnoreLoading;
         }
         this._facePanel.y = this._viewBtn.y + 20;
         this._panel.addChild(this._facePanel);
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         var _loc3_:DisplayObject = null;
         if(param1)
         {
            ProgressView.hideProgress(this);
            this._panelSkin.removeEventListener(Event.COMPLETE,this.onLoadComplete);
         }
         var _loc2_:MovieClip = new UISwfMovieClipAgent("UISwf_PvpUI_JingJiChang",true).mcIgnoreLoading;
         _loc2_.x = 6;
         _loc2_.y = 6;
         this._panel.addChild(_loc2_);
         this._gongGaoLabel = BaseUtil.getLabel("");
         this._gongGaoLabel.setPosition(_loc2_.x + 210,25);
         this._gongGaoLabel.adjustContent = false;
         this._gongGaoLabel.fontSize = 14;
         this._gongGaoLabel.align = "center";
         this._gongGaoLabel.width = 490;
         this._panel.addChild(this._gongGaoLabel);
         _loc3_ = new UISwfMovieClipAgent("UISwf_PvpUI_GongGaoSkin",true).mcIgnoreLoading;
         _loc3_.x = this._gongGaoLabel.x;
         _loc3_.y = this._gongGaoLabel.y + 30;
         this._panel.addChild(_loc3_);
         this._paiMingLabel = BaseUtil.getLabel("");
         this._paiMingLabel.setPosition(this._gongGaoLabel.x,_loc3_.y + 32);
         this._paiMingLabel.adjustContent = false;
         this._paiMingLabel.align = "center";
         this._paiMingLabel.fontSize = 14;
         this._paiMingLabel.color = UIConfig.UI_YELLOW;
         this._paiMingLabel.width = this._gongGaoLabel.width;
         this._panel.addChild(this._paiMingLabel);
         MToolTipText.createToolTip(API.stage,this._paiMingLabel,LangUtil.get("PVP_GET_PAIHANG_PRIZE"));
         this._playerPanel = new PvpPlayerPanel();
         this._playerPanel.x = this._gongGaoLabel.x + 24;
         this._playerPanel.y = _loc3_.y + 100;
         this._panel.addChild(this._playerPanel);
         this._zhanBaoPanel = new PvpZhanBaoPanel();
         this._zhanBaoPanel.x = this._playerPanel.x;
         this._zhanBaoPanel.y = this._playerPanel.y + 206;
         this._panel.addChild(this._zhanBaoPanel);
         this._nameLanel = new MGlowLabel();
         this._nameLanel.glowColor = 11481344;
         this._nameLanel.color = 16777215;
         this._nameLanel.bold = true;
         this._nameLanel.setPosition(15,84);
         this._panel.addChild(this._nameLanel);
         this._paiMingField = BaseUtil.getFormItem(LangUtil.get("RANK_LIST_RANK_NAME"),[16777215,UIConfig.UI_YELLOW],[40,80],false);
         this._paiMingField.setPosition(this._nameLanel.x,this._nameLanel.y + 22);
         MGlowLabel(this._paiMingField.titleLabel).glowColor = 11481344;
         MGlowLabel(this._paiMingField.contentLabel).glowColor = 11481344;
         this._panel.addChild(this._paiMingField);
         this._lianShengField = BaseUtil.getFormItem(LangUtil.get("PVP_LIANSHENG"),[16777215,UIConfig.UI_YELLOW],[40,80],false);
         this._lianShengField.setPosition(this._nameLanel.x,this._paiMingField.y + 20);
         MGlowLabel(this._lianShengField.titleLabel).glowColor = 11481344;
         MGlowLabel(this._lianShengField.contentLabel).glowColor = 11481344;
         this._panel.addChild(this._lianShengField);
         this._viewBtn = BaseUtil.getLabel(LangUtil.get("PVP_VIEW_PAIHANG"),UIConfig.UI_BLUE);
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.underline = true;
         this._viewBtn.textFormat = _loc4_;
         this._viewBtn.buttonMode = this._viewBtn.useHandCursor = true;
         this._viewBtn.addEventListener(MouseEvent.CLICK,this.viewPaiHangHandler);
         this._viewBtn.setPosition(this._nameLanel.x,this._lianShengField.y + 20);
         this._panel.addChild(this._viewBtn);
         this.drawFace();
         if(this._pkInfo)
         {
            CallaterManager.callater(this.updateView);
            this.updateJingJiNotice(PvpManager.getInstance().jingJiNotice);
         }
      }
      
      public function updateJingJiNotice(param1:ChatMessage) : void
      {
         if(Boolean(this._gongGaoLabel) && Boolean(param1))
         {
            this._gongGaoLabel.htmlText = param1.text.replace("[JH]","");
         }
      }
      
      private function viewPaiHangHandler(param1:MouseEvent) : void
      {
         PvpManager.getInstance().showPvpRankWindow();
      }
      
      public function initView() : void
      {
         ProgressView.showProgress(this);
         this._panel.visible = false;
         API.client.PK_requestOpenPanel();
      }
      
      private function clickPrizeBtnHandler(param1:MouseEvent) : void
      {
         API.client.PK_gainPaiHangPrize();
      }
      
      public function onPk_updateCandidates(param1:Array) : void
      {
         this._candidateList = param1;
         this.updateCandidates();
      }
      
      public function tickPrizeTime() : void
      {
         var _loc5_:String = null;
         var _loc1_:Number = this._pkInfo.awardRemainSeconds - (getTimer() - PvpManager.getInstance().pvpAppStartTime) / 1000;
         var _loc2_:int = _loc1_ / (60 * 60);
         var _loc3_:int = _loc1_ % (60 * 60) / 60;
         var _loc4_:int = _loc1_ % (60 * 60) % 60;
         if(this._prize)
         {
            _loc5_ = _loc2_ > 9 ? "" + _loc2_ : "0" + _loc2_;
            _loc5_ = _loc5_ + ":";
            _loc5_ = _loc5_ + (_loc3_ > 9 ? "" + _loc3_ : "0" + _loc3_);
            _loc5_ = _loc5_ + ":";
            _loc5_ = _loc5_ + (_loc4_ > 9 ? "" + _loc4_ : "0" + _loc4_);
            this._paiMingLabel.text = CN.replaceString(LangUtil.get("PVP_PAIMING_PRIZE"),this._pkLevel,this._prize.yueli) + _loc5_;
         }
         if(_loc1_ <= 0)
         {
            TimerManager.getInstance().remove(this.tickPrizeTime);
         }
      }
      
      public function onPk_updatePkInfo(param1:PkCharInfo) : void
      {
         this._pkInfo = param1;
         this.updatePkInfo();
      }
      
      private function updatePkInfo() : void
      {
         this.updatePrizeTime();
         this._nameLanel.text = API.dataCenter.stats.name;
         this._lianShengField.contentText = this._pkInfo.continueSucc + "";
         this._playerPanel.updatePkInfo(this._pkInfo);
      }
      
      private function updateCandidates() : void
      {
         this._playerPanel.updateCandidates(this._candidateList);
      }
      
      public function onPk_updatePkLevel(param1:int) : void
      {
         this._pkLevel = param1;
         this.updatePkLevel();
      }
   }
}

