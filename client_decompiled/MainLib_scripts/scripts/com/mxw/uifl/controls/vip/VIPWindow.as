package com.mxw.uifl.controls.vip
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   
   public class VIPWindow extends UIWindow
   {
      
      private var _czBtn:ProgramButton;
      
      private var _progressBar:MBar;
      
      private var _currentLevelLabel:MLabel;
      
      private var _textField:TextArea2;
      
      private var _conditionLabel:MLabel;
      
      private var _currentLevelFiled:MLabel;
      
      public function VIPWindow()
      {
         super(550,390,false);
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         this.updateView();
      }
      
      private function onClickCZ(param1:MouseEvent) : void
      {
         Config.WentToParamUrl(Config.ChargeUrl,"_blank");
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         super.createChildren();
         title = LangUtil.get("VIPWINDOW_TITLE");
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - _contentBg.y - UIConfig.CONTENT_GAP;
         addChild(_contentBg);
         _loc1_ = new UISwfMovieClipAgent("UISwf_VIP_Icon",true).mcIgnoreLoading;
         _loc1_.x = _contentBg.x + 10;
         _loc1_.y = _contentBg.y;
         addChild(_loc1_);
         var _loc2_:DisplayObject = new MPane_background();
         _loc2_.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         _loc2_.height = _contentBg.height - 80;
         _loc2_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc2_.y = _contentBg.y + 75;
         addChild(_loc2_);
         this._currentLevelLabel = new MGlowLabel();
         this._currentLevelLabel.color = UIConfig.UI_ZHONG_SE;
         this._currentLevelLabel.fontSize = 14;
         this._currentLevelLabel.bold = true;
         this._currentLevelLabel.x = _loc1_.x + 113;
         this._currentLevelLabel.y = _contentBg.y + 10;
         this._currentLevelLabel.text = LangUtil.get("VIPWINDOW_CURRENT_LEVEL");
         addChild(this._currentLevelLabel);
         this._currentLevelFiled = new MGlowLabel();
         this._currentLevelFiled.color = UIConfig.UI_YELLOW;
         this._currentLevelFiled.fontSize = 14;
         this._currentLevelFiled.bold = true;
         this._currentLevelFiled.x = this._currentLevelLabel.x + this._currentLevelLabel.width - 2;
         this._currentLevelFiled.y = this._currentLevelLabel.y;
         addChild(this._currentLevelFiled);
         this._progressBar = new MBarVIP();
         this._progressBar.showTitle = false;
         this._progressBar.x = this._currentLevelLabel.x - 46;
         this._progressBar.y = this._currentLevelLabel.y + 23;
         this._progressBar.width = 320;
         addChild(this._progressBar);
         this._conditionLabel = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         this._conditionLabel.adjustContent = false;
         this._conditionLabel.width = 406;
         this._conditionLabel.setPosition(this._currentLevelLabel.x,this._progressBar.y + this._progressBar.height - 5);
         addChild(this._conditionLabel);
         this._czBtn = new ProgramButton();
         this._czBtn.style = {"upSkin":BaseUtil.getLocalPath() + CN.CHONG_ZHI_BUTTON_UPSKIN};
         this._czBtn.x = _width - 84;
         this._czBtn.y = this._progressBar.y - 6;
         addChild(this._czBtn);
         this._czBtn.addEventListener(MouseEvent.CLICK,this.onClickCZ,false,0,true);
         this._czBtn.visible = Config.ENABLE_CZ == "1" ? true : false;
         this._textField = new TextArea2();
         this._textField.paddingH = this._textField.paddingV = 8;
         this._textField.leading = 4;
         this._textField.setSize(_loc2_.width,_loc2_.height);
         this._textField.setPosition(_loc2_.x,_loc2_.y);
         this._textField.hasGlow = true;
         addChild(this._textField);
      }
      
      public function updateView() : void
      {
         var _loc3_:int = 0;
         var _loc1_:int = VIPManager.getInstance().vipLevel;
         this._currentLevelFiled.text = "VIP" + _loc1_;
         var _loc2_:Object = VIPManager.getInstance().getVipInfo(_loc1_ + 1);
         if(_loc2_)
         {
            if(_loc1_ < 12)
            {
               this._progressBar.setData(VIPManager.getInstance().totalYuanBao,_loc2_.charge);
               _loc3_ = _loc2_.charge - VIPManager.getInstance().totalYuanBao;
               this._conditionLabel.text = CN.replaceString(LangUtil.get("VIPWINDOW_CONDITION_DESC"),_loc3_,_loc1_ + 1);
            }
            else
            {
               this._progressBar.setData(0,0);
               this._conditionLabel.text = LangUtil.get("VIPWINDOW_MAX_LEVEL_PROMPT");
            }
            this._textField.htmlText = _loc2_.added;
         }
         else
         {
            this._progressBar.setData(0,0);
            this._conditionLabel.text = LangUtil.get("VIPWINDOW_MAX_LEVEL_PROMPT");
            this._textField.htmlText = " ";
         }
      }
   }
}

