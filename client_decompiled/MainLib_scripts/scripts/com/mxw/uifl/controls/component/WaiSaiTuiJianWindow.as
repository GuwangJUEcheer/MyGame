package com.mxw.uifl.controls.component
{
   import com.mxw.app.AppHandler;
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import flash.events.MouseEvent;
   
   public class WaiSaiTuiJianWindow extends UIWindow
   {
      
      private var _lingQuBtn:MButton3;
      
      private var _textField:TextArea2;
      
      public function WaiSaiTuiJianWindow()
      {
         super(300,164,true);
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         if(AppHandler.getInstance().isWasai())
         {
            this._textField.htmlText = LangUtil.get("WAISAI_LINGQUJINGHUA_DESC");
            this._lingQuBtn.text = LangUtil.get("WATSAI_JINGQU_BUTTON");
         }
         else
         {
            this._textField.htmlText = "<font color=\'#ffffff\'>" + LangUtil.get("WAISAI_LINGQUJINGHUA_DESC") + "</font>\r\r<font color=\'#ff0000\'>" + LangUtil.get("WAISAI_SETUP_DESC") + "</font>";
            this._lingQuBtn.text = LangUtil.get("WATSAI_SETUP_BUTTON");
         }
         this._lingQuBtn.x = (_width - this._lingQuBtn.width) / 2;
      }
      
      private function getJingHuaHandler(param1:MouseEvent) : void
      {
         if(API.waiGuaHandler.isConnected)
         {
            API.client.requestGainWaSaiJingHua();
         }
         else
         {
            Util.goURL(Config.WaSaiBrowseUrl);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("WAISAI_TITLE");
         this._textField = new TextArea2();
         this._textField.hasGlow = true;
         this._textField.adjustContent = false;
         this._textField.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._textField.setPosition(_contentBg.x + UIConfig.BORDER_GAP,_contentBg.y + UIConfig.BORDER_GAP);
         addChild(this._textField);
         this._lingQuBtn = new MButtonF();
         this._lingQuBtn.isScale9Grid = true;
         this._lingQuBtn.y = _height - this._lingQuBtn.height - UIConfig.BORDER_GAP;
         addChild(this._lingQuBtn);
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.getJingHuaHandler);
      }
   }
}

