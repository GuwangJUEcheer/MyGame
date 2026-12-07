package com.mxw.uifl.controls.juedou
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.passtimer.CommonPassTimer;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import fl.containers.ScrollPane;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class JueDouWindow extends UIWindow
   {
      
      private var _iconPasstm:CommonPassTimer;
      
      private var _times:Array;
      
      private var _paiHangLabel:MGlowLabel;
      
      private var _bg2:Sprite;
      
      private var _winLabel:MGlowLabel;
      
      private var _isPiPei:Boolean;
      
      private var _maxCWinLabel:MGlowLabel;
      
      private var _cancelTxt:MovieClip;
      
      private var _pkBtn:ProgramButton;
      
      private var _jiFenLabel:MGlowLabel;
      
      private var _joinLabel:MGlowLabel;
      
      private var _scrollPane:ScrollPane;
      
      private var _jueDouPanel:JueDouPanel;
      
      private var _pkRule:TextArea2;
      
      private var _timeLabel:MGlowLabel;
      
      private var _piPeiTxt:MovieClip;
      
      private var _cWinLabel:MGlowLabel;
      
      private var _piPeiLabel:MGlowLabel;
      
      public function JueDouWindow()
      {
         super(540,450,true);
      }
      
      private function paiHangHandler(param1:MouseEvent) : void
      {
         switch(param1.type)
         {
            case MouseEvent.CLICK:
               JueDouManager.getInstance().rankIndex = 17;
               API.ui.content.setDOShow(UIConfig.RANK_WINDOW_2,true);
               break;
            case MouseEvent.MOUSE_OVER:
               this._paiHangLabel.color = UIConfig.UI_RED;
               break;
            case MouseEvent.MOUSE_OUT:
               this._paiHangLabel.color = UIConfig.UI_GREEN;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(JueDouManager.getInstance().match)
         {
            JueDouManager.getInstance().requestRemoveMatch();
         }
         this._paiHangLabel.removeEventListener(MouseEvent.CLICK,this.paiHangHandler);
         this._paiHangLabel.removeEventListener(MouseEvent.MOUSE_OVER,this.paiHangHandler);
         this._paiHangLabel.removeEventListener(MouseEvent.MOUSE_OUT,this.paiHangHandler);
         this._pkBtn.removeEventListener(MouseEvent.CLICK,this.pkHandler);
         if(this._jueDouPanel)
         {
            this._jueDouPanel.destroy();
         }
         this._iconPasstm.stop();
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
         super.onCloseBtnClick(param1);
      }
      
      public function updataView() : void
      {
         this._jueDouPanel.updateView();
         this._timeLabel.visible = this._iconPasstm.visible = false;
         if(JueDouManager.getInstance().beginTime <= 0 && JueDouManager.getInstance().endTime > 0)
         {
            this._iconPasstm.visible = true;
         }
         else
         {
            this._timeLabel.visible = true;
            this._timeLabel.text = CN.replaceString(LangUtil.get("JUEDOU_TIME_TXT"),this._times[0]["beginTime"],this._times[0]["endTime"],this._times[1]["beginTime"],this._times[1]["endTime"]);
         }
         this._jiFenLabel.text = CN.replaceString(LangUtil.get("JUEDOU_JIFEN"),JueDouManager.getInstance().score);
         this._joinLabel.htmlText = CN.replaceString(LangUtil.get("JUEDOU_JOIN"),JueDouManager.getInstance().pkCnt);
         this._winLabel.htmlText = CN.replaceString(LangUtil.get("JUEDOU_WIN"),JueDouManager.getInstance().winCnt);
         this._cWinLabel.htmlText = CN.replaceString(LangUtil.get("JUEDOU_CWIN"),JueDouManager.getInstance().continuousWinCnt);
         this._maxCWinLabel.htmlText = CN.replaceString(LangUtil.get("JUEDOU_MAXCWIN"),JueDouManager.getInstance().maxContinuousWinCnt);
      }
      
      private function pkHandler(param1:MouseEvent) : void
      {
         if(HuSongQuestManager.getInstance().enblePve())
         {
            return;
         }
         var _loc2_:Object = ImgUtil.getImg(ImgType.LocalPk,"common");
         if(!_loc2_)
         {
            return;
         }
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["channel"]);
         if(API.dataCenter.channelId != _loc3_)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("HUODONGZHIGUAN_ICON_6_TIP"),_loc3_));
            return;
         }
         if(JueDouManager.getInstance().beginTime <= 0 && JueDouManager.getInstance().endTime > 0)
         {
            this._cancelTxt.visible = this._piPeiTxt.visible = false;
            if(!this._isPiPei)
            {
               this._piPeiLabel.visible = true;
               this._cancelTxt.visible = true;
               ProgressView.showProgress(this._bg2,0);
               JueDouManager.getInstance().requestRegisterPk();
            }
            else
            {
               this._piPeiLabel.visible = false;
               this._piPeiTxt.visible = true;
               ProgressView.hideProgress(this._bg2);
               JueDouManager.getInstance().requestRemoveMatch();
            }
            this._isPiPei = !this._isPiPei;
         }
         else
         {
            API.ui.addNotice(LangUtil.get("JUEDOU_WEIKAIQI"));
         }
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("JUEDOU_TITLE");
         _contentBg.height = 402;
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_JueDou_btnBg",true);
         if(_loc1_.content)
         {
            this.onLoadComplete(null);
         }
         else
         {
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onLoadComplete);
         }
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         var _loc7_:* = undefined;
         var _loc8_:Class = null;
         var _loc9_:Class = null;
         if(param1)
         {
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onLoadComplete);
         }
         var _loc2_:Sprite = new MPane_background();
         _loc2_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc2_.y = _contentBg.y + UIConfig.BORDER_GAP;
         _loc2_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc2_.height = 300 - UIConfig.CONTENT_GAP;
         addChild(_loc2_);
         this._bg2 = new MPane_background();
         this._bg2.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._bg2.y = _loc2_.y + _loc2_.height;
         this._bg2.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         this._bg2.height = _contentBg.height - _loc2_.height - 10;
         addChild(this._bg2);
         this._jiFenLabel = new MGlowLabel();
         this._jiFenLabel.adjustContent = false;
         this._jiFenLabel.setSize(120,20);
         this._jiFenLabel.setPosition(_contentBg.x + UIConfig.CONTENT_GAP,_contentBg.y + UIConfig.CONTENT_GAP);
         this._jiFenLabel.color = UIConfig.UI_YELLOW;
         addChild(this._jiFenLabel);
         this._paiHangLabel = new MGlowLabel();
         this._paiHangLabel.adjustContent = false;
         this._paiHangLabel.setSize(120,20);
         this._paiHangLabel.setPosition(_contentBg.x + UIConfig.CONTENT_GAP + 130,this._jiFenLabel.y);
         this._paiHangLabel.color = UIConfig.UI_GREEN;
         this._paiHangLabel.addEventListener(MouseEvent.CLICK,this.paiHangHandler);
         this._paiHangLabel.addEventListener(MouseEvent.MOUSE_OVER,this.paiHangHandler);
         this._paiHangLabel.addEventListener(MouseEvent.MOUSE_OUT,this.paiHangHandler);
         this._paiHangLabel.text = LangUtil.get("JUEDOU_PAIHAN");
         this._paiHangLabel.useHandCursor = this._paiHangLabel.buttonMode = true;
         this._paiHangLabel.underline = true;
         addChild(this._paiHangLabel);
         this._scrollPane = new ScrollPane();
         this._scrollPane.move(_contentBg.x + UIConfig.CONTENT_GAP,_contentBg.y + 4 * UIConfig.CONTENT_GAP);
         this._scrollPane.setSize(540 - UIConfig.CONTENT_GAP * 5,270 - UIConfig.CONTENT_GAP * 2);
         addChild(this._scrollPane);
         this._scrollPane.horizontalScrollPolicy = "off";
         if(!this._jueDouPanel)
         {
            this._jueDouPanel = new JueDouPanel();
         }
         this._scrollPane.source = this._jueDouPanel;
         this._scrollPane.update();
         var _loc3_:int = 110;
         this._joinLabel = new MGlowLabel();
         this._joinLabel.adjustContent = false;
         this._joinLabel.setSize(_loc3_,20);
         this._joinLabel.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._bg2.addChild(this._joinLabel);
         this._winLabel = new MGlowLabel();
         this._winLabel.adjustContent = false;
         this._winLabel.setSize(_loc3_,20);
         this._winLabel.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP + 20);
         this._bg2.addChild(this._winLabel);
         this._cWinLabel = new MGlowLabel();
         this._cWinLabel.adjustContent = false;
         this._cWinLabel.setSize(_loc3_,20);
         this._cWinLabel.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP + 2 * 20);
         this._bg2.addChild(this._cWinLabel);
         this._maxCWinLabel = new MGlowLabel();
         this._maxCWinLabel.adjustContent = false;
         this._maxCWinLabel.setSize(_loc3_,20);
         this._maxCWinLabel.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP + 3 * 20);
         this._bg2.addChild(this._maxCWinLabel);
         var _loc4_:DisplayObject = new TableSeparatorLineF();
         _loc4_.height = this._bg2.height - 20;
         _loc4_.x = _loc3_ + 10;
         _loc4_.y = 10;
         this._bg2.addChild(_loc4_);
         this._pkRule = new TextArea2();
         this._pkRule.adjustContent = false;
         this._pkRule.hasGlow = true;
         this._pkRule.paddingH = 0;
         this._pkRule.leading = 4;
         this._pkRule.setSize(this._bg2.width - 280,this._bg2.height - 2 * UIConfig.BORDER_GAP);
         this._pkRule.setPosition(_loc4_.x + 3 * UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         this._pkRule.htmlText = LangUtil.get("JUEDOU_RULE");
         this._bg2.addChild(this._pkRule);
         this._iconPasstm = new CommonPassTimer(LangUtil.get("JUEDOU_CLOSE"),LangUtil.get("JUEDOU_OVER"),true);
         this._iconPasstm.x = this._pkRule.x;
         this._iconPasstm.y = this._pkRule.y + this._pkRule.height - 25;
         this._iconPasstm.passTime = JueDouManager.getInstance().second;
         this._iconPasstm.start();
         this._iconPasstm.mouseChildren = this._iconPasstm.mouseEnabled = false;
         this._iconPasstm.color = UIConfig.UI_PINK;
         this._bg2.addChild(this._iconPasstm);
         this._times = [];
         var _loc5_:Object = ImgUtil.getImg(ImgType.LocalPk,"common");
         if(!_loc5_)
         {
            return;
         }
         var _loc6_:Object = ObjectAccessor.getFromObject(_loc5_,["time"]);
         if(!_loc6_)
         {
            return;
         }
         for(_loc7_ in _loc6_)
         {
            this._times.push(_loc6_[_loc7_]);
         }
         this._timeLabel = new MGlowLabel();
         this._timeLabel.adjustContent = false;
         this._timeLabel.setSize(this._bg2.width - _loc4_.x,20);
         this._timeLabel.setPosition(this._pkRule.x,this._pkRule.y + this._pkRule.height - 25);
         this._timeLabel.color = UIConfig.UI_PINK;
         this._timeLabel.visible = false;
         this._timeLabel.align = "left";
         this._bg2.addChild(this._timeLabel);
         this._pkBtn = new ProgramButton();
         this._pkBtn.style = {"upSkin":"UISwf_JueDou_btnBg"};
         this._pkBtn.x = this._pkRule.x + this._pkRule.width + 20;
         this._pkBtn.y = this._bg2.y + (this._bg2.height - this._pkBtn.height) / 2;
         this._pkBtn.addEventListener(MouseEvent.CLICK,this.pkHandler);
         addChild(this._pkBtn);
         _loc8_ = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_pipei") as Class;
         this._piPeiTxt = new _loc8_() as MovieClip;
         this._piPeiTxt.x = (this._pkBtn.width - this._piPeiTxt.width) / 2;
         this._piPeiTxt.y = (this._pkBtn.height - this._piPeiTxt.height) / 2;
         this._pkBtn.addChild(this._piPeiTxt);
         _loc9_ = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_cancel") as Class;
         this._cancelTxt = new _loc9_() as MovieClip;
         this._cancelTxt.x = (this._pkBtn.width - this._cancelTxt.width) / 2;
         this._cancelTxt.y = (this._pkBtn.height - this._cancelTxt.height) / 2;
         this._cancelTxt.visible = false;
         this._pkBtn.addChild(this._cancelTxt);
         this._piPeiLabel = new MGlowLabel();
         this._piPeiLabel.adjustContent = false;
         this._piPeiLabel.setSize(120,20);
         this._piPeiLabel.setPosition((this._bg2.width - 120) / 2,this._bg2.height - 23);
         this._piPeiLabel.color = UIConfig.UI_WHITE;
         this._piPeiLabel.text = LangUtil.get("JUEDOU_PIPEI");
         this._piPeiLabel.visible = false;
         this._piPeiLabel.align = "center";
         this._bg2.addChild(this._piPeiLabel);
         this.updataView();
      }
   }
}

